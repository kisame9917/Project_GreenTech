<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import FilterPanel from '../shared/FilterPanel.vue'
import DataTableCard from '../shared/DataTableCard.vue'
import EditAccountModal from './EditAccountModal.vue'
import { clearAuthUser, isAdmin } from '../../utils/auth.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'

const router = useRouter()

defineProps({
  title: { type: String, default: 'Cài đặt' },
})

const ROLE_META = {
  LEADER: { label: 'LEADER', tone: 'primary' },
  HR: { label: 'HR', tone: 'info' },
}

const STATUS_META = {
  active: { label: 'Hoạt động', tone: 'success' },
  inactive: { label: 'Đã nghỉ', tone: 'secondary' },
}

const accounts = ref([])
const loading = ref(false)
const fetchError = ref('')
const savingIds = ref(new Set())
const showEditModal = ref(false)
const editingAccount = ref(null)

function openAddAccount() {
  editingAccount.value = null
  showEditModal.value = true
}

function openEditAccount(row) {
  editingAccount.value = row
  showEditModal.value = true
}

function handleAccountSaved(updated) {
  const mapped = mapAccount(updated)
  const idx = accounts.value.findIndex((a) => a.id === mapped.id)
  if (idx >= 0) {
    accounts.value[idx] = mapped
  } else {
    loadAccounts()
  }
}

async function handleDeleteAccount(row) {
  if (!isAdmin()) return
  const ok = await confirmDialog({
    title: 'Xóa tài khoản',
    message: `Bạn có chắc muốn xóa tài khoản "${row.fullName}" (#${row.code})?`,
    confirmText: 'Xóa',
  })
  if (!ok) return

  fetchError.value = ''
  try {
    const res = await fetch(`/api/users/${encodeURIComponent(row.id)}`, {
      method: 'DELETE',
      credentials: 'include',
    })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!res.ok) {
      const data = await res.json().catch(() => ({}))
      throw new Error(data.message || `Không thể xóa tài khoản (HTTP ${res.status})`)
    }
    accounts.value = accounts.value.filter((a) => a.id !== row.id)
    showToast(`Đã xóa tài khoản "${row.fullName}".`)
  } catch (err) {
    fetchError.value = err.message || 'Xóa tài khoản thất bại.'
  }
}

const empty = () => ({ search: '', role: '', status: '' })
const draft = reactive(empty())
const applied = ref(empty())

function mapAccount(item) {
  return {
    id: item.maNhanVien,
    code: item.maNhanVien || '',
    fullName: item.hoTen || '',
    username: item.tenDangNhap || '',
    phone: item.soDienThoai || '—',
    role: String(item.maVaiTro || 'HR').trim().toUpperCase(),
    status: item.trangThai ? 'active' : 'inactive',
  }
}

async function loadAccounts() {
  loading.value = true
  fetchError.value = ''
  try {
    const res = await fetch('/api/users', { credentials: 'include' })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    const data = await res.json()
    accounts.value = Array.isArray(data)
      ? data.map(mapAccount).filter((a) => a.role !== 'ADMIN')
      : []
  } catch (err) {
    fetchError.value = err.message || 'Không thể tải danh sách tài khoản'
    accounts.value = []
  } finally {
    loading.value = false
  }
}

function setSaving(id, on) {
  const next = new Set(savingIds.value)
  if (on) next.add(id)
  else next.delete(id)
  savingIds.value = next
}

async function updateAccount(row, patch) {
  setSaving(row.id, true)
  fetchError.value = ''
  try {
    const res = await fetch(`/api/users/${encodeURIComponent(row.id)}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(patch),
    })
    if (res.status === 401) {
      clearAuthUser()
      router.replace('/login')
      return
    }
    const data = await res.json().catch(() => ({}))
    if (!res.ok) throw new Error(data.message || `HTTP ${res.status}`)

    const idx = accounts.value.findIndex((a) => a.id === row.id)
    if (idx >= 0) {
      accounts.value[idx] = mapAccount(data)
    }
  } catch (err) {
    fetchError.value = err.message || 'Cập nhật tài khoản thất bại'
  } finally {
    setSaving(row.id, false)
  }
}

async function handleRoleChange(row, event) {
  const newRole = event.target.value
  if (!newRole || newRole === row.role) return
  const ok = await confirmDialog({
    title: 'Xác nhận đổi vai trò',
    message: `Bạn có chắc muốn đổi vai trò của "${row.fullName}" (#${row.code}) từ ${row.role} sang ${newRole}?`,
    confirmText: 'Xác nhận',
    variant: 'warning',
  })
  if (!ok) {
    event.target.value = row.role
    return
  }
  updateAccount(row, { maVaiTro: newRole })
}

async function handleToggleStatus(row) {
  const nextActive = row.status !== 'active'
  const nextLabel = nextActive ? 'Hoạt động' : 'Đã nghỉ'
  const ok = await confirmDialog({
    title: 'Xác nhận đổi trạng thái tài khoản',
    message: `Bạn có chắc muốn chuyển trạng thái tài khoản "${row.fullName}" (#${row.code}) sang "${nextLabel}"?`,
    confirmText: 'Xác nhận',
    variant: 'warning',
  })
  if (!ok) return
  updateAccount(row, { trangThai: nextActive })
}

onMounted(loadAccounts)

const norm = (s) => String(s ?? '').toLowerCase()
const filtered = computed(() => {
  const f = applied.value
  const q = norm(f.search)
  return accounts.value.filter((a) => {
    if (q && ![a.code, a.fullName, a.username, a.phone].some((v) => norm(v).includes(q))) return false
    if (f.role && a.role !== f.role) return false
    if (f.status && a.status !== f.status) return false
    return true
  })
})

const activeCount = computed(() => Object.values(applied.value).filter(Boolean).length)

function apply() { applied.value = { ...draft } }
function clear() { Object.assign(draft, empty()); apply() }

const columns = [
  { key: 'code', label: 'Mã NV', sortable: true, nowrap: true },
  { key: 'fullName', label: 'Họ tên', sortable: true, nowrap: true },
  { key: 'username', label: 'Tên đăng nhập', sortable: true, nowrap: true },
  { key: 'phone', label: 'Số điện thoại', nowrap: true },
  { key: 'role', label: 'Vai trò', sortable: true, nowrap: true },
  { key: 'status', label: 'Trạng thái', sortable: true, nowrap: true },
]
</script>

<template>
  <div class="gt-page">
    <div class="gt-page-head">
      <div>
        <h1 class="gt-page-title">Quản lý tài khoản</h1>
        <p class="gt-page-sub">{{ filtered.length }} tài khoản · Cài đặt người dùng và phân quyền hệ thống</p>
      </div>
      <div class="d-flex flex-wrap gap-2">
        <button v-if="isAdmin()" type="button" class="btn btn-success btn-sm" @click="openAddAccount">
          <i class="bi bi-person-plus me-1" />Thêm tài khoản
        </button>
      </div>
    </div>

    <FilterPanel :active-count="activeCount" @apply="apply" @clear="clear">
      <div class="col-12 col-md-6 col-xl-6">
        <label class="form-label">Tìm kiếm</label>
        <div class="input-group">
          <span class="input-group-text"><i class="bi bi-search" /></span>
          <input v-model="draft.search" class="form-control" placeholder="Mã NV, họ tên, tên đăng nhập, SĐT..." />
        </div>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Vai trò</label>
        <select v-model="draft.role" class="form-select" :class="{ 'is-empty': !draft.role }">
          <option value="">Tất cả vai trò</option>
          <option v-for="(info, key) in ROLE_META" :key="key" :value="key">{{ info.label }}</option>
        </select>
      </div>
      <div class="col-12 col-md-6 col-xl-3">
        <label class="form-label">Trạng thái</label>
        <select v-model="draft.status" class="form-select" :class="{ 'is-empty': !draft.status }">
          <option value="">Tất cả</option>
          <option v-for="(info, key) in STATUS_META" :key="key" :value="key">{{ info.label }}</option>
        </select>
      </div>
    </FilterPanel>

    <div v-if="fetchError" class="alert alert-danger py-2 px-3 small">
      <i class="bi bi-exclamation-triangle me-1" />Lỗi tải danh sách tài khoản: {{ fetchError }}
    </div>

    <DataTableCard
      :rows="filtered"
      :columns="columns"
      :loading="loading"
      :clickable="true"
      entity="tài khoản"
      empty-text="Chưa có tài khoản."
      :default-sort="{ key: 'role', order: 'desc' }"
      @row-click="openEditAccount"
      @edit="openEditAccount"
      @delete="handleDeleteAccount"
    >
      <template #cell-code="{ row }">
        <span class="text-muted font-monospace small">#{{ row.code }}</span>
      </template>
      <template #cell-fullName="{ row }">
        <span class="fw-semibold">{{ row.fullName }}</span>
      </template>
      <template #cell-role="{ row }">
        <select
          class="form-select form-select-sm gt-role-select"
          :value="row.role"
          :disabled="savingIds.has(row.id)"
          @click.stop
          @change="handleRoleChange(row, $event)"
        >
          <option v-for="(info, key) in ROLE_META" :key="key" :value="key">{{ info.label }}</option>
        </select>
      </template>
      <template #cell-status="{ row }">
        <button
          type="button"
          class="badge gt-status gt-status-toggle-btn"
          :class="`gt-status-${(STATUS_META[row.status] || { tone: 'secondary' }).tone}`"
          :disabled="savingIds.has(row.id)"
          title="Bấm để chuyển trạng thái"
          @click.stop="handleToggleStatus(row)"
        >
          <span v-if="savingIds.has(row.id)" class="spinner-border spinner-border-sm me-1" />
          {{ (STATUS_META[row.status] || { label: '—' }).label }}
        </button>
      </template>
    </DataTableCard>

    <EditAccountModal
      :open="showEditModal"
      :account="editingAccount"
      @close="showEditModal = false"
      @saved="handleAccountSaved"
    />
  </div>
</template>

<style scoped>
.gt-role-select {
  min-width: 110px;
  width: auto;
  font-weight: 600;
}

.gt-status-toggle-btn {
  border: none;
  cursor: pointer;
  transition: opacity 0.15s ease, transform 0.12s ease;
}

.gt-status-toggle-btn:hover:not(:disabled) {
  opacity: 0.85;
  transform: translateY(-1px);
}

.gt-status-toggle-btn:disabled {
  opacity: 0.6;
  cursor: wait;
}
</style>
