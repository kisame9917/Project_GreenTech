<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import FilterPanel from '../shared/FilterPanel.vue'
import DataTableCard from '../shared/DataTableCard.vue'
import AddFactoryModal from './AddFactoryModal.vue'
import { clearAuthUser, isAdmin, isAdminOrLeader, isHr } from '../../utils/auth.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'

const router = useRouter()

const props = defineProps({
  title: { type: String, default: '' }, // do router truyền vào (Header dùng), không hiển thị ở đây
  // Dữ liệu từ API (nối database sau). Mỗi phần tử:
  // id, companyName, shortName, industry, area, contactName, contactPhone,
  // taxCode, status ('active'|'inactive')
  items: { type: Array, default: () => [] },
  loading: { type: Boolean, default: false },
})

const fetchedItems = ref([])
const isFetching = ref(false)
const savingIds = ref(new Set())
const showAddFactoryModal = ref(false)
const editingFactory = ref(null)

function setSaving(id, on) {
  const next = new Set(savingIds.value)
  if (on) next.add(id)
  else next.delete(id)
  savingIds.value = next
}

function openAddFactory() {
  editingFactory.value = null
  showAddFactoryModal.value = true
}

function openEditFactory(row) {
  editingFactory.value = row.raw || null
  showAddFactoryModal.value = true
}

function mapFactory(item) {
  return {
    id: item.maNhaMay,
    companyName: item.tenNhaMay || '',
    shortName: item.maNhaMay || '',
    industry: item.nganhNgheSanXuat || '—',
    area: [item.khuCongNghiep, item.tinhThanhPho].filter(Boolean).join(', ') || '—',
    contactName: item.diaChiChiTiet || '—',
    contactPhone: '—',
    taxCode: '—',
    status: item.trangThaiHopTac ? 'active' : 'inactive',
    raw: item,
  }
}

async function loadFactories() {
  if (props.items.length > 0) return
  isFetching.value = true
  try {
    const res = await fetch('/api/nha-may', { credentials: 'include' })
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    const data = await res.json()
    fetchedItems.value = Array.isArray(data) ? data.map(mapFactory) : []
  } catch {
    fetchedItems.value = []
  } finally {
    isFetching.value = false
  }
}

function handleFactorySaved(saved) {
  if (saved?.maNhaMay) {
    const mapped = mapFactory(saved)
    const idx = fetchedItems.value.findIndex((item) => item.id === mapped.id)
    if (idx >= 0) {
      fetchedItems.value[idx] = mapped
    } else {
      fetchedItems.value = [mapped, ...fetchedItems.value]
    }
  } else {
    loadFactories()
  }
}

async function handleDeleteFactory(row) {
  if (!isAdmin()) return
  const ok = await confirmDialog({
    title: 'Xóa nhà máy',
    message: `Bạn có chắc muốn xóa nhà máy "${row.companyName}" (#${row.id})?`,
    confirmText: 'Xóa',
  })
  if (!ok) return

  try {
    const res = await fetch(`/api/nha-may/${encodeURIComponent(row.id)}`, {
      method: 'DELETE',
      credentials: 'include',
    })
    if (!res.ok) {
      const data = await res.json().catch(() => ({}))
      throw new Error(data.message || `Không thể xóa nhà máy (HTTP ${res.status})`)
    }
    fetchedItems.value = fetchedItems.value.filter((item) => item.id !== row.id)
    showToast(`Đã xóa nhà máy "${row.companyName}".`)
  } catch (err) {
    showToast(err.message || 'Xóa nhà máy thất bại.', 'danger')
  }
}

async function handleToggleStatus(row) {
  if (!isAdminOrLeader()) return

  const nextActive = row.status !== 'active'
  const nextLabel = nextActive ? 'Hoạt động' : 'Ngừng'
  const ok = await confirmDialog({
    title: 'Xác nhận đổi trạng thái nhà máy',
    message: `Bạn có chắc muốn chuyển trạng thái nhà máy "${row.companyName}" (#${row.id}) sang "${nextLabel}"?`,
    confirmText: 'Xác nhận',
    variant: 'warning',
  })
  if (!ok) return

  const raw = row.raw || {}
  const payload = {
    tenNhaMay: raw.tenNhaMay ?? row.companyName,
    khuCongNghiep: raw.khuCongNghiep ?? null,
    tinhThanhPho: raw.tinhThanhPho ?? null,
    diaChiChiTiet: raw.diaChiChiTiet ?? null,
    nganhNgheSanXuat: raw.nganhNgheSanXuat ?? null,
    trangThaiHopTac: nextActive,
  }

  setSaving(row.id, true)
  try {
    const res = await fetch(`/api/nha-may/${encodeURIComponent(row.id)}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    const data = await res.json().catch(() => ({}))
    if (!res.ok) throw new Error(data.message || `HTTP ${res.status}`)

    const idx = fetchedItems.value.findIndex((item) => item.id === row.id)
    if (idx >= 0) {
      fetchedItems.value[idx] = mapFactory(data)
    }
    showToast(`Đã chuyển trạng thái nhà máy "${row.companyName}" sang "${nextLabel}".`)
  } catch (err) {
    showToast(err.message || 'Cập nhật trạng thái nhà máy thất bại.', 'danger')
  } finally {
    setSaving(row.id, false)
  }
}

onMounted(loadFactories)

const allItems = computed(() => {
  const list = props.items.length > 0 ? props.items : fetchedItems.value
  return isHr() ? list.filter((c) => c.status === 'active') : list
})
const isLoading = computed(() => props.loading || isFetching.value)

const STATUS = {
  active: { label: 'Hoạt động', tone: 'success' },
  inactive: { label: 'Ngừng', tone: 'secondary' },
}

const empty = () => ({ search: '', area: '', status: '' })
const draft = reactive(empty())
const applied = ref(empty())

const norm = (s) => String(s ?? '').toLowerCase()
const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return allItems.value.filter((c) => {
    if (q && ![c.companyName, c.shortName, c.industry].some((v) => norm(v).includes(q))) return false
    if (f.area && !norm(c.area).includes(norm(f.area))) return false
    if (f.status && c.status !== f.status) return false
    return true
  })
})
const activeCount = computed(() => Object.values(applied.value).filter(Boolean).length)

const stats = computed(() => [
  { label: 'Hoạt động', value: filtered.value.filter((c) => c.status === 'active').length, icon: 'bi-check-circle', tone: 'green' },
  { label: 'Ngừng', value: filtered.value.filter((c) => c.status === 'inactive').length, icon: 'bi-pause-circle', tone: 'slate' },
])

function apply() { applied.value = { ...draft } }
function clear() { Object.assign(draft, empty()); apply() }

const columns = [
  { key: 'id', label: 'Mã nhà máy', sortable: true, nowrap: true },
  { key: 'companyName', label: 'Nhà máy', sortable: true, nowrap: true },
  { key: 'industry', label: 'Ngành', nowrap: true },
  { key: 'area', label: 'Khu vực', nowrap: true },
  { key: 'contactName', label: 'Liên hệ', nowrap: true },
  { key: 'status', label: 'Trạng thái', sortable: true },
]
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Quản lý nhà máy</h1>
        <p class="gt-page-sub">{{ filtered.length }} nhà máy · Doanh nghiệp / khách hàng tuyển dụng</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button v-if="isAdminOrLeader()" type="button" class="btn btn-success btn-sm" @click="openAddFactory"><i class="bi bi-plus-lg me-1" />Thêm nhà máy</button>
      </div>
    </div>

    <FilterPanel :active-count="activeCount" @apply="apply" @clear="clear">
      <div class="col-12 col-md-6 col-xl-6">
        <label class="form-label">Tìm kiếm</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-search" /></span>
          <input v-model="draft.search" class="form-control" placeholder="Tên nhà máy / ngành" />
        </div>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Khu vực</label>
        <input v-model="draft.area" class="form-control" placeholder="Khu vực" />
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Trạng thái</label>
        <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
          <option value="">Tất cả</option>
          <option v-for="(s, k) in STATUS" :key="k" :value="k">{{ s.label }}</option>
        </select>
      </div>
    </FilterPanel>

    <div class="gt-stats">
      <div v-for="s in stats" :key="s.label" class="gt-stat">
        <span class="gt-stat-icon" :class="`tone-${s.tone}`"><i class="bi" :class="s.icon" /></span>
        <div>
          <div class="gt-stat-label">{{ s.label }}</div>
          <div class="gt-stat-value">{{ s.value }}</div>
        </div>
      </div>
    </div>

    <DataTableCard
      :rows="filtered"
      :columns="columns"
      :loading="isLoading"
      entity="nhà máy"
      empty-text="Chưa có nhà máy."
      :default-sort="{ key: 'id', order: 'desc' }"
      clickable
      @row-click="openEditFactory"
      @view="openEditFactory"
      @edit="openEditFactory"
      @delete="handleDeleteFactory"
    >
      <template #cell-id="{ row }">
        <span class="text-muted font-monospace small">{{ row.id }}</span>
      </template>
      <template #cell-companyName="{ row }">
        <a href="#" class="gt-link" @click.prevent>{{ row.companyName }}</a>
      </template>
      <template #cell-status="{ row }">
        <button
          v-if="STATUS[row.status] && isAdminOrLeader()"
          type="button"
          class="badge gt-status gt-status-toggle-btn"
          :class="`gt-status-${STATUS[row.status].tone}`"
          :disabled="savingIds.has(row.id)"
          title="Bấm để chuyển trạng thái"
          @click.stop="handleToggleStatus(row)"
        >
          <span v-if="savingIds.has(row.id)" class="spinner-border spinner-border-sm me-1" />
          {{ STATUS[row.status].label }}
        </button>
        <span v-else-if="STATUS[row.status]" class="badge gt-status" :class="`gt-status-${STATUS[row.status].tone}`">
          {{ STATUS[row.status].label }}
        </span>
        <span v-else>—</span>
      </template>
    </DataTableCard>

    <AddFactoryModal
      :open="showAddFactoryModal"
      :factory="editingFactory"
      @close="showAddFactoryModal = false"
      @saved="handleFactorySaved"
    />
  </div>
</template>

<style scoped>
.gt-status-toggle-btn {
  border: none;
  cursor: pointer;
  transition: opacity 0.15s ease, transform 0.12s ease;
}

.gt-status-toggle-btn:hover:not(:disabled) {
  opacity: 0.85;
  transform: translateY(-1px);
}

.gt-status-toggle-btn:disabled {
  opacity: 0.6;
  cursor: wait;
}
</style>
