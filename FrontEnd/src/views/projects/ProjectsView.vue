<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import FilterPanel from '../shared/FilterPanel.vue'
import DataTableCard from '../shared/DataTableCard.vue'
import { clearAuthUser, isAdmin } from '../../utils/auth.js'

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
    cv: 0,
    rp: 0,
    waitOb: 0,
    ob: 0,
    updatedAt: '',
    status: item.trangThai ? 'running' : 'closed',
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
  if (!isAdmin()) return
  const endpoint = getEndpoint()
  if (!endpoint) return

  const nextRunning = row.status !== 'running'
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

watch(() => props.projectType, () => {
  loadData()
}, { immediate: true })

const allItems = computed(() => (props.items.length > 0 ? props.items : fetchedItems.value))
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

const empty = () => ({ search: '', area: '', status: '' })
const draft = reactive(empty())
const applied = ref(empty())

const norm = (s) => String(s ?? '').toLowerCase()
const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return allItems.value.filter((p) => {
    if (q && ![p.name, p.client, p.area].some((v) => norm(v).includes(q))) return false
    if (f.area && !norm(p.area).includes(norm(f.area))) return false
    if (f.status && p.status !== f.status) return false
    return true
  })
})
const activeCount = computed(() => Object.values(applied.value).filter(Boolean).length)

const sum = (k) => filtered.value.reduce((n, p) => n + (Number(p[k]) || 0), 0)
const stats = computed(() => [
  { label: 'Tổng dự án', value: filtered.value.length, icon: 'bi-kanban', tone: 'brand' },
  { label: 'Đang chạy', value: filtered.value.filter((p) => p.status === 'running').length, icon: 'bi-play-circle', tone: 'green' },
  { label: 'Tổng CV', value: sum('cv'), icon: 'bi-person-lines-fill', tone: 'blue' },
  { label: 'RP', value: sum('rp'), icon: 'bi-file-earmark-text', tone: 'amber' },
  { label: 'Wait OB', value: sum('waitOb'), icon: 'bi-hourglass-split', tone: 'amber' },
  { label: 'OB', value: sum('ob'), icon: 'bi-person-check', tone: 'green' },
])

function apply() { applied.value = { ...draft } }
function clear() { Object.assign(draft, empty()); apply() }
const fmtDate = (iso) => (iso ? iso.split('-').reverse().join('/') : '—')

const columns = [
  { key: 'name', label: 'Dự án', sortable: true, nowrap: true },
  { key: 'area', label: 'Khu vực', nowrap: true },
  { key: 'industry', label: 'Ngành', nowrap: true },
  { key: 'pl', label: 'PL' },
  { key: 'classification', label: 'Phân loại', nowrap: true },
  { key: 'cv', label: 'CV' },
  { key: 'rp', label: 'RP' },
  { key: 'waitOb', label: 'Wait OB', nowrap: true },
  { key: 'ob', label: 'OB' },
  { key: 'updatedAt', label: 'Cập nhật', sortable: true, nowrap: true },
  { key: 'status', label: 'Trạng thái' },
]
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">{{ profile.label }}</h1>
        <p class="gt-page-sub">Quản lý dự án dành cho {{ profile.who }}</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button type="button" class="btn btn-outline-success btn-sm"><i class="bi bi-download me-1" />Xuất dữ liệu</button>
        <button v-if="isAdmin()" type="button" class="btn btn-success btn-sm"><i class="bi bi-plus-lg me-1" />Thêm dự án mới</button>
      </div>
    </div>

    <div class="gt-stats">
      <div v-for="s in stats" :key="s.label" class="gt-stat">
        <span class="gt-stat-icon" :class="`tone-${s.tone}`"><i class="bi" :class="s.icon" /></span>
        <div>
          <div class="gt-stat-label">{{ s.label }}</div>
          <div class="gt-stat-value">{{ s.value }}</div>
        </div>
      </div>
    </div>

    <FilterPanel :active-count="activeCount" @apply="apply" @clear="clear">
      <div class="col-12 col-md-6 col-xl-6">
        <label class="form-label">Tìm kiếm</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-search" /></span>
          <input v-model="draft.search" class="form-control" placeholder="Dự án / công ty / địa điểm" />
        </div>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Khu vực</label>
        <input v-model="draft.area" class="form-control" />
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Trạng thái</label>
        <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
          <option value="">Tất cả dự án</option>
          <option v-for="(s, k) in STATUS" :key="k" :value="k">{{ s.label }}</option>
        </select>
      </div>
    </FilterPanel>

    <DataTableCard
      :rows="filtered"
      :columns="columns"
      :loading="isLoading"
      entity="dự án"
      empty-text="Chưa có dự án."
      :default-sort="{ key: 'updatedAt', order: 'desc' }"
    >
      <template #cell-name="{ row }">
        <a href="#" class="gt-link" @click.prevent>{{ row.name }}</a>
        <div class="small text-muted fw-normal">{{ row.client }}</div>
      </template>
      <template #cell-updatedAt="{ row }">{{ fmtDate(row.updatedAt) }}</template>
      <template #cell-status="{ row }">
        <button
          v-if="STATUS[row.status] && isAdmin()"
          type="button"
          class="badge gt-status gt-status-toggle-btn"
          :class="`gt-status-${STATUS[row.status].tone}`"
          :disabled="savingIds.has(row.id)"
          title="Bấm để chuyển trạng thái"
          @click="handleToggleStatus(row)"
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
