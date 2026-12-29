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

const notifications = ref([])
const unreadCount = ref(0)
const notifLoading = ref(false)

async function loadNotifications(silent = false) {
  if (!authUser.value?.maNhanVien) return
  if (!silent) notifLoading.value = true
  try {
    const res = await fetch('/api/thong-bao?limit=15', { credentials: 'include' })
    if (res.status === 401) return
    if (!res.ok) return
    const data = await res.json()
    unreadCount.value = Number(data.unreadCount || 0)
    notifications.value = Array.isArray(data.items) ? data.items : []
  } catch {
    // ignore background polling error
  } finally {
    if (!silent) notifLoading.value = false
  }
}

async function handleNotifClick(item) {
  openMenu.value = null
  if (!item.daDoc) {
    item.daDoc = true
    unreadCount.value = Math.max(0, unreadCount.value - 1)
    fetch(`/api/thong-bao/${encodeURIComponent(item.id)}/read`, {
      method: 'PATCH',
      credentials: 'include',
    }).catch(() => {})
  }
  if (item.duongDan) {
    router.push(item.duongDan)
  }
}

async function handleMarkAllRead() {
  if (!unreadCount.value) return
  notifications.value.forEach((n) => { n.daDoc = true })
  unreadCount.value = 0
  try {
    await fetch('/api/thong-bao/read-all', {
      method: 'PATCH',
      credentials: 'include',
    })
  } catch {
    loadNotifications(true)
  }
}

function notifIcon(loai) {
  switch (loai) {
    case 'ASSIGN': return 'bi-person-check-fill'
    case 'CREATE': return 'bi-person-plus-fill'
    case 'STATUS': return 'bi-arrow-repeat'
    case 'PROJECT': return 'bi-briefcase-fill'
    default: return 'bi-bell-fill'
  }
}

function notifTone(loai) {
  switch (loai) {
    case 'ASSIGN': return 'tone-assign'
    case 'CREATE': return 'tone-create'
    case 'STATUS': return 'tone-status'
    case 'PROJECT': return 'tone-project'
    default: return 'tone-system'
  }
}

function formatRelativeTime(iso) {
  if (!iso) return ''
  const date = new Date(iso)
  if (Number.isNaN(date.getTime())) return ''
  const diffSec = Math.floor((Date.now() - date.getTime()) / 1000)
  if (diffSec < 60) return 'Vừa xong'
  const diffMin = Math.floor(diffSec / 60)
  if (diffMin < 60) return `${diffMin} phút trước`
  const diffHour = Math.floor(diffMin / 60)
  if (diffHour < 24) return `${diffHour} giờ trước`
  const diffDay = Math.floor(diffHour / 24)
  if (diffDay < 7) return `${diffDay} ngày trước`
  return `${pad(date.getDate())}/${pad(date.getMonth() + 1)}/${date.getFullYear()}`
}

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
let notifTimerId = null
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
  loadNotifications(true)
  notifTimerId = setInterval(() => { loadNotifications(true) }, 45_000)
  document.addEventListener('mousedown', handleOutsideClick)
  document.addEventListener('keydown', onKeydown)
})
onBeforeUnmount(() => {
  clearInterval(timerId)
  clearInterval(notifTimerId)
  document.removeEventListener('mousedown', handleOutsideClick)
  document.removeEventListener('keydown', onKeydown)
})

function toggle(name) {
  const opening = openMenu.value !== name
  openMenu.value = opening ? name : null
  if (opening && name === 'notif') {
    loadNotifications(false)
  }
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
          GreenTech <span class="gt-header-title-accent"></span>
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
          <span v-if="unreadCount > 0" class="gt-notif-badge">{{ unreadCount > 9 ? '9+' : unreadCount }}</span>
        </button>

        <Transition name="gt-pop">
          <div v-if="openMenu === 'notif'" class="gt-menu gt-menu-notif" role="menu">
            <div class="gt-menu-header d-flex justify-content-between align-items-center gap-2">
              <div class="d-flex align-items-center gap-2">
                <span class="fw-semibold">Thông báo</span>
                <span class="badge rounded-pill gt-badge-soft">{{ unreadCount }} mới</span>
              </div>
              <button
                v-if="unreadCount > 0"
                type="button"
                class="btn btn-link btn-sm p-0 text-decoration-none gt-notif-readall"
                @click="handleMarkAllRead"
              >
                Đọc tất cả
              </button>
            </div>

            <div v-if="notifLoading && !notifications.length" class="gt-menu-empty">
              <span class="spinner-border spinner-border-sm text-success me-1" />Đang tải thông báo...
            </div>
            <div v-else-if="!notifications.length" class="gt-menu-empty">
              <i class="bi bi-bell-slash" />
              <div>Chưa có thông báo mới.</div>
            </div>
            <div v-else class="gt-notif-list">
              <button
                v-for="item in notifications"
                :key="item.id"
                type="button"
                class="gt-notif-item"
                :class="{ unread: !item.daDoc }"
                role="menuitem"
                @click="handleNotifClick(item)"
              >
                <span class="gt-notif-icon" :class="notifTone(item.loai)">
                  <i class="bi" :class="notifIcon(item.loai)" />
                </span>
                <span class="gt-notif-content">
                  <span class="gt-notif-title">{{ item.tieuDe }}</span>
                  <span class="gt-notif-desc">{{ item.noiDung }}</span>
                  <span class="gt-notif-time">{{ formatRelativeTime(item.ngayTao) }}</span>
                </span>
                <span v-if="!item.daDoc" class="gt-notif-unread-dot" />
              </button>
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
