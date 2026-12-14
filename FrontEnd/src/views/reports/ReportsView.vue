<script setup>
import { computed, reactive, ref } from 'vue'
import './reports.css'

const props = defineProps({
  title: { type: String, default: 'Thống kê' },
  // Dữ liệu từ API (nối database sau):
  // owners: [{ id, name }]
  // combinedByOwner: [{ id, name, candidateOb, workerOb }]
  // candidate: { summary: { cv, rp, pv, waitOb, ob }, byOwner: [...], byProject: [...] }
  // worker:    { summary: { cv, rp, pv, waitOb, ob }, byOwner: [...], byProject: [...] }
  // Mỗi dòng byOwner:   { id, name, cv, rp, pv, waitOb, ob }
  // Mỗi dòng byProject: { id, name, factoryName, cv, rp, pv, waitOb, ob }
  owners: { type: Array, default: () => [] },
  data: { type: Object, default: () => ({}) },
  loading: { type: Boolean, default: false },
})

const emit = defineEmits(['filter-change'])

function toDateStr(d) {
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}

function getPresetRange(preset) {
  const now = new Date()
  if (preset === 'day') return { fromDate: toDateStr(now), toDate: toDateStr(now) }
  if (preset === 'month') {
    const first = new Date(now.getFullYear(), now.getMonth(), 1)
    return { fromDate: toDateStr(first), toDate: toDateStr(now) }
  }
  // 'week': Thứ 2 đầu tuần -> hôm nay
  const diff = (now.getDay() + 6) % 7
  const mon = new Date(now)
  mon.setDate(now.getDate() - diff)
  return { fromDate: toDateStr(mon), toDate: toDateStr(now) }
}

const initRange = getPresetRange('week')
const preset = ref('week')
const draft = reactive({ fromDate: initRange.fromDate, toDate: initRange.toDate, owner: '' })
const showFilters = ref(true)

const activeProfile = ref('candidate') // 'candidate' | 'worker'
const activeBreakdown = ref('owner') // 'owner' | 'project'

function selectPreset(key) {
  preset.value = key
  const r = getPresetRange(key)
  draft.fromDate = r.fromDate
  draft.toDate = r.toDate
  applyFilter()
}

function onManualDate() {
  preset.value = ''
}

function applyFilter() {
  emit('filter-change', { ...draft, preset: preset.value })
}

function resetFilter() {
  const r = getPresetRange('week')
  preset.value = 'week'
  draft.fromDate = r.fromDate
  draft.toDate = r.toDate
  draft.owner = ''
  applyFilter()
}

const num = (v) => Number(v || 0).toLocaleString('vi-VN')
const rate = (ob, cv) => (cv ? `${((Number(ob || 0) / Number(cv)) * 100).toFixed(1)}%` : '0%')

// 1. Bảng gộp theo người tuyển (tiêu chí: số đã OB)
const combinedRows = computed(() =>
  (props.data?.combinedByOwner || []).map((r) => ({
    ...r,
    candidateOb: Number(r.candidateOb || 0),
    workerOb: Number(r.workerOb || 0),
    totalOb: Number(r.candidateOb || 0) + Number(r.workerOb || 0),
  })),
)
const combinedTotal = computed(() =>
  combinedRows.value.reduce(
    (acc, r) => ({
      candidateOb: acc.candidateOb + r.candidateOb,
      workerOb: acc.workerOb + r.workerOb,
      totalOb: acc.totalOb + r.totalOb,
    }),
    { candidateOb: 0, workerOb: 0, totalOb: 0 },
  ),
)

// 2. Dữ liệu theo tab Ứng viên / Công nhân
const profileData = computed(() => props.data?.[activeProfile.value] || {})
const profileLabel = computed(() => (activeProfile.value === 'candidate' ? 'ứng viên' : 'công nhân'))

const summary = computed(() => {
  const s = profileData.value.summary || {}
  return {
    cv: Number(s.cv || 0),
    rp: Number(s.rp || 0),
    pv: Number(s.pv || 0),
    waitOb: Number(s.waitOb || 0),
    ob: Number(s.ob || 0),
  }
})

const kpiCards = computed(() => [
  { label: 'Tổng CV', value: num(summary.value.cv), icon: 'bi-file-earmark-person', tone: 'brand' },
  { label: 'Báo cáo (RP)', value: num(summary.value.rp), icon: 'bi-file-earmark-text', tone: 'blue' },
  { label: 'Phỏng vấn (PV)', value: num(summary.value.pv), icon: 'bi-calendar-event', tone: 'indigo' },
  { label: 'Đợi OB', value: num(summary.value.waitOb), icon: 'bi-hourglass-split', tone: 'amber' },
  { label: 'Đã OB', value: num(summary.value.ob), icon: 'bi-person-check', tone: 'green' },
  { label: 'Tỷ lệ CV → OB', value: rate(summary.value.ob, summary.value.cv), icon: 'bi-graph-up-arrow', tone: 'green' },
])

const funnelSteps = computed(() => {
  const max = Math.max(summary.value.cv, 1)
  return [
    { label: 'CV', value: summary.value.cv, cls: 'bar-slate' },
    { label: 'RP', value: summary.value.rp, cls: 'bar-blue' },
    { label: 'PV', value: summary.value.pv, cls: 'bar-indigo' },
    { label: 'Đợi OB', value: summary.value.waitOb, cls: 'bar-amber' },
    { label: 'Đã OB', value: summary.value.ob, cls: 'bar-green' },
  ].map((s) => ({ ...s, pct: s.value ? Math.max((s.value / max) * 100, 6) : 0 }))
})

const detailRows = computed(() =>
  activeBreakdown.value === 'owner'
    ? profileData.value.byOwner || []
    : profileData.value.byProject || [],
)

const detailTotal = computed(() =>
  detailRows.value.reduce(
    (acc, r) => ({
      cv: acc.cv + Number(r.cv || 0),
      rp: acc.rp + Number(r.rp || 0),
      pv: acc.pv + Number(r.pv || 0),
      waitOb: acc.waitOb + Number(r.waitOb || 0),
      ob: acc.ob + Number(r.ob || 0),
    }),
    { cv: 0, rp: 0, pv: 0, waitOb: 0, ob: 0 },
  ),
)
</script>

<template>
  <div class="gt-page">
    <!-- Page header -->
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Thống kê tuyển dụng</h1>
        <p class="gt-page-sub">Báo cáo tổng hợp theo thời gian, người tuyển và dự án</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button type="button" class="btn btn-outline-success btn-sm">
          <i class="bi bi-download me-1" />Xuất dữ liệu
        </button>
      </div>
    </div>

    <!-- Bộ lọc chung (thời gian + người tuyển) -->
    <section class="gt-card gt-filter">
      <button type="button" class="gt-filter-head" :aria-expanded="showFilters" @click="showFilters = !showFilters">
        <span class="d-flex align-items-center gap-2 fw-semibold">
          <i class="bi bi-funnel" /> Bộ lọc thời gian &amp; người tuyển
        </span>
        <i class="bi bi-chevron-down gt-filter-chevron" :class="{ open: showFilters }" />
      </button>

      <form v-show="showFilters" class="gt-filter-body" @submit.prevent="applyFilter">
        <div class="row g-3 align-items-end">
          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Khoảng thời gian nhanh</label>
            <div class="btn-group w-100 gt-preset-group" role="group" aria-label="Chọn nhanh thời gian">
              <button
                type="button"
                class="btn btn-sm"
                :class="preset === 'day' ? 'btn-success' : 'btn-outline-success'"
                @click="selectPreset('day')"
              >
                Ngày
              </button>
              <button
                type="button"
                class="btn btn-sm"
                :class="preset === 'week' ? 'btn-success' : 'btn-outline-success'"
                @click="selectPreset('week')"
              >
                Tuần
              </button>
              <button
                type="button"
                class="btn btn-sm"
                :class="preset === 'month' ? 'btn-success' : 'btn-outline-success'"
                @click="selectPreset('month')"
              >
                Tháng
              </button>
            </div>
          </div>

          <div class="col-6 col-md-3 col-xl-3">
            <label class="form-label">Từ ngày</label>
            <input
              v-model="draft.fromDate"
              type="date"
              class="form-control"
              :class="{ 'is-empty': !draft.fromDate }"
              @input="onManualDate"
            />
          </div>

          <div class="col-6 col-md-3 col-xl-3">
            <label class="form-label">Đến ngày</label>
            <input
              v-model="draft.toDate"
              type="date"
              class="form-control"
              :class="{ 'is-empty': !draft.toDate }"
              @input="onManualDate"
            />
          </div>

          <div class="col-12 col-md-6 col-xl-3">
            <label class="form-label">Người tuyển</label>
            <select v-model="draft.owner" class="form-select" :class="{ 'is-empty': !draft.owner }">
              <option value="">Tất cả người tuyển</option>
              <option v-for="o in owners" :key="o.id" :value="o.id">{{ o.name }}</option>
            </select>
          </div>
        </div>

        <div class="gt-filter-actions">
          <button type="button" class="btn btn-outline-secondary btn-sm" @click="resetFilter">Xóa lọc</button>
          <button type="submit" class="btn btn-success btn-sm px-3"><i class="bi bi-search me-1" />Lọc</button>
        </div>
      </form>
    </section>

    <!-- 1. Bảng tổng hợp theo người tuyển (tiêu chí: số đã OB) -->
    <section class="gt-card gt-table-card">
      <div class="gt-table-toolbar">
        <div>
          <span class="fw-bold text-dark">Tổng hợp tuyển dụng theo người tuyển</span>
          <span class="badge rounded-pill gt-badge-soft ms-2">Tính theo số đã OB</span>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table gt-table align-middle mb-0">
          <thead>
            <tr>
              <th>Người tuyển</th>
              <th class="text-end">Ứng viên (Đã OB)</th>
              <th class="text-end">Công nhân (Đã OB)</th>
              <th class="text-end">Tổng đã OB</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="r in combinedRows" :key="r.id">
              <td class="fw-semibold">{{ r.name }}</td>
              <td class="text-end">{{ num(r.candidateOb) }}</td>
              <td class="text-end">{{ num(r.workerOb) }}</td>
              <td class="text-end fw-bold text-success">{{ num(r.totalOb) }}</td>
            </tr>
            <tr v-if="!combinedRows.length">
              <td colspan="4" class="text-center text-muted py-4">
                <template v-if="loading">
                  <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu...
                </template>
                <template v-else>
                  <i class="bi bi-inbox fs-4 d-block mb-1" />Chưa có dữ liệu thống kê.
                </template>
              </td>
            </tr>
          </tbody>
          <tfoot>
            <tr class="gt-total-row">
              <td>Tổng cộng</td>
              <td class="text-end">{{ num(combinedTotal.candidateOb) }}</td>
              <td class="text-end">{{ num(combinedTotal.workerOb) }}</td>
              <td class="text-end text-success">{{ num(combinedTotal.totalOb) }}</td>
            </tr>
          </tfoot>
        </table>
      </div>
    </section>

    <!-- 2. Chi tiết tách riêng: Ứng viên | Công nhân -->
    <section class="gt-report-section">
      <div class="gt-profile-tabs" role="tablist" aria-label="Loại thống kê">
        <button
          type="button"
          role="tab"
          class="gt-profile-tab"
          :class="{ active: activeProfile === 'candidate' }"
          :aria-selected="activeProfile === 'candidate'"
          @click="activeProfile = 'candidate'"
        >
          <i class="bi bi-person-badge" /> Thống kê Ứng viên
        </button>
        <button
          type="button"
          role="tab"
          class="gt-profile-tab"
          :class="{ active: activeProfile === 'worker' }"
          :aria-selected="activeProfile === 'worker'"
          @click="activeProfile = 'worker'"
        >
          <i class="bi bi-people" /> Thống kê Công nhân
        </button>
      </div>

      <!-- 6 thẻ KPI -->
      <div class="gt-stats">
        <div v-for="k in kpiCards" :key="k.label" class="gt-stat">
          <span class="gt-stat-icon" :class="`tone-${k.tone}`"><i class="bi" :class="k.icon" /></span>
          <div class="min-w-0">
            <div class="gt-stat-label text-truncate">{{ k.label }}</div>
            <div class="gt-stat-value">{{ k.value }}</div>
          </div>
        </div>
      </div>

      <!-- Phễu tuyển dụng -->
      <div class="gt-card gt-funnel-card">
        <div class="d-flex align-items-center justify-content-between mb-3">
          <div>
            <h2 class="gt-report-subtitle mb-0">
              <i class="bi bi-filter-circle" /> Phễu tuyển dụng {{ profileLabel }}
            </h2>
            <div class="small text-muted">CV → RP → PV → Đợi OB → Đã OB</div>
          </div>
          <span class="badge rounded-pill gt-badge-soft">
            CV → OB: {{ rate(summary.ob, summary.cv) }}
          </span>
        </div>

        <div class="gt-funnel-list">
          <div v-for="s in funnelSteps" :key="s.label" class="gt-funnel-row">
            <div class="d-flex justify-content-between small mb-1">
              <span class="fw-medium text-secondary">{{ s.label }}</span>
              <span class="fw-bold text-dark">{{ num(s.value) }}</span>
            </div>
            <div class="gt-funnel-track">
              <div class="gt-funnel-fill" :class="s.cls" :style="{ width: `${s.pct}%` }" />
            </div>
          </div>
        </div>
      </div>

      <!-- Bảng chi tiết: Theo người tuyển | Theo dự án -->
      <div class="gt-card gt-table-card">
        <div class="gt-table-toolbar flex-wrap">
          <div class="nav nav-pills gt-subtabs" role="tablist">
            <button
              type="button"
              role="tab"
              class="nav-link"
              :class="{ active: activeBreakdown === 'owner' }"
              @click="activeBreakdown = 'owner'"
            >
              <i class="bi bi-person-workspace me-1" />Theo người tuyển
            </button>
            <button
              type="button"
              role="tab"
              class="nav-link"
              :class="{ active: activeBreakdown === 'project' }"
              @click="activeBreakdown = 'project'"
            >
              <i class="bi bi-folder2-open me-1" />Theo dự án {{ profileLabel }}
            </button>
          </div>
        </div>

        <div class="table-responsive">
          <table class="table gt-table align-middle mb-0">
            <thead>
              <tr>
                <th>{{ activeBreakdown === 'owner' ? 'Người tuyển' : `Dự án ${profileLabel}` }}</th>
                <th class="text-end">CV</th>
                <th class="text-end">RP</th>
                <th class="text-end">PV</th>
                <th class="text-end">Đợi OB</th>
                <th class="text-end">Đã OB</th>
                <th class="text-end">Tỷ lệ OB</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="r in detailRows" :key="r.id">
                <td>
                  <div class="fw-semibold">{{ r.name }}</div>
                  <div v-if="activeBreakdown === 'project' && r.factoryName" class="small text-muted">
                    {{ r.factoryName }}
                  </div>
                </td>
                <td class="text-end">{{ num(r.cv) }}</td>
                <td class="text-end">{{ num(r.rp) }}</td>
                <td class="text-end">{{ num(r.pv) }}</td>
                <td class="text-end">{{ num(r.waitOb) }}</td>
                <td class="text-end fw-bold text-success">{{ num(r.ob) }}</td>
                <td class="text-end">{{ rate(r.ob, r.cv) }}</td>
              </tr>
              <tr v-if="!detailRows.length">
                <td colspan="7" class="text-center text-muted py-5">
                  <template v-if="loading">
                    <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu...
                  </template>
                  <template v-else>
                    <i class="bi bi-inbox fs-3 d-block mb-1" />Chưa có dữ liệu thống kê {{ profileLabel }}.
                  </template>
                </td>
              </tr>
            </tbody>
            <tfoot>
              <tr class="gt-total-row">
                <td>Tổng cộng</td>
                <td class="text-end">{{ num(detailTotal.cv) }}</td>
                <td class="text-end">{{ num(detailTotal.rp) }}</td>
                <td class="text-end">{{ num(detailTotal.pv) }}</td>
                <td class="text-end">{{ num(detailTotal.waitOb) }}</td>
                <td class="text-end text-success">{{ num(detailTotal.ob) }}</td>
                <td class="text-end">{{ rate(detailTotal.ob, detailTotal.cv) }}</td>
              </tr>
            </tfoot>
          </table>
        </div>
      </div>
    </section>
  </div>
</template>
