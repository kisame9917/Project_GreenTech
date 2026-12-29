<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import FilterPanel from '../shared/FilterPanel.vue'
import DataTableCard from '../shared/DataTableCard.vue'
import AddCandidateProjectModal from './AddCandidateProjectModal.vue'
import AddWorkerProjectModal from './AddWorkerProjectModal.vue'
import { clearAuthUser, isAdmin, isAdminOrLeader, isHr } from '../../utils/auth.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'

const router = useRouter()

const props = defineProps({
  title: { type: String, default: '' }, // do router truyền vào (Header dùng), không hiển thị ở đây
  // 'candidate' | 'worker'
  projectType: { type: String, default: 'candidate' },
  // Dữ liệu từ API (nối database sau). Mỗi phần tử:
  // id, name, client (tên công ty), area, industry, pl, classification,
  // cv, rp, waitOb, ob (số), updatedAt (yyyy-mm-dd), status ('running'|'paused'|'closed')
  items: { type: Array, default: () => [] },
  loading: { type: Boolean, default: false },
})

const fetchedItems = ref([])
const isFetching = ref(false)
const savingIds = ref(new Set())
const actionError = ref('')
const showAddCandidateProjectModal = ref(false)
const editingCandidateProject = ref(null)
const showAddWorkerProjectModal = ref(false)
const editingWorkerProject = ref(null)

function openAddProjectModal() {
  if (props.projectType === 'candidate') {
    editingCandidateProject.value = null
    showAddCandidateProjectModal.value = true
  } else if (props.projectType === 'worker') {
    editingWorkerProject.value = null
    showAddWorkerProjectModal.value = true
  }
}

function openEditProject(row) {
  if (props.projectType === 'candidate') {
    editingCandidateProject.value = row.raw || null
    showAddCandidateProjectModal.value = true
  } else if (props.projectType === 'worker') {
    editingWorkerProject.value = row.raw || null
    showAddWorkerProjectModal.value = true
  }
}

function handleProjectSaved(saved) {
  if (saved?.maDuAn) {
    const mapped = mapProject(saved)
    const idx = fetchedItems.value.findIndex((item) => item.id === mapped.id)
    if (idx >= 0) {
      fetchedItems.value[idx] = mapped
    } else {
      fetchedItems.value = [mapped, ...fetchedItems.value]
    }
  } else {
    loadData()
  }
}

async function handleDeleteProject(row) {
  if (!isAdmin()) return
  const endpoint = getEndpoint()
  if (!endpoint) return
  const ok = await confirmDialog({
    title: 'Xóa dự án',
    message: `Bạn có chắc muốn xóa dự án "${row.name}" (#${row.id})?`,
    confirmText: 'Xóa',
  })
  if (!ok) return

  actionError.value = ''
  try {
    const res = await fetch(`${endpoint}/${encodeURIComponent(row.id)}`, {
      method: 'DELETE',
      credentials: 'include',
    })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!res.ok) {
      const data = await res.json().catch(() => ({}))
      throw new Error(data.message || `Không thể xóa dự án (HTTP ${res.status})`)
    }
    fetchedItems.value = fetchedItems.value.filter((item) => item.id !== row.id)
    showToast(`Đã xóa dự án "${row.name}".`)
  } catch (err) {
    actionError.value = err.message || 'Xóa dự án thất bại.'
  }
}

function getEndpoint() {
  return props.projectType === 'candidate'
    ? '/api/du-an-ung-vien'
    : props.projectType === 'worker'
      ? '/api/du-an-cong-nhan'
      : null
}

function setSaving(id, on) {
  const next = new Set(savingIds.value)
  if (on) next.add(id)
  else next.delete(id)
  savingIds.value = next
}

function mapProject(item) {
  return {
    id: item.maDuAn,
    name: item.tenDuAn || '',
    client: item.tenNhaMay || item.maNhaMay || '—',
    area: [item.khuCongNghiep, item.tinhThanhPho].filter(Boolean).join(', ') || '—',
    industry: item.nganhNgheSanXuat || '—',
    pl: item.dauMoiLienHe || '—',
    classification: item.maDuAn || '—',
    hinhThuc: item.hinhThuc,
    cv: 0,
    rp: 0,
    waitOb: 0,
    ob: 0,
    updatedAt: '',
    status: item.trangThai ? 'running' : 'closed',
    raw: item,
  }
}

async function loadData() {
  if (props.items.length > 0) return
  const endpoint = getEndpoint()
  if (!endpoint) {
    fetchedItems.value = []
    return
  }
  isFetching.value = true
  actionError.value = ''
  try {
    const res = await fetch(endpoint, { credentials: 'include' })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    const data = await res.json()
    fetchedItems.value = Array.isArray(data) ? data.map(mapProject) : []
  } catch {
    fetchedItems.value = []
  } finally {
    isFetching.value = false
  }
}

async function handleToggleStatus(row) {
  if (!isAdminOrLeader()) return
  const endpoint = getEndpoint()
  if (!endpoint) return

  const nextRunning = row.status !== 'running'
  const nextLabel = nextRunning ? 'Đang chạy' : 'Đã đóng'
  const ok = await confirmDialog({
    title: 'Xác nhận đổi trạng thái dự án',
    message: `Bạn có chắc muốn chuyển trạng thái dự án "${row.name}" (#${row.code}) sang "${nextLabel}"?`,
    confirmText: 'Xác nhận',
    variant: 'warning',
  })
  if (!ok) return

  setSaving(row.id, true)
  actionError.value = ''
  try {
    const res = await fetch(`${endpoint}/${encodeURIComponent(row.id)}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({ trangThai: nextRunning }),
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
      fetchedItems.value[idx] = mapProject(data)
    }
  } catch (err) {
    actionError.value = err.message || 'Cập nhật trạng thái dự án thất bại'
  } finally {
    setSaving(row.id, false)
  }
}

async function handleToggleHinhThuc(row) {
  if (!isAdminOrLeader() || props.projectType !== 'worker') return
  const endpoint = getEndpoint()
  if (!endpoint) return

  const nextOfficial = row.hinhThuc === false
  const nextLabel = nextOfficial ? 'Chính thức' : 'Thời vụ'
  const ok = await confirmDialog({
    title: 'Xác nhận đổi hình thức dự án',
    message: `Bạn có chắc muốn chuyển hình thức dự án "${row.name}" (#${row.code}) sang "${nextLabel}"?`,
    confirmText: 'Xác nhận',
    variant: 'warning',
  })
  if (!ok) return

  const savingKey = `hinhThuc:${row.id}`
  setSaving(savingKey, true)
  actionError.value = ''
  try {
    const res = await fetch(`${endpoint}/${encodeURIComponent(row.id)}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({ hinhThuc: nextOfficial }),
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
      fetchedItems.value[idx] = mapProject(data)
    }
  } catch (err) {
    actionError.value = err.message || 'Cập nhật hình thức dự án thất bại'
  } finally {
    setSaving(savingKey, false)
  }
}

watch(() => props.projectType, () => {
  loadData()
}, { immediate: true })

const allItems = computed(() => {
  const list = props.items.length > 0 ? props.items : fetchedItems.value
  return isHr() ? list.filter((p) => p.status === 'running') : list
})
const isLoading = computed(() => props.loading || isFetching.value)

const PROFILE = {
  candidate: { label: 'Dự án ứng viên', who: 'ứng viên' },
  worker: { label: 'Dự án công nhân', who: 'công nhân' },
}
const profile = computed(() => PROFILE[props.projectType] ?? PROFILE.candidate)

const STATUS = {
  running: { label: 'Đang chạy', tone: 'success' },
  paused: { label: 'Tạm dừng', tone: 'warning' },
  closed: { label: 'Đã đóng', tone: 'secondary' },
}

const empty = () => ({ search: '', area: '', status: '', hinhThuc: '' })
const draft = reactive(empty())
const applied = ref(empty())

const norm = (s) => String(s ?? '').toLowerCase()
const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return allItems.value.filter((p) => {
    if (q && ![p.name, p.client].some((v) => norm(v).includes(q))) return false
    if (f.area && !norm(p.area).includes(norm(f.area))) return false
    if (f.status && p.status !== f.status) return false
    if (props.projectType === 'worker' && f.hinhThuc) {
      const isOfficial = p.hinhThuc !== false
      if (f.hinhThuc === 'official' && !isOfficial) return false
      if (f.hinhThuc === 'seasonal' && isOfficial) return false
    }
    return true
  })
})
const activeCount = computed(() => Object.values(applied.value).filter(Boolean).length)

const stats = computed(() => {
  const base = [
    { label: 'Tổng dự án', value: filtered.value.length, icon: 'bi-kanban', tone: 'brand' },
    { label: 'Đang chạy', value: filtered.value.filter((p) => p.status === 'running').length, icon: 'bi-play-circle', tone: 'green' },
    { label: 'Đã đóng', value: filtered.value.filter((p) => p.status === 'closed').length, icon: 'bi-stop-circle', tone: 'amber' },
  ]
  if (props.projectType === 'worker') {
    base.push(
      { label: 'Chính thức', value: filtered.value.filter((p) => p.hinhThuc !== false).length, icon: 'bi-briefcase', tone: 'blue' },
      { label: 'Thời vụ', value: filtered.value.filter((p) => p.hinhThuc === false).length, icon: 'bi-clock-history', tone: 'amber' },
    )
  }
  return base
})

function apply() { applied.value = { ...draft } }
function clear() { Object.assign(draft, empty()); apply() }
const fmtDate = (iso) => (iso ? iso.split('-').reverse().join('/') : '—')

const columns = computed(() => {
  const base = [
    { key: 'classification', label: 'Mã dự án', sortable: true, nowrap: true },
    { key: 'name', label: 'Dự án', sortable: true, nowrap: true },
  ]
  if (props.projectType === 'worker') {
    base.push({ key: 'hinhThuc', label: 'Hình thức', nowrap: true })
  }
  base.push(
    { key: 'area', label: 'Khu vực', nowrap: true },
    { key: 'industry', label: 'Ngành nghề', nowrap: true },
    { key: 'pl', label: 'Đầu mối liên hệ' },
    { key: 'status', label: 'Trạng thái', sortable: true },
  )
  return base
})
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">{{ profile.label }}</h1>
        <p class="gt-page-sub">Quản lý dự án dành cho {{ profile.who }}</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button v-if="isAdminOrLeader()" type="button" class="btn btn-success btn-sm" @click="openAddProjectModal"><i class="bi bi-plus-lg me-1" />Thêm dự án mới</button>
      </div>
    </div>

    <FilterPanel :active-count="activeCount" @apply="apply" @clear="clear">
      <div class="col-12 col-md-6" :class="projectType === 'worker' ? 'col-xl-4' : 'col-xl-6'">
        <label class="form-label">Tìm kiếm</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-search" /></span>
          <input v-model="draft.search" class="form-control" placeholder="Dự án / công ty" />
        </div>
      </div>
      <div class="col-12 col-md-6" :class="projectType === 'worker' ? 'col-xl-3' : 'col-xl-3'">
        <label class="form-label">Khu vực</label>
        <input v-model="draft.area" class="form-control" placeholder="Khu vực" />
      </div>
      <div v-if="projectType === 'worker'" class="col-12 col-md-6 col-xl-2">
        <label class="form-label">Hình thức</label>
        <select v-model="draft.hinhThuc" class="form-select" :class="{ 'is-empty': !draft.hinhThuc }">
          <option value="">Tất cả</option>
          <option value="official">Chính thức</option>
          <option value="seasonal">Thời vụ</option>
        </select>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Trạng thái</label>
        <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
          <option value="">Tất cả dự án</option>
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
      entity="dự án"
      :title="`Danh sách ${profile.label.toLowerCase()}`"
      empty-text="Chưa có dự án."
      :default-sort="{ key: 'id', order: 'desc' }"
      clickable
      @row-click="openEditProject"
      @view="openEditProject"
      @edit="openEditProject"
      @delete="handleDeleteProject"
    >
      <template #cell-name="{ row }">
        <a href="#" class="gt-link" @click.prevent>{{ row.name }}</a>
        <div class="small text-muted fw-normal">{{ row.client }}</div>
      </template>
      <template #cell-hinhThuc="{ row }">
        <button
          v-if="isAdminOrLeader()"
          type="button"
          class="badge gt-status gt-status-toggle-btn"
          :class="row.hinhThuc === false ? 'gt-status-warning' : 'gt-status-info'"
          :disabled="savingIds.has(`hinhThuc:${row.id}`)"
          title="Bấm để chuyển hình thức"
          @click.stop="handleToggleHinhThuc(row)"
        >
          <span v-if="savingIds.has(`hinhThuc:${row.id}`)" class="spinner-border spinner-border-sm me-1" />
          {{ row.hinhThuc === false ? 'Thời vụ' : 'Chính thức' }}
        </button>
        <span
          v-else
          class="badge gt-status"
          :class="row.hinhThuc === false ? 'gt-status-warning' : 'gt-status-info'"
        >
          {{ row.hinhThuc === false ? 'Thời vụ' : 'Chính thức' }}
        </span>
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

    <AddCandidateProjectModal
      :open="showAddCandidateProjectModal"
      :project="editingCandidateProject"
      @close="showAddCandidateProjectModal = false"
      @saved="handleProjectSaved"
    />

    <AddWorkerProjectModal
      :open="showAddWorkerProjectModal"
      :project="editingWorkerProject"
      @close="showAddWorkerProjectModal = false"
      @saved="handleProjectSaved"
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
