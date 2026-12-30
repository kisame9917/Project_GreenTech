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
const showSupportModal = ref(false)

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
    showSupportModal.value = false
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

function openSupport() {
  openMenu.value = null
  showSupportModal.value = true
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
            <button type="button" class="gt-menu-item" role="menuitem" @click="openSupport">
              <i class="bi bi-headset" /> Liên hệ hỗ trợ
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

    <Teleport to="body">
      <div
        v-if="showSupportModal"
        class="modal fade show d-block gt-support-backdrop"
        tabindex="-1"
        role="dialog"
        aria-modal="true"
        @click.self="showSupportModal = false"
      >
        <div class="modal-dialog modal-dialog-centered">
          <div class="modal-content gt-support-modal border-0 shadow-lg">
            <div class="modal-header border-0 pb-2">
              <div class="d-flex align-items-center gap-2">
                <span class="gt-support-badge">
                  <i class="bi bi-headset" />
                </span>
                <div>
                  <h5 class="modal-title fw-bold mb-0">Liên hệ hỗ trợ</h5>
                  <div class="small text-muted">Hỗ trợ kỹ thuật &amp; vận hành hệ thống</div>
                </div>
              </div>
              <button type="button" class="btn-close" aria-label="Đóng" @click="showSupportModal = false" />
            </div>

            <div class="modal-body pt-2">
              <div class="gt-support-notice mb-3">
                <i class="bi bi-info-circle-fill me-2" />
                <span>Liên hệ hỗ trợ khi gặp sự cố hoặc thắc mắc liên quan đến hệ thống</span>
              </div>

              <div class="gt-support-list">
                <div class="gt-support-item">
                  <span class="gt-support-icon tone-green"><i class="bi bi-person-badge" /></span>
                  <div>
                    <div class="gt-support-label">Họ tên</div>
                    <div class="gt-support-value">Nguyễn Như Thắng</div>
                  </div>
                </div>

                <div class="gt-support-item">
                  <span class="gt-support-icon tone-blue"><i class="bi bi-telephone" /></span>
                  <div>
                    <div class="gt-support-label">Số điện thoại</div>
                    <a href="tel:0968526897" class="gt-support-value gt-support-link">0968526897</a>
                  </div>
                </div>

                <div class="gt-support-item">
                  <span class="gt-support-icon tone-amber"><i class="bi bi-envelope" /></span>
                  <div>
                    <div class="gt-support-label">Email</div>
                    <a href="mailto:nhuthang510@gmail.com" class="gt-support-value gt-support-link">nhuthang510@gmail.com</a>
                  </div>
                </div>

                <div class="gt-support-item">
                  <span class="gt-support-icon tone-sky"><i class="bi bi-telegram" /></span>
                  <div>
                    <div class="gt-support-label">Telegram</div>
                    <a
                      href="https://t.me/kisame9917"
                      target="_blank"
                      rel="noopener noreferrer"
                      class="gt-support-value gt-support-link"
                    >
                      https://t.me/kisame9917
                    </a>
                  </div>
                </div>
              </div>
            </div>

            <div class="modal-footer border-0 pt-0">
              <button type="button" class="btn btn-success btn-sm px-3" @click="showSupportModal = false">Đóng</button>
            </div>
          </div>
        </div>
      </div>
    </Teleport>
  </header>
</template>

<style scoped>
.gt-support-backdrop {
  background: rgba(15, 23, 42, 0.45);
  backdrop-filter: blur(2px);
}

.gt-support-modal {
  border-radius: 1rem;
  overflow: hidden;
}

.gt-support-badge {
  width: 38px;
  height: 38px;
  border-radius: 0.75rem;
  background: var(--gt-brand-100, #dcfce7);
  color: var(--gt-brand-700, #15803d);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.15rem;
}

.gt-support-notice {
  display: flex;
  align-items: flex-start;
  padding: 0.7rem 0.9rem;
  border-radius: 0.75rem;
  background: #f0fdf4;
  border: 1px solid #bbf7d0;
  color: #166534;
  font-size: 0.85rem;
  font-weight: 500;
}

.gt-support-list {
  display: flex;
  flex-direction: column;
  gap: 0.65rem;
}

.gt-support-item {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.6rem 0.8rem;
  border-radius: 0.75rem;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
}

.gt-support-icon {
  width: 34px;
  height: 34px;
  border-radius: 0.6rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1rem;
  flex-shrink: 0;
}

.gt-support-icon.tone-green { background: #dcfce7; color: #15803d; }
.gt-support-icon.tone-blue { background: #dbeafe; color: #1d4ed8; }
.gt-support-icon.tone-amber { background: #fef3c7; color: #b45309; }
.gt-support-icon.tone-sky { background: #e0f2fe; color: #0284c7; }

.gt-support-label {
  font-size: 0.75rem;
  color: #64748b;
  line-height: 1.2;
}

.gt-support-value {
  font-size: 0.9rem;
  font-weight: 600;
  color: #0f172a;
  word-break: break-word;
}

.gt-support-link {
  color: #15803d;
  text-decoration: none;
}

.gt-support-link:hover {
  text-decoration: underline;
}
</style>
