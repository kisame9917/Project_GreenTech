<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { PERSON_STATUS } from '../people/constants.js'
import { authUser, clearAuthUser } from '../../utils/auth.js'
import './dashboard.css'

defineProps({
  title: { type: String, default: 'Dashboard' },
})

const router = useRouter()

const candidates = ref([])
const workers = ref([])
const candidateProjects = ref([])
const workerProjects = ref([])
const factories = ref([])
const loading = ref(false)
const fetchError = ref('')

const displayName = computed(
  () => authUser.value?.hoTen || authUser.value?.tenDangNhap || 'GreenTech',
)

const num = (v) => Number(v || 0).toLocaleString('vi-VN')
const pctStr = (part, total) => (total ? `${((part / total) * 100).toFixed(1)}%` : '0%')
const fmtDate = (iso) => (iso ? String(iso).slice(0, 10).split('-').reverse().join('/') : '—')

function toDateStr(d) {
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}

async function safeFetchJson(url) {
  const res = await fetch(url, { credentials: 'include' })
  if (res.status === 401) {
    const err = new Error('UNAUTHORIZED')
    err.code = 401
    throw err
  }
  if (!res.ok) return []
  const data = await res.json().catch(() => [])
  return Array.isArray(data) ? data : []
}

async function loadDashboard() {
  loading.value = true
  fetchError.value = ''
  try {
    const [cand, work, candProj, workProj, facs] = await Promise.all([
      safeFetchJson('/api/ung-vien'),
      safeFetchJson('/api/cong-nhan'),
      safeFetchJson('/api/du-an-ung-vien'),
      safeFetchJson('/api/du-an-cong-nhan'),
      safeFetchJson('/api/nha-may'),
    ])
    candidates.value = cand
    workers.value = work
    candidateProjects.value = candProj
    workerProjects.value = workProj
    factories.value = facs
  } catch (err) {
    if (err.code === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    fetchError.value = err.message || 'Không thể tải dữ liệu Dashboard.'
  } finally {
    loading.value = false
  }
}

onMounted(loadDashboard)

function classifyStatus(rawStatus) {
  const s = String(rawStatus || '').trim().toLowerCase()
  if (s === 'đang làm việc') return 'working'
  if (s === 'sẵn sàng nhận việc' || s === 'sẵn sàng đi làm') return 'ready'
  if (s === 'tạm nghỉ') return 'paused'
  if (s === 'pv trượt') return 'failed'
  if (s === 'đã nghỉ việc') return 'resigned'
  return 'ready'
}

const allPeople = computed(() => [
  ...candidates.value.map((c) => ({
    id: `uv-${c.maHoSo}`,
    code: c.maHoSo,
    fullName: c.hoTen || '—',
    type: 'candidate',
    typeLabel: 'Ứng viên',
    projectId: c.maDuAn || '',
    projectName: c.tenDuAn || c.maDuAn || 'Chưa gắn dự án',
    ownerKey: c.maNhanVien || c.tenNhanVien || 'Chưa phân công',
    ownerName: c.tenNhanVien || c.maNhanVien || 'Chưa phân công',
    status: c.trangThai || 'Sẵn sàng nhận việc',
    statusBucket: classifyStatus(c.trangThai),
    createdDate: c.ngayTao ? String(c.ngayTao).slice(0, 10) : '',
    createdAt: c.ngayTao || '',
  })),
  ...workers.value.map((w) => ({
    id: `cn-${w.maHoSo}`,
    code: w.maHoSo,
    fullName: w.hoTen || '—',
    type: 'worker',
    typeLabel: 'Công nhân',
    projectId: w.maDuAn || '',
    projectName: w.tenDuAn || w.maDuAn || 'Chưa gắn dự án',
    ownerKey: w.maNhanVien || w.tenNhanVien || 'Chưa phân công',
    ownerName: w.tenNhanVien || w.maNhanVien || 'Chưa phân công',
    status: w.trangThai || 'Sẵn sàng đi làm',
    statusBucket: classifyStatus(w.trangThai),
    createdDate: w.ngayTao ? String(w.ngayTao).slice(0, 10) : '',
    createdAt: w.ngayTao || '',
  })),
])

const currentMonthPrefix = toDateStr(new Date()).slice(0, 7)

const kpiCards = computed(() => {
  const total = allPeople.value.length
  const candNewMonth = candidates.value.filter((c) => String(c.ngayTao || '').startsWith(currentMonthPrefix)).length
  const workNewMonth = workers.value.filter((w) => String(w.ngayTao || '').startsWith(currentMonthPrefix)).length
  const workingCount = allPeople.value.filter((p) => p.statusBucket === 'working').length
  const readyCount = allPeople.value.filter((p) => p.statusBucket === 'ready').length
  const totalProjects = candidateProjects.value.length + workerProjects.value.length

  return [
    {
      label: 'Tổng Ứng viên',
      value: num(candidates.value.length),
      sub: `+${num(candNewMonth)} trong tháng này`,
      icon: 'bi-person-badge',
      tone: 'brand',
    },
    {
      label: 'Tổng Công nhân',
      value: num(workers.value.length),
      sub: `+${num(workNewMonth)} trong tháng này`,
      icon: 'bi-people-fill',
      tone: 'blue',
    },
    {
      label: 'Đang làm việc',
      value: num(workingCount),
      sub: `${pctStr(workingCount, total)} tổng hồ sơ`,
      icon: 'bi-person-check-fill',
      tone: 'green',
    },
    {
      label: 'Sẵn sàng',
      value: num(readyCount),
      sub: `${pctStr(readyCount, total)} tổng hồ sơ`,
      icon: 'bi-clock-history',
      tone: 'amber',
    },
    {
      label: 'Tổng Dự án',
      value: num(totalProjects),
      sub: `${num(candidateProjects.value.length)} UV · ${num(workerProjects.value.length)} CN`,
      icon: 'bi-kanban',
      tone: 'indigo',
    },
    {
      label: 'Tổng Nhà máy',
      value: num(factories.value.length),
      sub: 'Đối tác đang hoạt động',
      icon: 'bi-buildings',
      tone: 'green',
    },
  ]
})

// Biểu đồ cột 14 ngày gần nhất
const trend = computed(() => {
  const counts = new Map()
  for (const p of allPeople.value) {
    if (p.createdDate) {
      counts.set(p.createdDate, (counts.get(p.createdDate) || 0) + 1)
    }
  }
  const days = []
  const today = new Date()
  for (let i = 13; i >= 0; i--) {
    const d = new Date(today)
    d.setDate(today.getDate() - i)
    const key = toDateStr(d)
    days.push({ date: key, label: `${key.slice(8)}/${key.slice(5, 7)}`, count: counts.get(key) || 0 })
  }
  return days
})

const trendMax = computed(() => Math.max(1, ...trend.value.map((t) => t.count)))
const barHeight = (count) => (count ? `${Math.max((count / trendMax.value) * 100, 8)}%` : '0%')

// 5 hồ sơ mới nhất
const recentPeople = computed(() =>
  [...allPeople.value]
    .sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt)))
    .slice(0, 5),
)

// Phân bố trạng thái
const statusBars = computed(() => {
  const total = allPeople.value.length
  const counts = { working: 0, ready: 0, paused: 0, failed: 0, resigned: 0 }
  for (const p of allPeople.value) counts[p.statusBucket]++
  return [
    { label: 'Đang làm việc', value: counts.working, cls: 'bg-success' },
    { label: 'Sẵn sàng', value: counts.ready, cls: 'bg-primary' },
    { label: 'Tạm nghỉ', value: counts.paused, cls: 'bg-warning' },
    { label: 'PV trượt', value: counts.failed, cls: 'bg-danger' },
    { label: 'Đã nghỉ việc', value: counts.resigned, cls: 'bg-secondary' },
  ].map((s) => ({
    ...s,
    pct: total ? Math.round((s.value / total) * 100) : 0,
    pctLabel: pctStr(s.value, total),
  }))
})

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

// Top 5 Dự án nhiều hồ sơ nhất
const topProjects = computed(() => {
  const map = new Map()
  for (const p of allPeople.value) {
    const key = `${p.type}:${p.projectId || p.projectName}`
    if (!map.has(key)) {
      const factoryName = projectFactoryMap.value.get(p.projectId) || projectFactoryMap.value.get(p.projectName) || ''
      map.set(key, {
        id: key,
        name: p.projectName,
        factoryName,
        typeLabel: p.typeLabel,
        total: 0,
        working: 0,
      })
    }
    const item = map.get(key)
    item.total++
    if (p.statusBucket === 'working') item.working++
  }
  return Array.from(map.values())
    .sort((a, b) => b.total - a.total)
    .slice(0, 5)
})

// Top 5 HR tuyển dụng nổi bật
const topStaff = computed(() => {
  const map = new Map()
  for (const p of allPeople.value) {
    if (!map.has(p.ownerKey)) {
      map.set(p.ownerKey, { id: p.ownerKey, name: p.ownerName, total: 0, working: 0 })
    }
    const item = map.get(p.ownerKey)
    item.total++
    if (p.statusBucket === 'working') item.working++
  }
  return Array.from(map.values())
    .sort((a, b) => b.total - a.total || b.working - a.working)
    .slice(0, 5)
})

const getStatusInfo = (status) => PERSON_STATUS[status] || { label: status || '—', tone: 'secondary' }
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Xin chào, {{ displayName }}</h1>
        <p class="gt-page-sub">Tổng quan tình hình tuyển dụng và nhân sự toàn hệ thống</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="loading" @click="loadDashboard">
          <i class="bi bi-arrow-clockwise me-1" />Làm mới
        </button>
        <button type="button" class="btn btn-success btn-sm" @click="router.push('/reports')">
          <i class="bi bi-bar-chart-line me-1" />Xem thống kê
        </button>
      </div>
    </div>

    <div v-if="fetchError" class="alert alert-danger py-2 px-3 small">
      <i class="bi bi-exclamation-triangle me-1" />{{ fetchError }}
    </div>

    <div v-if="loading" class="gt-card p-5 text-center text-muted">
      <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu dashboard...
    </div>

    <template v-else>
      <!-- 6 KPI cards -->
      <div class="row g-3">
        <div v-for="card in kpiCards" :key="card.label" class="col-6 col-md-4 col-xl-2">
          <div class="gt-card p-3 h-100 d-flex flex-column justify-content-between">
            <div class="d-flex align-items-center justify-content-between mb-2">
              <span class="small text-muted fw-semibold text-truncate">{{ card.label }}</span>
              <span class="gt-stat-icon" :class="`tone-${card.tone}`">
                <i class="bi" :class="card.icon" />
              </span>
            </div>
            <div class="fs-4 fw-bold text-dark lh-sm">{{ card.value }}</div>
            <div class="small text-muted mt-1 text-truncate">{{ card.sub }}</div>
          </div>
        </div>
      </div>

      <!-- Trend 14 days + Recent profiles -->
      <div class="row g-3">
        <div class="col-12 col-lg-8">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-bar-chart-fill" /> Hồ sơ mới (14 ngày gần nhất)
            </h2>
            <div class="gt-trend">
              <div v-for="t in trend" :key="t.date" class="gt-trend-col">
                <div class="gt-trend-bar-wrap">
                  <span v-if="t.count > 0" class="gt-trend-val">{{ t.count }}</span>
                  <div
                    class="gt-trend-bar"
                    :style="{ height: barHeight(t.count) }"
                    :title="`${t.label}: ${t.count} hồ sơ`"
                  />
                </div>
                <span class="gt-trend-day">{{ t.date.slice(8) }}</span>
              </div>
            </div>
          </section>
        </div>

        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-clock-history" /> Hồ sơ mới nhất
            </h2>
            <div v-if="!recentPeople.length" class="gt-dash-empty">
              <i class="bi bi-inbox" />
              <span>Chưa có hồ sơ nào.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="p in recentPeople" :key="p.id" class="gt-dash-item">
                <div class="min-w-0">
                  <div class="fw-semibold text-truncate">{{ p.fullName }}</div>
                  <div class="small text-muted text-truncate">
                    {{ p.typeLabel }} · {{ fmtDate(p.createdDate) }}
                  </div>
                </div>
                <span class="badge gt-status" :class="`gt-status-${getStatusInfo(p.status).tone}`">
                  {{ getStatusInfo(p.status).label }}
                </span>
              </li>
            </ul>
          </section>
        </div>
      </div>

      <!-- Bottom 3 summary cards -->
      <div class="row g-3">
        <!-- Status breakdown -->
        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-pie-chart-fill" /> Phân bố trạng thái
            </h2>
            <div class="d-flex flex-column gap-2 mt-1">
              <div v-for="s in statusBars" :key="s.label">
                <div class="d-flex justify-content-between small mb-1">
                  <span class="fw-medium">{{ s.label }}</span>
                  <span class="text-muted"><strong>{{ num(s.value) }}</strong> ({{ s.pctLabel }})</span>
                </div>
                <div class="progress" style="height: 7px">
                  <div class="progress-bar" :class="s.cls" :style="{ width: `${s.pct}%` }" />
                </div>
              </div>
            </div>
          </section>
        </div>

        <!-- Top 5 Projects -->
        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-building" /> Top dự án nhiều hồ sơ
            </h2>
            <div v-if="!topProjects.length" class="gt-dash-empty py-3">
              <span>Chưa có dữ liệu dự án.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="proj in topProjects" :key="proj.id" class="gt-dash-item">
                <div class="min-w-0">
                  <div class="fw-semibold text-truncate">{{ proj.name }}</div>
                  <div v-if="proj.factoryName" class="small text-success text-truncate">
                    <i class="bi bi-buildings me-1" />{{ proj.factoryName }}
                  </div>
                  <div class="small text-muted">{{ proj.typeLabel }} · {{ num(proj.working) }} đang làm</div>
                </div>
                <span class="badge rounded-pill text-bg-success">{{ num(proj.total) }}</span>
              </li>
            </ul>
          </section>
        </div>

        <!-- Top 5 HR -->
        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-trophy-fill" /> Top HR nổi bật
            </h2>
            <div v-if="!topStaff.length" class="gt-dash-empty py-3">
              <span>Chưa có dữ liệu HR.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="st in topStaff" :key="st.id" class="gt-dash-item">
                <div class="min-w-0">
                  <div class="fw-semibold text-truncate">{{ st.name }}</div>
                  <div class="small text-muted">{{ num(st.working) }} đang làm việc</div>
                </div>
                <span class="badge rounded-pill text-bg-primary">{{ num(st.total) }} hồ sơ</span>
              </li>
            </ul>
          </section>
        </div>
      </div>
    </template>
  </div>
</template>
