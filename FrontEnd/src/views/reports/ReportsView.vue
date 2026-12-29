<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { clearAuthUser } from '../../utils/auth.js'
import { showToast } from '../../utils/toast.js'
import './reports.css'

defineProps({
  title: { type: String, default: 'Thống kê' },
})

const router = useRouter()

const candidates = ref([])
const workers = ref([])
const candidateProjects = ref([])
const workerProjects = ref([])
const loading = ref(false)
const fetchError = ref('')

function toDateStr(d) {
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}

function getPresetRange(presetKey) {
  if (presetKey === 'all') return { fromDate: '', toDate: '' }
  const now = new Date()
  if (presetKey === 'day') return { fromDate: toDateStr(now), toDate: toDateStr(now) }
  if (presetKey === 'month') {
    const first = new Date(now.getFullYear(), now.getMonth(), 1)
    return { fromDate: toDateStr(first), toDate: toDateStr(now) }
  }
  const diff = (now.getDay() + 6) % 7
  const mon = new Date(now)
  mon.setDate(now.getDate() - diff)
  return { fromDate: toDateStr(mon), toDate: toDateStr(now) }
}

const preset = ref('all')
const filters = reactive({ fromDate: '', toDate: '', owner: '' })
const activeView = ref('hr') // 'hr' | 'project' | 'factory'
const projectTab = ref('all') // 'all' | 'candidate' | 'worker'

function selectPreset(key) {
  preset.value = key
  const r = getPresetRange(key)
  filters.fromDate = r.fromDate
  filters.toDate = r.toDate
}

function onManualDate() {
  preset.value = ''
}

function resetFilter() {
  preset.value = 'all'
  filters.fromDate = ''
  filters.toDate = ''
  filters.owner = ''
}

async function loadData() {
  loading.value = true
  fetchError.value = ''
  try {
    const [candRes, workRes, candProjRes, workProjRes] = await Promise.all([
      fetch('/api/ung-vien', { credentials: 'include' }),
      fetch('/api/cong-nhan', { credentials: 'include' }),
      fetch('/api/du-an-ung-vien', { credentials: 'include' }),
      fetch('/api/du-an-cong-nhan', { credentials: 'include' }),
    ])
    if (candRes.status === 401 || workRes.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!candRes.ok) throw new Error(`Lỗi tải ứng viên (HTTP ${candRes.status})`)
    if (!workRes.ok) throw new Error(`Lỗi tải công nhân (HTTP ${workRes.status})`)

    const [candData, workData, candProjData, workProjData] = await Promise.all([
      candRes.json(),
      workRes.json(),
      candProjRes.ok ? candProjRes.json().catch(() => []) : [],
      workProjRes.ok ? workProjRes.json().catch(() => []) : [],
    ])
    candidates.value = Array.isArray(candData) ? candData : []
    workers.value = Array.isArray(workData) ? workData : []
    candidateProjects.value = Array.isArray(candProjData) ? candProjData : []
    workerProjects.value = Array.isArray(workProjData) ? workProjData : []
  } catch (err) {
    fetchError.value = err.message || 'Không thể tải dữ liệu thống kê.'
    candidates.value = []
    workers.value = []
    candidateProjects.value = []
    workerProjects.value = []
  } finally {
    loading.value = false
  }
}

onMounted(loadData)

function classifyStatus(rawStatus) {
  const s = String(rawStatus || '').trim().toLowerCase()
  if (s === 'đang làm việc') return 'working'
  if (s === 'sẵn sàng nhận việc' || s === 'sẵn sàng đi làm') return 'ready'
  if (s === 'tạm nghỉ') return 'paused'
  if (s === 'pv trượt') return 'failed'
  if (s === 'đã nghỉ việc') return 'resigned'
  return 'ready'
}

function normalizeRecord(item, type) {
  const ownerKey = item.maNhanVien || item.tenNhanVien || 'Chưa phân công'
  const ownerName = item.tenNhanVien || item.maNhanVien || 'Chưa phân công'
  const projectKey = item.maDuAn || item.tenDuAn || 'Chưa gắn dự án'
  const projectName = item.tenDuAn || item.maDuAn || 'Chưa gắn dự án'
  const createdDate = item.ngayTao ? String(item.ngayTao).slice(0, 10) : ''
  return {
    type,
    ownerKey,
    ownerName,
    projectId: item.maDuAn || '',
    projectKey: `${type}:${projectKey}`,
    projectName,
    createdDate,
    statusBucket: classifyStatus(item.trangThai),
    raw: item,
  }
}

const allRecords = computed(() => [
  ...candidates.value.map((c) => normalizeRecord(c, 'candidate')),
  ...workers.value.map((w) => normalizeRecord(w, 'worker')),
])

const ownerOptions = computed(() => {
  const map = new Map()
  for (const r of allRecords.value) {
    if (!map.has(r.ownerKey)) map.set(r.ownerKey, r.ownerName)
  }
  return Array.from(map.entries())
    .map(([id, name]) => ({ id, name }))
    .sort((a, b) => a.name.localeCompare(b.name, 'vi'))
})

const filteredRecords = computed(() =>
  allRecords.value.filter((r) => {
    if (filters.owner && r.ownerKey !== filters.owner) return false
    if (filters.fromDate && (!r.createdDate || r.createdDate < filters.fromDate)) return false
    if (filters.toDate && (!r.createdDate || r.createdDate > filters.toDate)) return false
    return true
  }),
)

function summarize(list) {
  const acc = { total: 0, candidate: 0, worker: 0, working: 0, ready: 0, paused: 0, failed: 0, resigned: 0 }
  for (const r of list) {
    acc.total++
    if (r.type === 'candidate') acc.candidate++
    else acc.worker++
    acc[r.statusBucket]++
  }
  return acc
}

const summary = computed(() => summarize(filteredRecords.value))
const num = (v) => Number(v || 0).toLocaleString('vi-VN')
const pctStr = (part, total) => (total ? `${((part / total) * 100).toFixed(1)}%` : '0%')
const pctNum = (part, total) => (total ? Math.round((part / total) * 1000) / 10 : 0)

const kpiCards = computed(() => {
  const s = summary.value
  return [
    {
      label: 'Tổng hồ sơ',
      value: num(s.total),
      sub: `${num(s.candidate)} Ứng viên · ${num(s.worker)} Công nhân`,
      icon: 'bi-people',
      tone: 'brand',
    },
    {
      label: 'Đang làm việc',
      value: num(s.working),
      sub: `${pctStr(s.working, s.total)} tổng hồ sơ`,
      icon: 'bi-person-check',
      tone: 'green',
    },
    {
      label: 'Sẵn sàng',
      value: num(s.ready),
      sub: `${pctStr(s.ready, s.total)} tổng hồ sơ`,
      icon: 'bi-clock-history',
      tone: 'blue',
    },
    {
      label: 'Tạm nghỉ',
      value: num(s.paused),
      sub: `${pctStr(s.paused, s.total)} tổng hồ sơ`,
      icon: 'bi-pause-circle',
      tone: 'amber',
    },
    {
      label: 'PV trượt',
      value: num(s.failed),
      sub: `${pctStr(s.failed, s.total)} tổng hồ sơ`,
      icon: 'bi-x-circle',
      tone: 'indigo',
    },
    {
      label: 'Đã nghỉ việc',
      value: num(s.resigned),
      sub: `${pctStr(s.resigned, s.total)} tổng hồ sơ`,
      icon: 'bi-person-dash',
      tone: 'slate',
    },
  ]
})

const statusBars = computed(() => {
  const s = summary.value
  const total = Math.max(s.total, 1)
  return [
    { label: 'Đang làm việc', value: s.working, cls: 'bar-green' },
    { label: 'Sẵn sàng nhận việc / đi làm', value: s.ready, cls: 'bar-blue' },
    { label: 'Tạm nghỉ', value: s.paused, cls: 'bar-amber' },
    { label: 'PV trượt', value: s.failed, cls: 'bar-indigo' },
    { label: 'Đã nghỉ việc', value: s.resigned, cls: 'bar-slate' },
  ].map((b) => ({
    ...b,
    pct: s.total ? Math.max((b.value / total) * 100, b.value ? 4 : 0) : 0,
    pctLabel: pctStr(b.value, s.total),
  }))
})

// Bảng hiệu suất theo Người phụ trách (HR)
const ownerRows = computed(() => {
  const map = new Map()
  for (const r of filteredRecords.value) {
    if (!map.has(r.ownerKey)) {
      map.set(r.ownerKey, {
        id: r.ownerKey,
        name: r.ownerName,
        candidate: 0,
        worker: 0,
        total: 0,
        working: 0,
        ready: 0,
        failed: 0,
      })
    }
    const row = map.get(r.ownerKey)
    row.total++
    if (r.type === 'candidate') row.candidate++
    else row.worker++
    if (r.statusBucket === 'working') row.working++
    else if (r.statusBucket === 'ready') row.ready++
    else if (r.statusBucket === 'failed') row.failed++
  }
  return Array.from(map.values()).sort((a, b) => b.total - a.total || b.working - a.working)
})

const ownerTotal = computed(() =>
  ownerRows.value.reduce(
    (acc, r) => ({
      candidate: acc.candidate + r.candidate,
      worker: acc.worker + r.worker,
      total: acc.total + r.total,
      working: acc.working + r.working,
      ready: acc.ready + r.ready,
      failed: acc.failed + r.failed,
    }),
    { candidate: 0, worker: 0, total: 0, working: 0, ready: 0, failed: 0 },
  ),
)

// Tra cứu tên nhà máy theo mã/tên dự án
const projectFactoryMap = computed(() => {
  const map = new Map()
  for (const p of [...candidateProjects.value, ...workerProjects.value]) {
    if (p.tenNhaMay) {
      if (p.maDuAn) map.set(p.maDuAn, p.tenNhaMay)
      if (p.tenDuAn) map.set(p.tenDuAn, p.tenNhaMay)
    }
  }
  return map
})

// Bảng thống kê theo Dự án
const projectRows = computed(() => {
  const list = projectTab.value === 'all'
    ? filteredRecords.value
    : filteredRecords.value.filter((r) => r.type === projectTab.value)

  const map = new Map()
  for (const r of list) {
    if (!map.has(r.projectKey)) {
      const factoryName = projectFactoryMap.value.get(r.projectId) || projectFactoryMap.value.get(r.projectName) || ''
      map.set(r.projectKey, {
        id: r.projectKey,
        name: r.projectName,
        factoryName,
        type: r.type,
        typeLabel: r.type === 'candidate' ? 'Ứng viên' : 'Công nhân',
        total: 0,
        working: 0,
        ready: 0,
        paused: 0,
        failed: 0,
        resigned: 0,
      })
    }
    const row = map.get(r.projectKey)
    row.total++
    row[r.statusBucket]++
  }
  return Array.from(map.values()).sort((a, b) => b.total - a.total)
})

const projectTotal = computed(() =>
  projectRows.value.reduce(
    (acc, r) => ({
      total: acc.total + r.total,
      working: acc.working + r.working,
      ready: acc.ready + r.ready,
      paused: acc.paused + r.paused,
      failed: acc.failed + r.failed,
      resigned: acc.resigned + r.resigned,
    }),
    { total: 0, working: 0, ready: 0, paused: 0, failed: 0, resigned: 0 },
  ),
)

// Bảng thống kê theo Nhà máy
const factoryRows = computed(() => {
  const map = new Map()
  for (const r of filteredRecords.value) {
    const factoryName = projectFactoryMap.value.get(r.projectId) || projectFactoryMap.value.get(r.projectName) || 'Chưa gắn nhà máy'
    if (!map.has(factoryName)) {
      map.set(factoryName, {
        id: factoryName,
        name: factoryName,
        candidate: 0,
        worker: 0,
        total: 0,
        working: 0,
        ready: 0,
        paused: 0,
        failed: 0,
        resigned: 0,
      })
    }
    const row = map.get(factoryName)
    row.total++
    if (r.type === 'candidate') row.candidate++
    else row.worker++
    row[r.statusBucket]++
  }
  return Array.from(map.values()).sort((a, b) => b.total - a.total || b.working - a.working)
})

const factoryTotal = computed(() =>
  factoryRows.value.reduce(
    (acc, r) => ({
      candidate: acc.candidate + r.candidate,
      worker: acc.worker + r.worker,
      total: acc.total + r.total,
      working: acc.working + r.working,
      ready: acc.ready + r.ready,
      paused: acc.paused + r.paused,
      failed: acc.failed + r.failed,
      resigned: acc.resigned + r.resigned,
    }),
    { candidate: 0, worker: 0, total: 0, working: 0, ready: 0, paused: 0, failed: 0, resigned: 0 },
  ),
)

function buildStyledSheet(XLSX, titleText, subtitleText, headers, dataRows) {
  const aoa = [[titleText], [subtitleText], [], headers, ...dataRows]
  const ws = XLSX.utils.aoa_to_sheet(aoa)
  const lastCol = headers.length - 1
  const headerRowIdx = 3
  const lastRowIdx = aoa.length - 1

  ws['!merges'] = [
    { s: { r: 0, c: 0 }, e: { r: 0, c: lastCol } },
    { s: { r: 1, c: 0 }, e: { r: 1, c: lastCol } },
  ]
  ws['!rows'] = [{ hpt: 28 }, { hpt: 20 }, { hpt: 8 }, { hpt: 24 }]

  const thinBorder = {
    top: { style: 'thin', color: { rgb: '000000' } },
    bottom: { style: 'thin', color: { rgb: '000000' } },
    left: { style: 'thin', color: { rgb: '000000' } },
    right: { style: 'thin', color: { rgb: '000000' } },
  }

  if (ws.A1) {
    ws.A1.s = {
      font: { name: 'Arial', sz: 14, bold: true, color: { rgb: '14532D' } },
      alignment: { horizontal: 'center', vertical: 'center' },
    }
  }
  if (ws.A2) {
    ws.A2.s = {
      font: { name: 'Arial', sz: 10, italic: true, color: { rgb: '475569' } },
      alignment: { horizontal: 'center', vertical: 'center' },
    }
  }

  for (let r = headerRowIdx; r <= lastRowIdx; r++) {
    const isHeader = r === headerRowIdx
    const isTotal = r === lastRowIdx && dataRows.length > 0
    for (let c = 0; c <= lastCol; c++) {
      const addr = XLSX.utils.encode_cell({ r, c })
      if (!ws[addr]) ws[addr] = { v: '', t: 's' }
      if (isHeader) {
        ws[addr].s = {
          font: { name: 'Arial', sz: 10, bold: true, color: { rgb: 'FFFFFF' } },
          fill: { fgColor: { rgb: '198754' } },
          alignment: { horizontal: 'center', vertical: 'center', wrapText: true },
          border: thinBorder,
        }
      } else {
        ws[addr].s = {
          font: { name: 'Arial', sz: 10, bold: isTotal, color: { rgb: '0F172A' } },
          fill: isTotal ? { fgColor: { rgb: 'F1F5F9' } } : undefined,
          alignment: { horizontal: c === 0 ? 'left' : 'center', vertical: 'center', wrapText: true },
          border: thinBorder,
        }
      }
    }
  }

  ws['!cols'] = headers.map((h, i) => {
    const maxLen = Math.max(h.length, ...dataRows.map((row) => String(row[i] ?? '').length))
    return { wch: Math.min(Math.max(maxLen + 4, 12), 40) }
  })

  return ws
}

async function exportReportExcel() {
  if (!filteredRecords.value.length) return
  const { default: XLSX } = await import('xlsx-js-style')
  const todayIso = toDateStr(new Date())
  const todayDisplay = todayIso.split('-').reverse().join('/')
  const subtitle = `Ngày xuất: ${todayDisplay} — Tổng hồ sơ: ${filteredRecords.value.length}`

  const ownerHeaders = ['Người phụ trách', 'Ứng viên', 'Công nhân', 'Tổng hồ sơ', 'Đang làm việc', 'Sẵn sàng', 'PV trượt', 'Tỷ lệ đang làm']
  const ownerData = [
    ...ownerRows.value.map((r) => [
      r.name, r.candidate, r.worker, r.total, r.working, r.ready, r.failed, pctStr(r.working, r.total),
    ]),
    [
      'Tổng cộng', ownerTotal.value.candidate, ownerTotal.value.worker, ownerTotal.value.total,
      ownerTotal.value.working, ownerTotal.value.ready, ownerTotal.value.failed,
      pctStr(ownerTotal.value.working, ownerTotal.value.total),
    ],
  ]

  const projectHeaders = ['Tên dự án', 'Loại', 'Tổng hồ sơ', 'Đang làm việc', 'Sẵn sàng', 'Tạm nghỉ', 'PV trượt', 'Đã nghỉ việc', 'Tỷ lệ đang làm']
  const projectData = [
    ...projectRows.value.map((r) => [
      r.name, r.typeLabel, r.total, r.working, r.ready, r.paused, r.failed, r.resigned, pctStr(r.working, r.total),
    ]),
    [
      'Tổng cộng', '', projectTotal.value.total, projectTotal.value.working, projectTotal.value.ready,
      projectTotal.value.paused, projectTotal.value.failed, projectTotal.value.resigned,
      pctStr(projectTotal.value.working, projectTotal.value.total),
    ],
  ]

  const wb = XLSX.utils.book_new()
  XLSX.utils.book_append_sheet(
    wb,
    buildStyledSheet(XLSX, 'THỐNG KÊ HIỆU SUẤT THEO NGƯỜI PHỤ TRÁCH', subtitle, ownerHeaders, ownerData),
    'Theo người phụ trách',
  )
  XLSX.utils.book_append_sheet(
    wb,
    buildStyledSheet(XLSX, 'THỐNG KÊ HỒ SƠ THEO DỰ ÁN', subtitle, projectHeaders, projectData),
    'Theo dự án',
  )
  XLSX.writeFile(wb, `bao-cao-thong-ke-${todayIso}.xlsx`)
  showToast('Đã xuất báo cáo thống kê Excel thành công.')
}
const detailTarget = ref(null) // { mode: 'owner' | 'project', id, name, factoryName?, typeLabel? } | null
const detailType = ref('all') // 'all' | 'candidate' | 'worker'
const detailSearch = ref('')

function openOwnerDetail(row) {
  detailTarget.value = { mode: 'owner', id: row.id, name: row.name }
  detailType.value = 'all'
  detailSearch.value = ''
}

function openProjectDetail(row) {
  detailTarget.value = {
    mode: 'project',
    id: row.id,
    name: row.name,
    factoryName: row.factoryName || '',
    typeLabel: row.typeLabel || '',
  }
  detailType.value = 'all'
  detailSearch.value = ''
}

function openFactoryDetail(row) {
  detailTarget.value = {
    mode: 'factory',
    id: row.id,
    name: row.name,
  }
  detailType.value = 'all'
  detailSearch.value = ''
}

function closeDetailModal() {
  detailTarget.value = null
}

function formatDateVN(val) {
  if (!val) return '—'
  const str = String(val).slice(0, 10)
  const parts = str.split('-')
  if (parts.length !== 3) return str
  return `${parts[2]}/${parts[1]}/${parts[0]}`
}

function formatGender(val) {
  if (val === true) return 'Nam'
  if (val === false) return 'Nữ'
  return '—'
}

function formatCurrency(val) {
  if (val === null || val === undefined || val === '') return '—'
  return `${Number(val).toLocaleString('vi-VN')} đ`
}

function statusBadgeClass(bucket) {
  if (bucket === 'working') return 'text-bg-success'
  if (bucket === 'ready') return 'text-bg-primary'
  if (bucket === 'paused') return 'text-bg-warning'
  if (bucket === 'failed') return 'text-bg-danger'
  return 'text-bg-secondary'
}

const selectedTimeRangeLabel = computed(() => {
  if (filters.fromDate && filters.toDate) {
    if (filters.fromDate === filters.toDate) return `Ngày ${formatDateVN(filters.fromDate)}`
    return `${formatDateVN(filters.fromDate)} → ${formatDateVN(filters.toDate)}`
  }
  if (filters.fromDate) return `Từ ${formatDateVN(filters.fromDate)}`
  if (filters.toDate) return `Đến ${formatDateVN(filters.toDate)}`
  return 'Tất cả thời gian'
})

const detailAllRecords = computed(() => {
  if (!detailTarget.value) return []
  if (detailTarget.value.mode === 'project') {
    return filteredRecords.value.filter((r) => r.projectKey === detailTarget.value.id)
  }
  if (detailTarget.value.mode === 'factory') {
    return filteredRecords.value.filter((r) => {
      const factoryName = projectFactoryMap.value.get(r.projectId) || projectFactoryMap.value.get(r.projectName) || 'Chưa gắn nhà máy'
      return factoryName === detailTarget.value.id
    })
  }
  return filteredRecords.value.filter((r) => r.ownerKey === detailTarget.value.id)
})

const detailRecords = computed(() => {
  const q = detailSearch.value.trim().toLowerCase()
  return detailAllRecords.value.filter((r) => {
    if (detailType.value !== 'all' && r.type !== detailType.value) return false
    if (!q) return true
    const raw = r.raw || {}
    return [
      raw.maHoSo,
      raw.hoTen,
      raw.soCccd,
      raw.soDienThoai,
      raw.diaChiCccd,
      raw.tenDuAn,
      r.ownerName,
      raw.trangThai,
    ]
      .filter(Boolean)
      .some((v) => String(v).toLowerCase().includes(q))
  })
})

const detailSummary = computed(() => summarize(detailAllRecords.value))
</script>

<template>
  <div class="gt-page">
    <!-- Page header -->
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Thống kê tuyển dụng</h1>
        <p class="gt-page-sub">Tổng hợp tình hình ứng viên, công nhân theo người phụ trách và dự án</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="loading" @click="loadData">
          <i class="bi bi-arrow-clockwise me-1" />Làm mới
        </button>
        <button
          type="button"
          class="btn btn-outline-success btn-sm"
          :disabled="!filteredRecords.length"
          @click="exportReportExcel"
        >
          <i class="bi bi-file-earmark-excel me-1" />Xuất dữ liệu
        </button>
      </div>
    </div>

    <!-- Filter bar -->
    <section class="gt-card p-3">
      <div class="row g-3 align-items-end">
        <div class="col-12 col-xl-4">
          <label class="form-label small fw-semibold mb-1">Khoảng thời gian</label>
          <div class="btn-group w-100 gt-preset-group" role="group">
            <button
              v-for="p in [
                { key: 'all', label: 'Tất cả' },
                { key: 'day', label: 'Hôm nay' },
                { key: 'week', label: 'Tuần này' },
                { key: 'month', label: 'Tháng này' },
              ]"
              :key="p.key"
              type="button"
              class="btn btn-sm"
              :class="preset === p.key ? 'btn-success' : 'btn-outline-secondary'"
              @click="selectPreset(p.key)"
            >
              {{ p.label }}
            </button>
          </div>
        </div>

        <div class="col-6 col-md-4 col-xl-2">
          <label class="form-label small fw-semibold mb-1">Từ ngày</label>
          <input v-model="filters.fromDate" type="date" class="form-control form-control-sm" @input="onManualDate" />
        </div>

        <div class="col-6 col-md-4 col-xl-2">
          <label class="form-label small fw-semibold mb-1">Đến ngày</label>
          <input v-model="filters.toDate" type="date" class="form-control form-control-sm" @input="onManualDate" />
        </div>

        <div class="col-8 col-md-3 col-xl-3">
          <label class="form-label small fw-semibold mb-1">Người phụ trách</label>
          <select v-model="filters.owner" class="form-select form-select-sm">
            <option value="">Tất cả người phụ trách</option>
            <option v-for="o in ownerOptions" :key="o.id" :value="o.id">{{ o.name }}</option>
          </select>
        </div>

        <div class="col-4 col-md-1 col-xl-1">
          <button type="button" class="btn btn-outline-secondary btn-sm w-100" title="Đặt lại bộ lọc" @click="resetFilter">
            <i class="bi bi-x-lg" />
          </button>
        </div>
      </div>
    </section>

    <div v-if="fetchError" class="alert alert-danger py-2 px-3 small">
      <i class="bi bi-exclamation-triangle me-1" />{{ fetchError }}
    </div>

    <div v-if="loading" class="gt-card p-5 text-center text-muted">
      <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu thống kê...
    </div>

    <template v-else>
      <!-- KPI + Status Distribution -->
      <section class="gt-report-section">
        <!-- 6 KPI cards -->
        <div class="row g-3">
          <div v-for="card in kpiCards" :key="card.label" class="col-6 col-md-4 col-xl-2">
            <div class="gt-card p-3 h-100 d-flex flex-column justify-content-between">
              <div class="d-flex align-items-center justify-content-between mb-2">
                <span class="small text-muted fw-semibold">{{ card.label }}</span>
                <span class="gt-stat-icon" :class="`tone-${card.tone}`">
                  <i class="bi" :class="card.icon" />
                </span>
              </div>
              <div class="fs-4 fw-bold text-dark lh-sm">{{ card.value }}</div>
              <div class="small text-muted mt-1">{{ card.sub }}</div>
            </div>
          </div>
        </div>

        <!-- Status distribution chart -->
        <div class="gt-card gt-funnel-card">
          <div class="gt-report-subtitle mb-3">
            <i class="bi bi-bar-chart-steps" />
            <span>Tỷ lệ phân bố trạng thái</span>
          </div>
          <div class="gt-funnel-list">
            <div v-for="bar in statusBars" :key="bar.label">
              <div class="d-flex justify-content-between small mb-1">
                <span class="fw-semibold text-dark">{{ bar.label }}</span>
                <span class="text-muted">
                  <strong class="text-dark">{{ num(bar.value) }}</strong> ({{ bar.pctLabel }})
                </span>
              </div>
              <div class="gt-funnel-track">
                <div class="gt-funnel-fill" :class="bar.cls" :style="{ width: `${bar.pct}%` }" />
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- View switcher right above tables: Theo HR | Theo dự án | Theo nhà máy -->
      <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
        <div class="gt-profile-tabs" role="tablist">
          <button
            type="button"
            class="gt-profile-tab"
            :class="{ active: activeView === 'hr' }"
            @click="activeView = 'hr'"
          >
            <i class="bi bi-person-workspace" />Theo HR
          </button>
          <button
            type="button"
            class="gt-profile-tab"
            :class="{ active: activeView === 'project' }"
            @click="activeView = 'project'"
          >
            <i class="bi bi-building" />Theo dự án
          </button>
          <button
            type="button"
            class="gt-profile-tab"
            :class="{ active: activeView === 'factory' }"
            @click="activeView = 'factory'"
          >
            <i class="bi bi-buildings" />Theo nhà máy
          </button>
        </div>
        <span class="small text-muted">
          Tổng <strong>{{ num(summary.total) }}</strong> hồ sơ
        </span>
      </div>

      <!-- Table 1: Performance by Owner (HR) -->
      <section v-if="activeView === 'hr'" class="gt-card overflow-hidden">
        <div class="p-3 border-bottom d-flex flex-wrap align-items-center justify-content-between gap-2">
          <div class="gt-report-subtitle">
            <i class="bi bi-person-workspace" />
            <span>Hiệu suất theo Người phụ trách (HR)</span>
          </div>
          <span class="small text-muted">{{ ownerRows.length }} người phụ trách</span>
        </div>

        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0 gt-table">
            <thead>
              <tr>
                <th>Người phụ trách</th>
                <th class="text-end">Ứng viên</th>
                <th class="text-end">Công nhân</th>
                <th class="text-end">Tổng hồ sơ</th>
                <th class="text-end">Đang làm việc</th>
                <th class="text-end">Sẵn sàng</th>
                <th class="text-end">PV trượt</th>
                <th style="min-width: 150px">Tỷ lệ đang làm</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="r in ownerRows"
                :key="r.id"
                class="gt-clickable-row"
                title="Bấm để xem danh sách lao động của người phụ trách này"
                @click="openOwnerDetail(r)"
              >
                <td class="fw-semibold">
                  <div class="d-flex align-items-center gap-2">
                    <span>{{ r.name }}</span>
                    <i class="bi bi-chevron-right small text-muted gt-row-arrow" />
                  </div>
                </td>
                <td class="text-end">{{ num(r.candidate) }}</td>
                <td class="text-end">{{ num(r.worker) }}</td>
                <td class="text-end fw-bold">{{ num(r.total) }}</td>
                <td class="text-end text-success fw-semibold">{{ num(r.working) }}</td>
                <td class="text-end text-primary">{{ num(r.ready) }}</td>
                <td class="text-end text-danger">{{ num(r.failed) }}</td>
                <td>
                  <div class="d-flex align-items-center gap-2">
                    <div class="gt-funnel-track flex-grow-1" style="height: 7px">
                      <div class="gt-funnel-fill bar-green" :style="{ width: `${pctNum(r.working, r.total)}%` }" />
                    </div>
                    <span class="small fw-semibold text-nowrap" style="min-width: 42px; text-align: right">
                      {{ pctStr(r.working, r.total) }}
                    </span>
                  </div>
                </td>
              </tr>
              <tr v-if="!ownerRows.length">
                <td colspan="8" class="text-center text-muted py-4">Chưa có dữ liệu trong khoảng thời gian đã chọn.</td>
              </tr>
            </tbody>
            <tfoot v-if="ownerRows.length">
              <tr class="gt-total-row">
                <td>Tổng cộng</td>
                <td class="text-end">{{ num(ownerTotal.candidate) }}</td>
                <td class="text-end">{{ num(ownerTotal.worker) }}</td>
                <td class="text-end">{{ num(ownerTotal.total) }}</td>
                <td class="text-end text-success">{{ num(ownerTotal.working) }}</td>
                <td class="text-end text-primary">{{ num(ownerTotal.ready) }}</td>
                <td class="text-end text-danger">{{ num(ownerTotal.failed) }}</td>
                <td class="text-end">{{ pctStr(ownerTotal.working, ownerTotal.total) }}</td>
              </tr>
            </tfoot>
          </table>
        </div>
      </section>

      <!-- Table 2: Statistics by Project -->
      <section v-if="activeView === 'project'" class="gt-card overflow-hidden">
        <div class="p-3 border-bottom d-flex flex-wrap align-items-center justify-content-between gap-2">
          <div class="gt-report-subtitle">
            <i class="bi bi-building" />
            <span>Thống kê theo Dự án</span>
          </div>
          <ul class="nav nav-pills gt-subtabs">
            <li class="nav-item">
              <button type="button" class="nav-link" :class="{ active: projectTab === 'all' }" @click="projectTab = 'all'">
                Tất cả
              </button>
            </li>
            <li class="nav-item">
              <button type="button" class="nav-link" :class="{ active: projectTab === 'candidate' }" @click="projectTab = 'candidate'">
                Dự án Ứng viên
              </button>
            </li>
            <li class="nav-item">
              <button type="button" class="nav-link" :class="{ active: projectTab === 'worker' }" @click="projectTab = 'worker'">
                Dự án Công nhân
              </button>
            </li>
          </ul>
        </div>

        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0 gt-table">
            <thead>
              <tr>
                <th>Tên dự án</th>
                <th>Loại</th>
                <th class="text-end">Tổng hồ sơ</th>
                <th class="text-end">Đang làm việc</th>
                <th class="text-end">Sẵn sàng</th>
                <th class="text-end">Tạm nghỉ</th>
                <th class="text-end">PV trượt</th>
                <th class="text-end">Đã nghỉ việc</th>
                <th class="text-end">Tỷ lệ đang làm</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="r in projectRows"
                :key="r.id"
                class="gt-clickable-row"
                title="Bấm để xem danh sách lao động của dự án này"
                @click="openProjectDetail(r)"
              >
                <td>
                  <div class="d-flex align-items-center gap-2">
                    <span class="fw-semibold">{{ r.name }}</span>
                    <i class="bi bi-chevron-right small text-muted gt-row-arrow" />
                  </div>
                  <div v-if="r.factoryName" class="small text-muted">
                    <i class="bi bi-buildings me-1 text-success" />{{ r.factoryName }}
                  </div>
                </td>
                <td>
                  <span class="badge" :class="r.type === 'candidate' ? 'text-bg-primary' : 'text-bg-success'">
                    {{ r.typeLabel }}
                  </span>
                </td>
                <td class="text-end fw-bold">{{ num(r.total) }}</td>
                <td class="text-end text-success fw-semibold">{{ num(r.working) }}</td>
                <td class="text-end text-primary">{{ num(r.ready) }}</td>
                <td class="text-end text-warning">{{ num(r.paused) }}</td>
                <td class="text-end text-danger">{{ num(r.failed) }}</td>
                <td class="text-end text-secondary">{{ num(r.resigned) }}</td>
                <td class="text-end fw-semibold">{{ pctStr(r.working, r.total) }}</td>
              </tr>
              <tr v-if="!projectRows.length">
                <td colspan="9" class="text-center text-muted py-4">Chưa có dữ liệu dự án trong khoảng thời gian đã chọn.</td>
              </tr>
            </tbody>
            <tfoot v-if="projectRows.length">
              <tr class="gt-total-row">
                <td colspan="2">Tổng cộng</td>
                <td class="text-end">{{ num(projectTotal.total) }}</td>
                <td class="text-end text-success">{{ num(projectTotal.working) }}</td>
                <td class="text-end text-primary">{{ num(projectTotal.ready) }}</td>
                <td class="text-end text-warning">{{ num(projectTotal.paused) }}</td>
                <td class="text-end text-danger">{{ num(projectTotal.failed) }}</td>
                <td class="text-end text-secondary">{{ num(projectTotal.resigned) }}</td>
                <td class="text-end">{{ pctStr(projectTotal.working, projectTotal.total) }}</td>
              </tr>
            </tfoot>
          </table>
        </div>
      </section>

      <!-- Table 3: Statistics by Factory -->
      <section v-if="activeView === 'factory'" class="gt-card overflow-hidden">
        <div class="p-3 border-bottom d-flex flex-wrap align-items-center justify-content-between gap-2">
          <div class="gt-report-subtitle">
            <i class="bi bi-buildings" />
            <span>Thống kê theo Nhà máy</span>
          </div>
          <span class="small text-muted">{{ factoryRows.length }} nhà máy</span>
        </div>

        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0 gt-table">
            <thead>
              <tr>
                <th>Nhà máy</th>
                <th class="text-end">Ứng viên</th>
                <th class="text-end">Công nhân</th>
                <th class="text-end">Tổng hồ sơ</th>
                <th class="text-end">Đang làm việc</th>
                <th class="text-end">Sẵn sàng</th>
                <th class="text-end">Tạm nghỉ</th>
                <th class="text-end">PV trượt</th>
                <th class="text-end">Đã nghỉ việc</th>
                <th class="text-end">Tỷ lệ đang làm</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="r in factoryRows"
                :key="r.id"
                class="gt-clickable-row"
                title="Bấm để xem danh sách lao động của nhà máy này"
                @click="openFactoryDetail(r)"
              >
                <td class="fw-semibold">
                  <div class="d-flex align-items-center gap-2">
                    <span>{{ r.name }}</span>
                    <i class="bi bi-chevron-right small text-muted gt-row-arrow" />
                  </div>
                </td>
                <td class="text-end">{{ num(r.candidate) }}</td>
                <td class="text-end">{{ num(r.worker) }}</td>
                <td class="text-end fw-bold">{{ num(r.total) }}</td>
                <td class="text-end text-success fw-semibold">{{ num(r.working) }}</td>
                <td class="text-end text-primary">{{ num(r.ready) }}</td>
                <td class="text-end text-warning">{{ num(r.paused) }}</td>
                <td class="text-end text-danger">{{ num(r.failed) }}</td>
                <td class="text-end text-secondary">{{ num(r.resigned) }}</td>
                <td class="text-end fw-semibold">{{ pctStr(r.working, r.total) }}</td>
              </tr>
              <tr v-if="!factoryRows.length">
                <td colspan="10" class="text-center text-muted py-4">Chưa có dữ liệu nhà máy trong khoảng thời gian đã chọn.</td>
              </tr>
            </tbody>
            <tfoot v-if="factoryRows.length">
              <tr class="gt-total-row">
                <td>Tổng cộng</td>
                <td class="text-end">{{ num(factoryTotal.candidate) }}</td>
                <td class="text-end">{{ num(factoryTotal.worker) }}</td>
                <td class="text-end">{{ num(factoryTotal.total) }}</td>
                <td class="text-end text-success">{{ num(factoryTotal.working) }}</td>
                <td class="text-end text-primary">{{ num(factoryTotal.ready) }}</td>
                <td class="text-end text-warning">{{ num(factoryTotal.paused) }}</td>
                <td class="text-end text-danger">{{ num(factoryTotal.failed) }}</td>
                <td class="text-end text-secondary">{{ num(factoryTotal.resigned) }}</td>
                <td class="text-end">{{ pctStr(factoryTotal.working, factoryTotal.total) }}</td>
              </tr>
            </tfoot>
          </table>
        </div>
      </section>
    </template>

    <!-- Modal: Chi tiết lao động theo HR / Dự án & mốc thời gian đã chọn -->
    <div
      v-if="detailTarget"
      class="modal fade show d-block gt-hr-modal-backdrop"
      tabindex="-1"
      role="dialog"
      aria-modal="true"
      @click.self="closeDetailModal"
    >
      <div class="modal-dialog modal-xl modal-dialog-scrollable gt-hr-modal-dialog">
        <div class="modal-content border-0 shadow-lg">
          <div class="modal-header border-bottom">
            <div>
              <h5 class="modal-title fw-bold d-flex align-items-center gap-2">
                <i
                  class="bi text-success"
                  :class="detailTarget.mode === 'factory' ? 'bi-buildings' : detailTarget.mode === 'project' ? 'bi-building' : 'bi-person-badge'"
                />
                <span>Danh sách lao động — {{ detailTarget.name }}</span>
              </h5>
              <div class="small text-muted mt-1 d-flex flex-wrap align-items-center gap-2">
                <span v-if="detailTarget.mode === 'project' && detailTarget.factoryName">
                  <i class="bi bi-buildings me-1 text-success" />{{ detailTarget.factoryName }}
                </span>
                <span v-if="detailTarget.mode === 'project' && detailTarget.factoryName">·</span>
                <span>
                  <i class="bi bi-calendar3 me-1" />Mốc thời gian:
                  <strong class="text-dark">{{ selectedTimeRangeLabel }}</strong>
                </span>
                <span>·</span>
                <span>
                  Tổng <strong class="text-dark">{{ num(detailSummary.total) }}</strong> hồ sơ
                  <template v-if="detailTarget.mode === 'owner' || detailTarget.mode === 'factory'">
                    ({{ num(detailSummary.candidate) }} Ứng viên · {{ num(detailSummary.worker) }} Công nhân)
                  </template>
                  <template v-else-if="detailTarget.typeLabel">
                    ({{ detailTarget.typeLabel }})
                  </template>
                </span>
              </div>
            </div>
            <button type="button" class="btn-close" aria-label="Đóng" @click="closeDetailModal" />
          </div>

          <div class="modal-body p-3">
            <!-- Toolbar lọc nhanh trong modal -->
            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
              <ul v-if="detailTarget.mode === 'owner' || detailTarget.mode === 'factory'" class="nav nav-pills gt-subtabs">
                <li class="nav-item">
                  <button
                    type="button"
                    class="nav-link"
                    :class="{ active: detailType === 'all' }"
                    @click="detailType = 'all'"
                  >
                    Tất cả ({{ num(detailSummary.total) }})
                  </button>
                </li>
                <li class="nav-item">
                  <button
                    type="button"
                    class="nav-link"
                    :class="{ active: detailType === 'candidate' }"
                    @click="detailType = 'candidate'"
                  >
                    Ứng viên ({{ num(detailSummary.candidate) }})
                  </button>
                </li>
                <li class="nav-item">
                  <button
                    type="button"
                    class="nav-link"
                    :class="{ active: detailType === 'worker' }"
                    @click="detailType = 'worker'"
                  >
                    Công nhân ({{ num(detailSummary.worker) }})
                  </button>
                </li>
              </ul>
              <div v-else class="small text-muted">
                Danh sách hồ sơ thuộc dự án trong khoảng thời gian đã chọn
              </div>

              <div class="input-group input-group-sm" style="max-width: 280px">
                <span class="input-group-text bg-white"><i class="bi bi-search text-muted" /></span>
                <input
                  v-model="detailSearch"
                  type="text"
                  class="form-control"
                  placeholder="Tìm tên, mã hồ sơ, SĐT, CCCD..."
                />
              </div>
            </div>

            <div class="table-responsive">
              <table class="table table-hover align-middle mb-0 gt-table gt-hr-detail-table">
                <thead>
                  <tr>
                    <th class="text-center">#</th>
                    <th>Mã hồ sơ</th>
                    <th>Phân loại</th>
                    <th>Họ và tên</th>
                    <th>Giới tính</th>
                    <th>Ngày sinh</th>
                    <th>Số CCCD</th>
                    <th>Số điện thoại</th>
                    <th>Học vấn</th>
                    <th>Địa chỉ CCCD</th>
                    <th class="text-center">KTX</th>
                    <th>{{ detailTarget.mode === 'project' ? 'Người phụ trách' : 'Dự án' }}</th>
                    <th>Thông tin thêm</th>
                    <th>Trạng thái</th>
                    <th>Ngày tạo</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="(rec, idx) in detailRecords" :key="`${rec.type}-${rec.raw.maHoSo || idx}`">
                    <td class="text-center text-muted small">{{ idx + 1 }}</td>
                    <td class="fw-semibold text-nowrap">{{ rec.raw.maHoSo || '—' }}</td>
                    <td class="text-nowrap">
                      <span class="badge" :class="rec.type === 'candidate' ? 'text-bg-primary' : 'text-bg-success'">
                        {{ rec.type === 'candidate' ? 'Ứng viên' : 'Công nhân' }}
                      </span>
                    </td>
                    <td class="fw-semibold text-nowrap">{{ rec.raw.hoTen || '—' }}</td>
                    <td class="text-nowrap">{{ formatGender(rec.raw.gioiTinh) }}</td>
                    <td class="text-nowrap">{{ formatDateVN(rec.raw.ngaySinh) }}</td>
                    <td class="text-nowrap">{{ rec.raw.soCccd || '—' }}</td>
                    <td class="text-nowrap">{{ rec.raw.soDienThoai || '—' }}</td>
                    <td class="text-nowrap">{{ rec.raw.hocVan || '—' }}</td>
                    <td style="min-width: 180px">{{ rec.raw.diaChiCccd || '—' }}</td>
                    <td class="text-center text-nowrap">
                      <span v-if="rec.raw.ktx === true" class="badge text-bg-light border text-success">Có</span>
                      <span v-else-if="rec.raw.ktx === false" class="badge text-bg-light border text-muted">Không</span>
                      <span v-else>—</span>
                    </td>
                    <td style="min-width: 150px">
                      <template v-if="detailTarget.mode === 'project'">
                        {{ rec.ownerName }}
                      </template>
                      <template v-else>
                        {{ rec.raw.tenDuAn || rec.raw.maDuAn || 'Chưa gắn dự án' }}
                      </template>
                    </td>
                    <td class="small" style="min-width: 170px">
                      <template v-if="rec.type === 'candidate'">
                        <div v-if="rec.raw.ngoaiNguTrinhDo">
                          <span class="text-muted">Ngoại ngữ:</span> {{ rec.raw.ngoaiNguTrinhDo }}
                        </div>
                        <div v-if="rec.raw.chungChiChuyenMon">
                          <span class="text-muted">Chứng chỉ:</span> {{ rec.raw.chungChiChuyenMon }}
                        </div>
                        <div v-if="rec.raw.mucLuongMongMuon">
                          <span class="text-muted">Lương:</span> {{ formatCurrency(rec.raw.mucLuongMongMuon) }}
                        </div>
                        <span
                          v-if="!rec.raw.ngoaiNguTrinhDo && !rec.raw.chungChiChuyenMon && !rec.raw.mucLuongMongMuon"
                          class="text-muted"
                        >—</span>
                      </template>
                      <span v-else class="text-muted">—</span>
                    </td>
                    <td class="text-nowrap">
                      <span class="badge" :class="statusBadgeClass(rec.statusBucket)">
                        {{ rec.raw.trangThai || '—' }}
                      </span>
                    </td>
                    <td class="text-nowrap">{{ formatDateVN(rec.raw.ngayTao) }}</td>
                  </tr>
                  <tr v-if="!detailRecords.length">
                    <td colspan="15" class="text-center text-muted py-4">
                      Không có hồ sơ lao động nào phù hợp.
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <div class="modal-footer border-top py-2">
            <span class="small text-muted me-auto">
              Hiển thị <strong>{{ num(detailRecords.length) }}</strong> / {{ num(detailAllRecords.length) }} hồ sơ
            </span>
            <button type="button" class="btn btn-secondary btn-sm" @click="closeDetailModal">Đóng</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
