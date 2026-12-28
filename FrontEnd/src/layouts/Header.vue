<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { authUser, clearAuthUser } from '../utils/auth.js'
import ProfileModal from './ProfileModal.vue'

defineProps({
  sidebarExpanded: { type: Boolean, default: true },
})
const emit = defineEmits(['toggle-sidebar'])

const router = useRouter()
const route = useRoute()
const menuRef = ref(null)
const openMenu = ref(null) // 'notif' | 'user' | null
const showProfileModal = ref(false)

const WEEKDAYS_VI = ['Chủ Nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy']

const now = ref(new Date())
const pad = (n) => String(n).padStart(2, '0')
const dateText = computed(() => {
  const d = now.value
  return `${WEEKDAYS_VI[d.getDay()]}, ${pad(d.getDate())}/${pad(d.getMonth() + 1)}/${d.getFullYear()}`
})
const timeText = computed(() => `${pad(now.value.getHours())}:${pad(now.value.getMinutes())}`)

const user = computed(() => {
  const u = authUser.value
  const name = u?.hoTen || 'GreenTech Admin'
  const initials = name
    .trim()
    .split(/\s+/)
    .slice(-2)
    .map((w) => w[0]?.toUpperCase() || '')
    .join('') || 'GT'
  return {
    name,
    role: u?.maVaiTro || 'Nhân viên',
    email: u?.tenDangNhap || 'admin@greentech.vn',
    initials,
  }
})

async function handleLogout() {
  openMenu.value = null
  try {
    await fetch('/api/auth/logout', { method: 'POST' })
  } catch {
    // ignore network error on logout
  }
  clearAuthUser()
  router.replace('/login')
}

let timerId = null
function handleOutsideClick(event) {
  if (menuRef.value && !menuRef.value.contains(event.target)) openMenu.value = null
}
function onKeydown(e) {
  if (e.key === 'Escape') {
    openMenu.value = null
    showProfileModal.value = false
  }
}

onMounted(() => {
  timerId = setInterval(() => { now.value = new Date() }, 15_000)
  document.addEventListener('mousedown', handleOutsideClick)
  document.addEventListener('keydown', onKeydown)
})
onBeforeUnmount(() => {
  clearInterval(timerId)
  document.removeEventListener('mousedown', handleOutsideClick)
  document.removeEventListener('keydown', onKeydown)
})

function toggle(name) {
  openMenu.value = openMenu.value === name ? null : name
}
function openProfile() {
  openMenu.value = null
  showProfileModal.value = true
}

const pageTitle = computed(() => route.matched.at(-1)?.props?.default?.title ?? '')
</script>

<template>
  <header class="gt-header">
    <div class="d-flex align-items-center gap-3 min-w-0">
      <button
        type="button"
        class="gt-icon-btn gt-toggle-btn"
        :aria-label="sidebarExpanded ? 'Thu gọn thanh bên' : 'Mở thanh bên'"
        :aria-expanded="sidebarExpanded"
        :title="sidebarExpanded ? 'Thu gọn thanh bên' : 'Mở thanh bên'"
        @click="emit('toggle-sidebar')"
      >
        <i class="bi" :class="sidebarExpanded ? 'bi-text-indent-right' : 'bi-text-indent-left'" />
      </button>

      <div class="gt-header-divider d-none d-sm-block" />

      <div class="gt-header-heading min-w-0">
        <div class="gt-header-title text-truncate">
          GreenTech <span class="gt-header-title-accent">ATS</span>
          <span v-if="pageTitle" class="gt-header-page d-none d-md-inline">
            <i class="bi bi-chevron-right" /> {{ pageTitle }}
          </span>
        </div>
        <div class="gt-header-time text-truncate">
          <i class="bi bi-calendar3 gt-date-part" />
          <span class="gt-date-part">{{ dateText }}</span>
          <span class="gt-dot gt-date-part" />
          <i class="bi bi-clock" />
          <span>{{ timeText }}</span>
        </div>
      </div>
    </div>

    <div ref="menuRef" class="d-flex align-items-center gap-2 flex-shrink-0">
      <!-- Notifications -->
      <div class="gt-menu-anchor">
        <button
          type="button"
          class="gt-icon-btn"
          aria-label="Thông báo"
          :aria-expanded="openMenu === 'notif'"
          @click="toggle('notif')"
        >
          <i class="bi bi-bell" />
          <span class="gt-notif-dot" />
        </button>

        <Transition name="gt-pop">
          <div v-if="openMenu === 'notif'" class="gt-menu gt-menu-notif" role="menu">
            <div class="gt-menu-header d-flex justify-content-between align-items-center">
              <span class="fw-semibold">Thông báo</span>
              <span class="badge rounded-pill gt-badge-soft">0 mới</span>
            </div>
            <div class="gt-menu-empty">
              <i class="bi bi-bell-slash" />
              <div>Chưa có thông báo mới.</div>
            </div>
          </div>
        </Transition>
      </div>

      <!-- User -->
      <div class="gt-menu-anchor">
        <button
          type="button"
          class="gt-user-pill"
          :class="{ active: openMenu === 'user' }"
          :aria-expanded="openMenu === 'user'"
          aria-haspopup="menu"
          @click="toggle('user')"
        >
          <span class="gt-user-avatar">{{ user.initials }}</span>
          <span class="gt-user-meta d-none d-md-flex">
            <span class="gt-user-name">{{ user.name }}</span>
            <span class="gt-user-role">{{ user.role }}</span>
          </span>
          <i class="bi bi-chevron-down gt-chevron" />
        </button>

        <Transition name="gt-pop">
          <div v-if="openMenu === 'user'" class="gt-menu gt-menu-user" role="menu">
            <div class="gt-menu-profile">
              <span class="gt-user-avatar lg">{{ user.initials }}</span>
              <div class="min-w-0">
                <div class="fw-semibold text-truncate">{{ user.name }}</div>
                <div class="small text-muted text-truncate">{{ user.email }}</div>
              </div>
            </div>
            <div class="gt-menu-sep" />
            <button type="button" class="gt-menu-item" role="menuitem" @click="openProfile">
              <i class="bi bi-person-circle" /> Hồ sơ cá nhân
            </button>
            <div class="gt-menu-sep" />
            <button type="button" class="gt-menu-item danger" role="menuitem" @click="handleLogout">
              <i class="bi bi-box-arrow-right" /> Đăng xuất
            </button>
          </div>
        </Transition>
      </div>
    </div>

    <ProfileModal :open="showProfileModal" @close="showProfileModal = false" />
  </header>
</template>
