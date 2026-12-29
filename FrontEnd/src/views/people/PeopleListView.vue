<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { PERSON_STATUS as CANDIDATE_STATUS, DORMITORY } from './constants.js'
import { canCreatePerson, canDelete, canEditOwned, clearAuthUser } from '../../utils/auth.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'
import AddCandidateModal from './AddCandidateModal.vue'
import AddWorkerModal from './AddWorkerModal.vue'

const route = useRoute()
const router = useRouter()

const props = defineProps({
  title: { type: String, default: 'Ứng viên' },
  // Dữ liệu lấy từ API (nối database sau). Mỗi phần tử có các field:
  // id, candidateNo, owner, project, fullName, dob, dormitory ('yes'|'no'), education,
  // language, appliedPosition, department, applicationDate (yyyy-mm-dd), status
  items: { type: Array, default: () => [] },
  loading: { type: Boolean, default: false },
})

const fetchedItems = ref([])
const isFetching = ref(false)
const fetchError = ref('')
const showAddCandidateModal = ref(false)
const editingCandidate = ref(null)
const showWorkerModal = ref(false)
const editingWorker = ref(null)

function openAddModal() {
  if (route.name === 'candidates') {
    editingCandidate.value = null
    showAddCandidateModal.value = true
  } else if (route.name === 'workers') {
    editingWorker.value = null
    showWorkerModal.value = true
  }
}

function openEditPerson(row) {
  if (isWorker.value) {
    editingWorker.value = row.raw || null
    showWorkerModal.value = true
  } else if (isCandidate.value) {
    editingCandidate.value = row.raw || null
    showAddCandidateModal.value = true
  }
}

function handleCandidateCreated() {
  loadData()
}

async function handleDeletePerson(row) {
  if (!canDelete()) return
  const label = isWorker.value ? 'công nhân' : 'ứng viên'
  const ok = await confirmDialog({
    title: `Xóa ${label}`,
    message: `Bạn có chắc muốn xóa ${label} "${row.fullName}" (#${row.id})?`,
    confirmText: 'Xóa',
  })
  if (!ok) return

  const endpoint = isWorker.value ? '/api/cong-nhan' : '/api/ung-vien'
  fetchError.value = ''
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
      throw new Error(data.message || `Không thể xóa ${label} (HTTP ${res.status})`)
    }
    fetchedItems.value = fetchedItems.value.filter((item) => item.id !== row.id)
    const nextSel = new Set(selected.value)
    nextSel.delete(row.id)
    selected.value = nextSel
    showToast(`Đã xóa ${label} "${row.fullName}".`)
  } catch (err) {
    fetchError.value = err.message || `Xóa ${label} thất bại.`
  }
}

async function exportToExcel() {
  const source = selected.value.size > 0
    ? sorted.value.filter((r) => selected.value.has(r.id))
    : sorted.value

  if (!source.length) return

  const { default: XLSX } = await import('xlsx-js-style')

  const exportRows = source.map((r, idx) => {
    const raw = r.raw || {}
    if (isWorker.value) {
      return {
        STT: idx + 1,
        'Mã hồ sơ': r.candidateNo || '',
        'Họ và tên': r.fullName || '',
        'Ngày sinh': r.dob !== '—' ? r.dob : '',
        'Giới tính': r.gender || '',
        'Số CCCD': raw.soCccd || '',
        'Số điện thoại': raw.soDienThoai || '',
        'Địa chỉ CCCD': raw.diaChiCccd || '',
        KTX: DORMITORY[r.dormitory] || '',
        'Học vấn': raw.hocVan || '',
        'Dự án': r.project !== '—' ? r.project : '',
        'Trạng thái': getStatusInfo(r.status).label,
        'Người phụ trách': r.owner !== '—' ? r.owner : '',
        'Ngày tạo': r.applicationDate ? fmtDate(r.applicationDate) : '',
      }
    }
    return {
      STT: idx + 1,
      'Mã hồ sơ': r.candidateNo || '',
      'Họ và tên': r.fullName || '',
      'Ngày sinh': r.dob !== '—' ? r.dob : '',
      'Giới tính': r.gender || '',
      'Số CCCD': raw.soCccd || '',
      'Số điện thoại': raw.soDienThoai || '',
      'Địa chỉ CCCD': raw.diaChiCccd || '',
      KTX: DORMITORY[r.dormitory] || '',
      'Học vấn': raw.hocVan || '',
      'Ngoại ngữ': raw.ngoaiNguTrinhDo || '',
      'Chứng chỉ chuyên môn': raw.chungChiChuyenMon || '',
      'Mức lương mong muốn': raw.mucLuongMongMuon ?? '',
      'Dự án': r.project !== '—' ? r.project : '',
      'Trạng thái': getStatusInfo(r.status).label,
      'Người phụ trách': r.owner !== '—' ? r.owner : '',
      'Ngày tạo': r.applicationDate ? fmtDate(r.applicationDate) : '',
    }
  })

  const titleText = isWorker.value ? 'DANH SÁCH CÔNG NHÂN' : 'DANH SÁCH ỨNG VIÊN'
  const todayIso = new Date().toISOString().slice(0, 10)
  const todayDisplay = todayIso.split('-').reverse().join('/')
  const headers = Object.keys(exportRows[0])
  const dataMatrix = exportRows.map((row) => headers.map((h) => row[h]))

  const aoa = [
    [titleText],
    [`Ngày xuất: ${todayDisplay} — Tổng số: ${exportRows.length}`],
    [],
    headers,
    ...dataMatrix,
  ]

  const ws = XLSX.utils.aoa_to_sheet(aoa)
  const lastCol = headers.length - 1
  const headerRowIdx = 3
  const lastRowIdx = aoa.length - 1

  ws['!merges'] = [
    { s: { r: 0, c: 0 }, e: { r: 0, c: lastCol } },
    { s: { r: 1, c: 0 }, e: { r: 1, c: lastCol } },
  ]

  ws['!rows'] = [
    { hpt: 30 },
    { hpt: 20 },
    { hpt: 8 },
    { hpt: 24 },
  ]

  const thinBorder = {
    top: { style: 'thin', color: { rgb: '000000' } },
    bottom: { style: 'thin', color: { rgb: '000000' } },
    left: { style: 'thin', color: { rgb: '000000' } },
    right: { style: 'thin', color: { rgb: '000000' } },
  }

  // Style tiêu đề chính
  if (ws.A1) {
    ws.A1.s = {
      font: { name: 'Arial', sz: 15, bold: true, color: { rgb: '14532D' } },
      alignment: { horizontal: 'center', vertical: 'center' },
    }
  }

  // Style dòng phụ ngày xuất
  if (ws.A2) {
    ws.A2.s = {
      font: { name: 'Arial', sz: 10, italic: true, color: { rgb: '475569' } },
      alignment: { horizontal: 'center', vertical: 'center' },
    }
  }

  // Style khung bảng cho header và dữ liệu
  for (let r = headerRowIdx; r <= lastRowIdx; r++) {
    for (let c = 0; c <= lastCol; c++) {
      const addr = XLSX.utils.encode_cell({ r, c })
      if (!ws[addr]) ws[addr] = { v: '', t: 's' }

      if (r === headerRowIdx) {
        ws[addr].s = {
          font: { name: 'Arial', sz: 10, bold: true, color: { rgb: 'FFFFFF' } },
          fill: { fgColor: { rgb: '198754' } },
          alignment: { horizontal: 'center', vertical: 'center', wrapText: true },
          border: thinBorder,
        }
      } else {
        ws[addr].s = {
          font: { name: 'Arial', sz: 10, color: { rgb: '0F172A' } },
          alignment: {
            horizontal: c === 0 ? 'center' : 'left',
            vertical: 'center',
            wrapText: true,
          },
          border: thinBorder,
        }
      }
    }
  }

  ws['!cols'] = headers.map((key) => {
    const maxLen = Math.max(
      key.length,
      ...exportRows.map((row) => String(row[key] ?? '').length),
    )
    return { wch: Math.min(Math.max(maxLen + 3, 10), 45) }
  })

  const wb = XLSX.utils.book_new()
  const sheetName = isWorker.value ? 'Danh sách công nhân' : 'Danh sách ứng viên'
  XLSX.utils.book_append_sheet(wb, ws, sheetName)

  const filePrefix = isWorker.value ? 'danh-sach-cong-nhan' : 'danh-sach-ung-vien'
  XLSX.writeFile(wb, `${filePrefix}-${todayIso}.xlsx`)
  showToast(`Đã xuất file Excel (${exportRows.length} dòng).`)
}

const fmtDate = (iso) => (iso ? String(iso).slice(0, 10).split('-').reverse().join('/') : '—')

const isWorker = computed(() => route.name === 'workers')
const isCandidate = computed(() => route.name === 'candidates')

function mapCandidate(item) {
  return {
    id: item.maHoSo,
    candidateNo: item.maHoSo,
    ownerId: item.maNhanVien || '',
    owner: item.tenNhanVien || item.maNhanVien || '—',
    project: item.tenDuAn || item.maDuAn || '—',
    fullName: item.hoTen || '',
    dob: item.ngaySinh ? fmtDate(item.ngaySinh) : '—',
    gender: item.gioiTinh === false ? 'Nữ' : 'Nam',
    phone: item.soDienThoai || '—',
    dormitory: item.ktx ? 'yes' : 'no',
    education: item.hocVan || '—',
    language: item.ngoaiNguTrinhDo || '',
    appliedPosition: item.chungChiChuyenMon || '—',
    department: item.soDienThoai || '',
    applicationDate: item.ngayTao ? String(item.ngayTao).slice(0, 10) : '',
    createdAt: item.ngayTao || '',
    status: item.trangThai || 'Sẵn sàng nhận việc',
    raw: item,
  }
}

async function loadData() {
  if (props.items.length > 0) return
  const endpoint = route.name === 'candidates'
    ? '/api/ung-vien'
    : route.name === 'workers'
      ? '/api/cong-nhan'
      : null
  if (!endpoint) {
    fetchedItems.value = []
    return
  }
  isFetching.value = true
  fetchError.value = ''
  try {
    const res = await fetch(endpoint, { credentials: 'include' })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    const data = await res.json()
    fetchedItems.value = Array.isArray(data) ? data.map(mapCandidate) : []
  } catch (err) {
    fetchError.value = err.message || 'Không thể tải danh sách'
    fetchedItems.value = []
  } finally {
    isFetching.value = false
  }
}

watch(() => route.name, () => {
  loadData()
}, { immediate: true })

const isLoading = computed(() => props.loading || isFetching.value)
const CANDIDATES = computed(() => (props.items.length > 0 ? props.items : fetchedItems.value))
const getStatusInfo = (status) => CANDIDATE_STATUS[status] || { label: status || '—', tone: 'secondary' }

const emptyFilters = () => ({
  search: '', project: '', fullName: '', fromDate: '', toDate: '', owner: '', status: '',
})

const draft = reactive(emptyFilters())
const applied = ref(emptyFilters())
const showFilters = ref(window.innerWidth >= 768) // mobile: thu gọn sẵn để thấy bảng
const page = ref(1)
const limit = ref(10)
const sort = ref({ key: 'applicationDate', order: 'desc' })
const selected = ref(new Set())

const uniq = (key) => [...new Set(CANDIDATES.value.map((c) => c[key]).filter(Boolean))]
const projectOptions = computed(() => uniq('project'))
const ownerOptions = computed(() => uniq('owner'))
const statusOptions = computed(() => (
  isWorker.value
    ? ['Sẵn sàng đi làm', 'Đang làm việc', 'PV trượt', 'Tạm nghỉ', 'Đã nghỉ việc']
    : ['Sẵn sàng nhận việc', 'Đang làm việc', 'Tạm nghỉ', 'PV trượt', 'Đã nghỉ việc']
))

const norm = (s) => String(s ?? '').toLowerCase()
const toIso = (d) => d // applicationDate đã ở dạng yyyy-mm-dd

const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return CANDIDATES.value.filter((c) => {
    if (q && ![c.fullName, c.project, c.phone, c.owner, c.status].some((v) => norm(v).includes(q))) return false
    if (f.project && c.project !== f.project) return false
    if (f.fullName && !norm(c.fullName).includes(norm(f.fullName))) return false
    if (f.owner && c.owner !== f.owner) return false
    if (f.fromDate && toIso(c.applicationDate) < f.fromDate) return false
    if (f.toDate && toIso(c.applicationDate) > f.toDate) return false
    if (f.status && c.status !== f.status) return false
    return true
  })
})

const sorted = computed(() => {
  const { key, order } = sort.value
  const sortField = key === 'applicationDate' ? 'createdAt' : key
  const dir = order === 'asc' ? 1 : -1
  return [...filtered.value].sort((a, b) => {
    const va = a[sortField] ?? ''
    const vb = b[sortField] ?? ''
    if (va !== vb) return (va > vb ? 1 : -1) * dir
    return (a.id > b.id ? 1 : a.id < b.id ? -1 : 0) * dir
  })
})

const totalPages = computed(() => Math.max(1, Math.ceil(sorted.value.length / limit.value)))
const rows = computed(() => sorted.value.slice((page.value - 1) * limit.value, page.value * limit.value))
const pageNumbers = computed(() => {
  const total = totalPages.value, cur = page.value
  const start = Math.max(1, Math.min(cur - 2, total - 4))
  return Array.from({ length: Math.min(5, total) }, (_, i) => start + i)
})

const summary = computed(() => {
  const count = (...keys) => filtered.value.filter((c) => keys.includes(c.status)).length
  return [
    { label: 'Đang làm việc', value: count('Đang làm việc'), icon: 'bi-person-check', tone: 'green' },
    { label: 'Sẵn sàng', value: count('Sẵn sàng nhận việc', 'Sẵn sàng đi làm'), icon: 'bi-person-plus', tone: 'blue' },
    { label: 'Tạm nghỉ', value: count('Tạm nghỉ'), icon: 'bi-pause-circle', tone: 'amber' },
    { label: 'PV trượt', value: count('PV trượt'), icon: 'bi-x-circle', tone: 'red' },
    { label: 'Đã nghỉ việc', value: count('Đã nghỉ việc'), icon: 'bi-person-dash', tone: 'slate' },
  ]
})

const activeFilterCount = computed(() =>
  Object.entries(applied.value).filter(([, v]) => (Array.isArray(v) ? v.length : v)).length)

const allPageSelected = computed(() => rows.value.length > 0 && rows.value.every((r) => selected.value.has(r.id)))

function applyFilters() {
  applied.value = { ...draft }
  page.value = 1
  selected.value = new Set()
}
function clearFilters() {
  Object.assign(draft, emptyFilters())
  applyFilters()
}
function setSort(key) {
  sort.value = sort.value.key === key
    ? { key, order: sort.value.order === 'asc' ? 'desc' : 'asc' }
    : { key, order: 'asc' }
}
function toggleRow(id) {
  const s = new Set(selected.value)
  s.has(id) ? s.delete(id) : s.add(id)
  selected.value = s
}
function togglePage() {
  const s = new Set(selected.value)
  rows.value.forEach((r) => (allPageSelected.value ? s.delete(r.id) : s.add(r.id)))
  selected.value = s
}
function goPage(p) {
  page.value = Math.min(Math.max(1, p), totalPages.value)
}
function changeLimit() {
  page.value = 1
  selected.value = new Set()
}

const columns = computed(() => {
  if (isWorker.value) {
    return [
      { key: 'candidateNo', label: 'Mã hồ sơ', sortable: true },
      { key: 'fullName', label: 'Họ tên', sortable: true },
      { key: 'project', label: 'Dự án' },
      { key: 'dob', label: 'Ngày sinh' },
      { key: 'gender', label: 'Giới tính' },
      { key: 'phone', label: 'Số điện thoại' },
      { key: 'dormitory', label: 'KTX' },
      { key: 'education', label: 'Học vấn' },
      { key: 'applicationDate', label: 'Ngày tạo', sortable: true },
      { key: 'status', label: 'Trạng thái' },
      // { key: 'owner', label: 'Người phụ trách' },
    ]
  }
  return [
    { key: 'candidateNo', label: 'Mã hồ sơ', sortable: true },
    { key: 'fullName', label: 'Họ tên', sortable: true },
    { key: 'project', label: 'Dự án' },
    { key: 'dob', label: 'Ngày sinh' },
    { key: 'dormitory', label: 'KTX' },
    { key: 'education', label: 'Học vấn' },
    { key: 'language', label: 'Ngoại ngữ' },
    { key: 'appliedPosition', label: 'Chứng chỉ - SĐT' },
    { key: 'applicationDate', label: 'Ngày tạo', sortable: true },
    { key: 'status', label: 'Trạng thái', sortable: true },
    // { key: 'owner', label: 'Người phụ trách' },
  ]
})
</script>

<template>
  <div class="gt-page">
    <!-- Page header -->
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Danh sách {{ title.toLowerCase() }}</h1>
        <p class="gt-page-sub">{{ filtered.length }} {{ title.toLowerCase() }}</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button
          type="button"
          class="btn btn-outline-success btn-sm"
          :disabled="!sorted.length"
          @click="exportToExcel"
        >
          <i class="bi bi-file-earmark-excel me-1" />Xuất dữ liệu
        </button>
        <button v-if="canCreatePerson()" type="button" class="btn btn-success btn-sm" @click="openAddModal"><i class="bi bi-plus-lg me-1" />Thêm {{ title.toLowerCase() }}</button>
      </div>
    </div>

    <!-- Filter bar (top) -->
    <section class="gt-card gt-filter">
      <button type="button" class="gt-filter-head" :aria-expanded="showFilters" @click="showFilters = !showFilters">
        <span class="d-flex align-items-center gap-2 fw-semibold">
          <i class="bi bi-funnel" /> Bộ lọc
          <span v-if="activeFilterCount" class="badge rounded-pill gt-badge-soft">{{ activeFilterCount }} đang áp dụng</span>
        </span>
        <i class="bi bi-chevron-down gt-filter-chevron" :class="{ open: showFilters }" />
      </button>

      <form v-show="showFilters" class="gt-filter-body" @submit.prevent="applyFilters">
        <div class="row g-3">
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Tìm kiếm tổng quát</label>
            <div class="input-group">
              <span class="input-group-text"><i class="bi bi-search" /></span>
              <input v-model="draft.search" class="form-control" placeholder="Tên, dự án, SĐT..." />
            </div>
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Trạng thái</label>
            <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
              <option value="">Tất cả</option>
              <option v-for="st in statusOptions" :key="st" :value="st">{{ st }}</option>
            </select>
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Dự án</label>
            <select v-model="draft.project" class="form-select" :class="{ 'is-empty': !draft.project }">
              <option value="">Tất cả</option>
              <option v-for="p in projectOptions" :key="p" :value="p">{{ p }}</option>
            </select>
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Tên {{ title.toLowerCase() }}</label>
            <input v-model="draft.fullName" class="form-control" />
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Từ ngày</label>
            <input v-model="draft.fromDate" type="date" class="form-control" :class="{ 'is-empty': !draft.fromDate }" />
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Đến ngày</label>
            <input v-model="draft.toDate" type="date" class="form-control" :class="{ 'is-empty': !draft.toDate }" />
          </div>
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Người phụ trách</label>
            <select v-model="draft.owner" class="form-select" :class="{ 'is-empty': !draft.owner }">
              <option value="">Tất cả</option>
              <option v-for="o in ownerOptions" :key="o" :value="o">{{ o }}</option>
            </select>
          </div>
        </div>

        <div class="gt-filter-actions">
          <button type="button" class="btn btn-outline-secondary btn-sm" @click="clearFilters">Xóa lọc</button>
          <button type="submit" class="btn btn-success btn-sm px-3"><i class="bi bi-search me-1" />Lọc</button>
        </div>
      </form>
    </section>

    <!-- Summary -->
    <div class="gt-stats">
      <div v-for="s in summary" :key="s.label" class="gt-stat">
        <span class="gt-stat-icon" :class="`tone-${s.tone}`"><i class="bi" :class="s.icon" /></span>
        <div>
          <div class="gt-stat-label">{{ s.label }}</div>
          <div class="gt-stat-value">{{ s.value }}</div>
        </div>
      </div>
    </div>

    <!-- Table (below) -->
    <section class="gt-card gt-table-card">
      <div class="gt-table-toolbar">
        <span class="fw-semibold text-secondary small">Danh sách {{ title.toLowerCase() }}</span>
        <select v-model.number="limit" class="form-select form-select-sm w-auto" @change="changeLimit">
          <option v-for="s in [10, 20, 50]" :key="s" :value="s">{{ s }} dòng/trang</option>
        </select>
      </div>

      <div v-if="selected.size" class="gt-bulkbar">
        <span>Đã chọn {{ selected.size }} {{ title.toLowerCase() }}</span>
        <div class="d-flex gap-2">
          <button type="button" class="btn btn-sm btn-outline-secondary" @click="selected = new Set()">Bỏ chọn</button>
          <button v-if="canDelete()" type="button" class="btn btn-sm btn-danger"><i class="bi bi-trash me-1" />Xóa đã chọn</button>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table gt-table align-middle mb-0">
          <thead>
            <tr>
              <th class="gt-col-check">
                <input type="checkbox" class="form-check-input" :checked="allPageSelected" title="Chọn tất cả trang này" @change="togglePage" />
              </th>
              <th
                v-for="col in columns"
                :key="col.key"
                :class="{ sortable: col.sortable }"
                @click="col.sortable && setSort(col.key)"
              >
                {{ col.label }}
                <i
                  v-if="col.sortable"
                  class="bi ms-1"
                  :class="sort.key === col.key ? (sort.order === 'asc' ? 'bi-sort-up' : 'bi-sort-down') : 'bi-arrow-down-up opacity-25'"
                />
              </th>
              <!-- <th class="gt-col-actions" /> -->
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="r in rows"
              :key="r.id"
              :class="{ 'table-active': selected.has(r.id), 'gt-row-clickable': isWorker || isCandidate }"
              @click="openEditPerson(r)"
            >
              <td class="gt-col-check" @click.stop>
                <input type="checkbox" class="form-check-input" :checked="selected.has(r.id)" @change="toggleRow(r.id)" />
              </td>
              <td class="text-muted font-monospace small">#{{ r.candidateNo }}</td>
              <td class="nw"><a href="#" class="gt-link" @click.prevent>{{ r.fullName }}</a></td>
              <td class="nw">{{ r.project }}</td>
              <td class="nw">{{ r.dob }}</td>
              <template v-if="isWorker">
                <td class="nw">{{ r.gender }}</td>
                <td class="nw">{{ r.phone }}</td>
                <td>{{ DORMITORY[r.dormitory] }}</td>
                <td class="nw">{{ r.education }}</td>
              </template>
              <template v-else>
                <td>{{ DORMITORY[r.dormitory] }}</td>
                <td class="nw">{{ r.education }}</td>
                <td class="nw">{{ r.language || '—' }}</td>
                <td class="gt-col-pos">
                  <div class="small">{{ r.appliedPosition }}</div>
                  <div class="small text-muted">{{ r.department }}</div>
                </td>
              </template>
              <td class="nw">{{ fmtDate(r.applicationDate) }}</td>
              <td>
                <span class="badge gt-status" :class="`gt-status-${getStatusInfo(r.status).tone}`">
                  {{ getStatusInfo(r.status).label }}
                </span>
              </td>
              <!-- <td v-if="!isWorker" class="nw">{{ r.owner }}</td> -->
              <!--
              <td class="text-nowrap gt-col-actions" @click.stop>
                <button v-if="canEditOwned(r.ownerId)" type="button" class="gt-row-btn" title="Sửa" @click="openEditPerson(r)"><i class="bi bi-pencil-square" /></button>
                <button v-if="canDelete()" type="button" class="gt-row-btn text-danger" title="Xóa" @click="handleDeletePerson(r)"><i class="bi bi-trash" /></button>
              </td>
              -->
            </tr>
            <tr v-if="!rows.length">
              <td :colspan="columns.length + 1" class="text-center text-muted py-5">
                <template v-if="isLoading">
                  <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu...
                </template>
                <template v-else-if="fetchError">
                  <i class="bi bi-exclamation-triangle text-danger fs-3 d-block mb-1" />Lỗi tải dữ liệu: {{ fetchError }}
                </template>
                <template v-else>
                  <i class="bi bi-inbox fs-3 d-block mb-1" />Chưa có dữ liệu {{ title.toLowerCase() }}.
                </template>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <div class="gt-table-footer">
        <span class="small text-muted">
          Hiển thị {{ sorted.length ? (page - 1) * limit + 1 : 0 }}–{{ Math.min(page * limit, sorted.length) }} / {{ sorted.length }}
        </span>
        <nav aria-label="Phân trang">
          <ul class="pagination pagination-sm gt-pagination mb-0">
            <li class="page-item" :class="{ disabled: page === 1 }">
              <button class="page-link" @click="goPage(page - 1)"><i class="bi bi-chevron-left" /></button>
            </li>
            <li v-for="n in pageNumbers" :key="n" class="page-item" :class="{ active: n === page }">
              <button class="page-link" @click="goPage(n)">{{ n }}</button>
            </li>
            <li class="page-item" :class="{ disabled: page === totalPages }">
              <button class="page-link" @click="goPage(page + 1)"><i class="bi bi-chevron-right" /></button>
            </li>
          </ul>
        </nav>
      </div>
    </section>

    <AddCandidateModal
      :open="showAddCandidateModal"
      :candidate="editingCandidate"
      @close="showAddCandidateModal = false"
      @saved="handleCandidateCreated"
    />

    <AddWorkerModal
      :open="showWorkerModal"
      :worker="editingWorker"
      @close="showWorkerModal = false"
      @saved="handleCandidateCreated"
    />
  </div>
</template>

<style scoped>
.gt-row-clickable {
  cursor: pointer;
}
</style>
