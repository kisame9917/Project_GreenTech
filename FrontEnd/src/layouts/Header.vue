<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

const emit = defineEmits(['toggle-sidebar'])

const router = useRouter()
const menuRef = ref(null)
const notifOpen = ref(false)
const userOpen = ref(false)

const WEEKDAYS_VI = [
  'Chủ Nhật',
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
]

function formatVietnameseNow(date) {
  const pad = (n) => String(n).padStart(2, '0')
  const weekday = WEEKDAYS_VI[date.getDay()]
  const day = pad(date.getDate())
  const month = pad(date.getMonth() + 1)
  const year = date.getFullYear()
  const hours = pad(date.getHours())
  const minutes = pad(date.getMinutes())
  return `${weekday}, ${day}/${month}/${year} • ${hours}:${minutes}`
}

const nowText = ref(formatVietnameseNow(new Date()))
let timerId = null

function handleOutsideClick(event) {
  if (menuRef.value && !menuRef.value.contains(event.target)) {
    notifOpen.value = false
    userOpen.value = false
  }
}

onMounted(() => {
  timerId = setInterval(() => {
    nowText.value = formatVietnameseNow(new Date())
  }, 30_000)
  document.addEventListener('mousedown', handleOutsideClick)
})

onBeforeUnmount(() => {
  if (timerId) clearInterval(timerId)
  document.removeEventListener('mousedown', handleOutsideClick)
})

function toggleNotif() {
  notifOpen.value = !notifOpen.value
  userOpen.value = false
}

function toggleUser() {
  userOpen.value = !userOpen.value
  notifOpen.value = false
}

function goDashboard() {
  userOpen.value = false
  router.push('/dashboard')
}
</script>

<template>
  <header class="gt-header d-flex align-items-center justify-content-between gap-3">
    <div class="d-flex align-items-center gap-3 min-w-0">
      <button
        type="button"
        class="gt-icon-btn d-lg-none"
        aria-label="Mở menu điều hướng"
        @click="emit('toggle-sidebar')"
      >
        <i class="bi bi-list fs-5" />
      </button>

      <div class="min-w-0">
        <div class="gt-header-title text-truncate">GreenTech ATS</div>
        <div class="gt-header-time text-truncate">{{ nowText }}</div>
      </div>
    </div>

    <div ref="menuRef" class="d-flex align-items-center gap-2">
      <!-- Notification bell -->
      <div class="dropdown">
        <button
          type="button"
          class="gt-icon-btn"
          aria-label="Thông báo"
          :aria-expanded="notifOpen"
          @click="toggleNotif"
        >
          <i class="bi bi-bell-fill" />
          <span class="gt-notif-dot" />
        </button>

        <div
          v-if="notifOpen"
          class="dropdown-menu dropdown-menu-end show gt-dropdown-menu mt-2"
        >
          <div class="px-3 py-2 border-bottom">
            <div class="fw-semibold small text-dark">Thông báo</div>
          </div>
          <div class="px-3 py-3 text-center small text-muted">
            Chưa có thông báo mới.
          </div>
        </div>
      </div>

      <!-- User profile pill -->
      <div class="dropdown">
        <button
          type="button"
          class="gt-user-pill"
          :aria-expanded="userOpen"
          @click="toggleUser"
        >
          <span class="gt-user-avatar">G</span>
          <span class="d-none d-sm-inline">GT</span>
          <i class="bi bi-chevron-down small text-muted" />
        </button>

        <div
          v-if="userOpen"
          class="dropdown-menu dropdown-menu-end show gt-dropdown-menu mt-2"
        >
          <div class="px-3 py-2 border-bottom mb-1">
            <div class="fw-semibold small text-dark text-truncate">GreenTech</div>
            <div class="small text-muted text-truncate">Hệ thống quản trị tuyển dụng</div>
          </div>
          <button
            type="button"
            class="dropdown-item d-flex align-items-center gap-2"
            @click="goDashboard"
          >
            <i class="bi bi-person-circle" />
            <span>Hồ sơ cá nhân</span>
          </button>
          <button
            type="button"
            class="dropdown-item d-flex align-items-center gap-2 text-danger"
            @click="userOpen = false"
          >
            <i class="bi bi-box-arrow-right" />
            <span>Đăng xuất</span>
          </button>
        </div>
      </div>
    </div>
  </header>
</template>
