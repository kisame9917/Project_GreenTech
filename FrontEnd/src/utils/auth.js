import { ref } from 'vue'

const STORAGE_KEY = 'gt.auth.user'

function loadStoredUser() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    return raw ? JSON.parse(raw) : null
  } catch {
    return null
  }
}

export const authUser = ref(loadStoredUser())

export function isAuthenticated() {
  return Boolean(authUser.value && authUser.value.maNhanVien)
}

export function setAuthUser(user) {
  authUser.value = user
  localStorage.setItem(STORAGE_KEY, JSON.stringify(user))
}

export function clearAuthUser() {
  authUser.value = null
  localStorage.removeItem(STORAGE_KEY)
}

export function isAdmin() {
  return authUser.value?.maVaiTro?.toUpperCase() === 'ADMIN'
}

export function isLeader() {
  return authUser.value?.maVaiTro?.toUpperCase() === 'LEADER'
}

export function isHr() {
  return authUser.value?.maVaiTro?.toUpperCase() === 'HR'
}

export function isAdminOrLeader() {
  return isAdmin() || isLeader()
}

export function canEditOwned(ownerId) {
  if (isAdmin() || isLeader()) return true
  if (!ownerId || !authUser.value?.maNhanVien) return false
  return ownerId === authUser.value.maNhanVien
}

export function canDelete() {
  return isAdmin()
}

export function canCreatePerson() {
  return isAuthenticated()
}
