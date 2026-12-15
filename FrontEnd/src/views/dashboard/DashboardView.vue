<script setup>
import { computed } from 'vue'
import { PERSON_STATUS } from '../people/constants.js'
import './dashboard.css'

const props = defineProps({
  title: { type: String, default: 'Dashboard' },
  userName: { type: String, default: 'GreenTech Admin' },
  // Dữ liệu từ API (nối database sau):
  // { cards: { totalCv, totalProjects, totalJobs, totalRp, totalInterview, totalWaitOb, totalOb, newThisMonth },
  //   trend: [{ date: 'yyyy-mm-dd', count }],
  //   upcoming: [{ id, title, scheduledAt, type }],
  //   byStatus: { cv: 0, ... },
  //   topProjects: [{ id, name, cv }],
  //   topJobs: [{ id, title, projectName }],
  //   staffStats: [{ id, name, cv }] }
  data: { type: Object, default: () => ({}) },
  loading: { type: Boolean, default: false },
})

const SCHEDULE_TYPE = {
  interview: { label: 'Phỏng vấn', tone: 'info' },
  ob: { label: 'Onboarding', tone: 'success' },
  follow_up: { label: 'Follow-up', tone: 'warning' },
  other: { label: 'Khác', tone: 'secondary' },
}

const num = (v) => Number(v || 0).toLocaleString('vi-VN')

const cards = computed(() => {
  const c = props.data?.cards || {}
  return [
    { label: 'Tổng ứng viên / CV', value: c.totalCv, icon: 'bi-person-lines-fill', tone: 'brand' },
    { label: 'Tổng dự án', value: c.totalProjects, icon: 'bi-kanban', tone: 'blue' },
    { label: 'Tổng job', value: c.totalJobs, icon: 'bi-briefcase', tone: 'indigo' },
    { label: 'Tổng RP', value: c.totalRp, icon: 'bi-file-earmark-text', tone: 'amber' },
    { label: 'Tổng PV', value: c.totalInterview, icon: 'bi-calendar-event', tone: 'blue' },
    { label: 'Wait OB', value: c.totalWaitOb, icon: 'bi-hourglass-split', tone: 'amber' },
    { label: 'Đã OB', value: c.totalOb, icon: 'bi-person-check', tone: 'green' },
    { label: 'CV mới tháng này', value: c.newThisMonth, icon: 'bi-person-plus', tone: 'green' },
  ]
})

const trend = computed(() => props.data?.trend || [])
const trendMax = computed(() => Math.max(1, ...trend.value.map((t) => Number(t.count) || 0)))
const barHeight = (count) => (count ? `${Math.max((count / trendMax.value) * 100, 6)}%` : '0%')

const upcoming = computed(() => props.data?.upcoming || [])
const statusEntries = computed(() =>
  Object.entries(props.data?.byStatus || {}).sort((a, b) => b[1] - a[1]),
)
const topProjects = computed(() => props.data?.topProjects || [])
const topJobs = computed(() => props.data?.topJobs || [])
const staffStats = computed(() => props.data?.staffStats || [])
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Xin chào, {{ userName }}</h1>
        <p class="gt-page-sub">Tổng quan toàn hệ thống</p>
      </div>
    </div>

    <div v-if="loading" class="gt-card p-5 text-center text-muted">
      <span class="spinner-border spinner-border-sm text-success me-2" />Đang tải dữ liệu dashboard...
    </div>

    <template v-else>
      <!-- 8 KPI cards -->
      <div class="row g-3">
        <div v-for="card in cards" :key="card.label" class="col-6 col-md-4 col-xl-3">
          <div class="gt-stat h-100">
            <span class="gt-stat-icon" :class="`tone-${card.tone}`">
              <i class="bi" :class="card.icon" />
            </span>
            <div class="min-w-0">
              <div class="gt-stat-label text-truncate">{{ card.label }}</div>
              <div class="gt-stat-value">{{ num(card.value) }}</div>
            </div>
          </div>
        </div>
      </div>

      <!-- Trend + Upcoming -->
      <div class="row g-3">
        <div class="col-12 col-lg-8">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-bar-chart-fill" /> Ứng viên mới (14 ngày)
            </h2>
            <div v-if="!trend.length" class="gt-dash-empty">
              <i class="bi bi-bar-chart" />
              <span>Chưa có dữ liệu.</span>
            </div>
            <div v-else class="gt-trend">
              <div v-for="t in trend" :key="t.date" class="gt-trend-col">
                <div class="gt-trend-bar-wrap">
                  <span class="gt-trend-val">{{ t.count }}</span>
                  <div
                    class="gt-trend-bar"
                    :style="{ height: barHeight(t.count) }"
                    :title="`${t.date}: ${t.count} ứng viên`"
                  />
                </div>
                <span class="gt-trend-day">{{ String(t.date).slice(8) }}</span>
              </div>
            </div>
          </section>
        </div>

        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-calendar-check" /> Lịch sắp tới
            </h2>
            <div v-if="!upcoming.length" class="gt-dash-empty">
              <i class="bi bi-calendar-x" />
              <span>Không có lịch sắp tới.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="s in upcoming" :key="s.id" class="gt-dash-item">
                <div class="min-w-0">
                  <div class="fw-medium text-truncate">{{ s.title }}</div>
                  <div class="small text-muted">{{ s.scheduledAt }}</div>
                </div>
                <span
                  v-if="SCHEDULE_TYPE[s.type]"
                  class="badge gt-status"
                  :class="`gt-status-${SCHEDULE_TYPE[s.type].tone}`"
                >
                  {{ SCHEDULE_TYPE[s.type].label }}
                </span>
              </li>
            </ul>
          </section>
        </div>
      </div>

      <!-- Status breakdown -->
      <section class="gt-card gt-dash-card">
        <h2 class="gt-dash-title">
          <i class="bi bi-pie-chart" /> Ứng viên theo trạng thái
        </h2>
        <div v-if="!statusEntries.length" class="gt-dash-empty py-3">
          <span>Chưa có dữ liệu.</span>
        </div>
        <div v-else class="d-flex flex-wrap gap-3">
          <div v-for="[key, count] in statusEntries" :key="key" class="d-inline-flex align-items-center gap-2">
            <span
              class="badge gt-status"
              :class="`gt-status-${PERSON_STATUS[key]?.tone || 'secondary'}`"
            >
              {{ PERSON_STATUS[key]?.label || key }}
            </span>
            <span class="fw-bold small text-secondary">{{ num(count) }}</span>
          </div>
        </div>
      </section>

      <!-- Top projects / Top jobs / Staff stats -->
      <div class="row g-3">
        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-trophy" /> Top dự án nhiều CV
            </h2>
            <div v-if="!topProjects.length" class="gt-dash-empty py-3">
              <span>Chưa có dữ liệu.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="p in topProjects" :key="p.id" class="gt-dash-item">
                <span class="text-truncate">{{ p.name }}</span>
                <span class="badge gt-status gt-status-success">{{ num(p.cv) }} CV</span>
              </li>
            </ul>
          </section>
        </div>

        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-briefcase" /> Top job đang chạy
            </h2>
            <div v-if="!topJobs.length" class="gt-dash-empty py-3">
              <span>Chưa có dữ liệu.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="j in topJobs" :key="j.id" class="gt-dash-item">
                <a href="#" class="gt-link text-truncate" @click.prevent>{{ j.title }}</a>
                <span class="small text-muted text-nowrap">{{ j.projectName }}</span>
              </li>
            </ul>
          </section>
        </div>

        <div class="col-12 col-lg-4">
          <section class="gt-card gt-dash-card h-100">
            <h2 class="gt-dash-title">
              <i class="bi bi-people" /> Theo nhân viên phụ trách
            </h2>
            <div v-if="!staffStats.length" class="gt-dash-empty py-3">
              <span>Chưa có dữ liệu.</span>
            </div>
            <ul v-else class="gt-dash-list">
              <li v-for="s in staffStats" :key="s.id" class="gt-dash-item">
                <span class="text-truncate">{{ s.name }}</span>
                <span class="badge gt-status gt-status-primary">{{ num(s.cv) }} CV</span>
              </li>
            </ul>
          </section>
        </div>
      </div>
    </template>
  </div>
</template>
