<script setup>
import { computed } from 'vue'
import { RouterLink } from 'vue-router'
import { isAdmin } from '../utils/auth.js'

defineProps({
  collapsed: { type: Boolean, default: false },
  mobileOpen: { type: Boolean, default: false },
})

const emit = defineEmits(['close'])

const navGroups = computed(() => [
  {
    label: 'Tổng quan',
    items: [
      { to: '/dashboard', label: 'Dashboard', icon: 'bi-grid-1x2' },
      { to: '/reports', label: 'Thống kê', icon: 'bi-bar-chart-line' },
    ],
  },
  {
    label: 'Nhân sự',
    items: [
      { to: '/candidates', label: 'Ứng viên', icon: 'bi-person-badge' },
      { to: '/workers', label: 'Công nhân', icon: 'bi-people' },
    ],
  },
  {
    label: 'Dự án',
    items: [
      { to: '/candidate-projects', label: 'Dự án ứng viên', icon: 'bi-folder2-open' },
      { to: '/worker-projects', label: 'Dự án công nhân', icon: 'bi-briefcase' },
      { to: '/factories', label: 'Nhà máy', icon: 'bi-building' },
    ],
  },
  ...(isAdmin()
    ? [
        {
          label: 'Hệ thống',
          items: [
            { to: '/settings', label: 'Cài đặt', icon: 'bi-gear' },
          ],
        },
      ]
    : []),
])

const currentYear = new Date().getFullYear()
</script>

<template>
  <Transition name="gt-fade">
    <div v-if="mobileOpen" class="gt-backdrop" aria-hidden="true" @click="emit('close')" />
  </Transition>

  <aside
    class="gt-sidebar"
    :class="{ collapsed, open: mobileOpen }"
    aria-label="Thanh điều hướng chính"
  >
    <div class="gt-sidebar-brand">
      <RouterLink to="/dashboard" class="gt-brand-link" title="GreenTech ATS">
        <img src="/logo.png" alt="GreenTech" class="gt-sidebar-logo" />
      </RouterLink>
      <button
        type="button"
        class="btn btn-sm gt-sidebar-close d-lg-none"
        aria-label="Đóng menu"
        @click="emit('close')"
      >
        <i class="bi bi-x-lg" />
      </button>
    </div>

    <nav class="gt-nav">
      <div v-for="group in navGroups" :key="group.label" class="gt-nav-group">
        <div class="gt-nav-group-label">
          <span>{{ group.label }}</span>
        </div>
        <RouterLink
          v-for="item in group.items"
          :key="item.to"
          :to="item.to"
          class="gt-nav-link"
          active-class="active"
          :title="collapsed ? item.label : undefined"
        >
          <i class="bi" :class="item.icon" aria-hidden="true" />
          <span class="gt-nav-text">{{ item.label }}</span>
        </RouterLink>
      </div>
    </nav>

    <div class="gt-sidebar-footer">
      <span class="gt-nav-text">© {{ currentYear }} GreenTech ATS</span>
      <span class="gt-footer-mini">©{{ String(currentYear).slice(2) }}</span>
    </div>
  </aside>
</template>
