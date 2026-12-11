<script setup>
import { RouterLink } from 'vue-router'

defineProps({
  open: {
    type: Boolean,
    default: false,
  },
})

const emit = defineEmits(['close'])

const navItems = [
  { to: '/dashboard', label: 'Dashboard', icon: 'bi-house-door' },
  { to: '/reports', label: 'Thống kê', icon: 'bi-bar-chart-line' },
  { to: '/candidates', label: 'Ứng viên', icon: 'bi-person-badge' },
  { to: '/workers', label: 'Công nhân', icon: 'bi-people' },
  { to: '/candidate-projects', label: 'Dự án ứng viên', icon: 'bi-folder2-open' },
  { to: '/worker-projects', label: 'Dự án công nhân', icon: 'bi-briefcase' },
  { to: '/factories', label: 'Nhà máy', icon: 'bi-building' },
]

const currentYear = new Date().getFullYear()
</script>

<template>
  <div
    v-if="open"
    class="offcanvas-backdrop fade show d-lg-none"
    aria-hidden="true"
    @click="emit('close')"
  />

  <aside
    class="gt-sidebar offcanvas-lg offcanvas-start d-flex flex-column"
    :class="{ show: open }"
    tabindex="-1"
    aria-label="Thanh điều hướng chính"
  >
    <div class="gt-sidebar-brand d-flex align-items-center justify-content-between">
      <RouterLink
        to="/dashboard"
        class="d-flex align-items-center justify-content-center flex-grow-1 text-decoration-none"
        @click="emit('close')"
      >
        <img src="/logo.jpeg" alt="GreenTech" class="gt-sidebar-logo" />
      </RouterLink>

      <button
        type="button"
        class="btn-close d-lg-none ms-2"
        aria-label="Đóng menu"
        @click="emit('close')"
      />
    </div>

    <nav class="gt-nav-list flex-grow-1 overflow-y-auto">
      <RouterLink
        v-for="item in navItems"
        :key="item.to"
        :to="item.to"
        class="gt-nav-link"
        active-class="active"
        @click="emit('close')"
      >
        <i class="bi" :class="item.icon" aria-hidden="true" />
        <span>{{ item.label }}</span>
      </RouterLink>
    </nav>

    <div class="gt-sidebar-footer">
      © {{ currentYear }} GreenTech ATS
    </div>
  </aside>
</template>
