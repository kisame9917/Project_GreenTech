<script setup>
import { reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { authUser, clearAuthUser, setAuthUser } from '../utils/auth.js'
import { isValidName, isValidPhone, sanitizeDigits, sanitizeName } from '../utils/validators.js'
import { showToast } from '../utils/toast.js'
import { confirmDialog } from '../utils/confirm.js'

const props = defineProps({
  open: { type: Boolean, default: false },
})

const emit = defineEmits(['close'])
const router = useRouter()

const form = reactive({
  maNhanVien: '',
  hoTen: '',
  tenDangNhap: '',
  soDienThoai: '',
  maVaiTro: '',
  trangThai: true,
  matKhau: '',
})

const fieldErrors = reactive({})
const loading = ref(false)
const submitting = ref(false)
const errorMessage = ref('')

function clearFieldErrors() {
  Object.keys(fieldErrors).forEach((k) => delete fieldErrors[k])
}

function validateField(field) {
  if (field === 'hoTen') {
    if (!form.hoTen.trim()) fieldErrors.hoTen = 'Vui lòng nhập họ và tên.'
    else if (!isValidName(form.hoTen)) fieldErrors.hoTen = 'Họ và tên chỉ được chứa chữ cái và khoảng trắng.'
    else delete fieldErrors.hoTen
  } else if (field === 'soDienThoai') {
    if (form.soDienThoai.trim() && !isValidPhone(form.soDienThoai)) {
      fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
    } else {
      delete fieldErrors.soDienThoai
    }
  }
}

function fillFromUser(u) {
  if (!u) return
  form.maNhanVien = u.maNhanVien || ''
  form.hoTen = u.hoTen || ''
  form.tenDangNhap = u.tenDangNhap || ''
  form.soDienThoai = u.soDienThoai || ''
  form.maVaiTro = u.maVaiTro || 'HR'
  form.trangThai = u.trangThai !== undefined ? Boolean(u.trangThai) : true
  form.matKhau = ''
}

async function fetchProfile() {
  loading.value = true
  errorMessage.value = ''
  try {
    const res = await fetch('/api/users/me', { credentials: 'include' })
    if (res.status === 401) {
      clearAuthUser()
      emit('close')
      router.replace('/login')
      return
    }
    if (!res.ok) {
      const data = await res.json().catch(() => ({}))
      throw new Error(data.message || `Không thể tải hồ sơ cá nhân (HTTP ${res.status})`)
    }
    const data = await res.json()
    fillFromUser(data)
    setAuthUser(data)
  } catch (err) {
    errorMessage.value = err.message || 'Không thể tải thông tin hồ sơ cá nhân.'
  } finally {
    loading.value = false
  }
}

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      clearFieldErrors()
      fillFromUser(authUser.value)
      fetchProfile()
    }
  },
)

async function handleSubmit() {
  errorMessage.value = ''
  clearFieldErrors()

  if (!form.hoTen.trim()) fieldErrors.hoTen = 'Vui lòng nhập họ và tên.'
  if (!form.tenDangNhap.trim()) fieldErrors.tenDangNhap = 'Vui lòng nhập tên đăng nhập.'
  if (form.soDienThoai.trim() && !isValidPhone(form.soDienThoai)) {
    fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
  }

  if (Object.keys(fieldErrors).length > 0) return

  const ok = await confirmDialog({
    title: 'Xác nhận cập nhật hồ sơ',
    message: 'Bạn có chắc muốn lưu các thay đổi cho hồ sơ cá nhân của bạn?',
    confirmText: 'Lưu thay đổi',
    variant: 'success',
  })
  if (!ok) return

  submitting.value = true
  try {
    const payload = {
      hoTen: form.hoTen.trim(),
      tenDangNhap: form.tenDangNhap.trim(),
      soDienThoai: form.soDienThoai.trim() || null,
    }
    if (form.matKhau.trim()) {
      payload.matKhau = form.matKhau.trim()
    }

    const res = await fetch('/api/users/me', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    if (res.status === 401) {
      clearAuthUser()
      emit('close')
      router.replace('/login')
      return
    }

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể cập nhật hồ sơ (HTTP ${res.status})`)
    }

    setAuthUser(data)
    showToast('Cập nhật hồ sơ cá nhân thành công.')
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu hồ sơ cá nhân.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog gt-account-dialog" role="dialog" aria-modal="true" aria-labelledby="profile-modal-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="profile-modal-title" class="h5 fw-bold mb-0">
              Hồ sơ cá nhân
              <span v-if="form.maNhanVien" class="text-success font-monospace fs-6 ms-1">#{{ form.maNhanVien }}</span>
            </h2>
            <p class="small text-muted mb-0">Xem và cập nhật thông tin tài khoản của bạn</p>
          </div>
          <button type="button" class="btn-close" aria-label="Đóng" @click="emit('close')" />
        </div>

        <form class="gt-modal-body" novalidate @submit.prevent="handleSubmit">
          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <fieldset :disabled="loading || submitting">
            <div class="row g-3">
              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                <input
                  :value="form.hoTen"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.hoTen) }"
                  placeholder="Nguyễn Văn A"
                  @input="(e) => { const v = sanitizeName(e.target.value); form.hoTen = v; e.target.value = v; validateField('hoTen') }"
                  @blur="validateField('hoTen')"
                />
                <span v-if="fieldErrors.hoTen" class="gt-field-error">{{ fieldErrors.hoTen }}</span>
              </div>

              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Tên đăng nhập <span class="text-danger">*</span></label>
                <input
                  v-model="form.tenDangNhap"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.tenDangNhap) }"
                  disabled
                  placeholder="nguyenvana"
                  @input="delete fieldErrors.tenDangNhap"
                />
                <span v-if="fieldErrors.tenDangNhap" class="gt-field-error">{{ fieldErrors.tenDangNhap }}</span>
              </div>

              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Số điện thoại</label>
                <input
                  :value="form.soDienThoai"
                  type="text"
                  inputmode="numeric"
                  maxlength="10"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.soDienThoai) }"
                  placeholder="09xxxxxxxx"
                  @input="(e) => { const v = sanitizeDigits(e.target.value, 10); form.soDienThoai = v; e.target.value = v; validateField('soDienThoai') }"
                  @blur="validateField('soDienThoai')"
                />
                <span v-if="fieldErrors.soDienThoai" class="gt-field-error">{{ fieldErrors.soDienThoai }}</span>
              </div>

              <div class="col-12 col-md-3">
                <label class="form-label small fw-semibold">Vai trò</label>
                <input :value="form.maVaiTro" type="text" class="form-control form-control-sm" disabled />
              </div>

              <div class="col-12 col-md-3">
                <label class="form-label small fw-semibold">Trạng thái</label>
                <input :value="form.trangThai ? 'Hoạt động' : 'Đã nghỉ'" type="text" class="form-control form-control-sm" disabled />
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Mật khẩu mới</label>
                <input
                  v-model="form.matKhau"
                  type="password"
                  class="form-control form-control-sm"
                  placeholder="Để trống nếu không muốn đổi mật khẩu"
                  autocomplete="new-password"
                />
              </div>
            </div>
          </fieldset>

          <div class="gt-modal-footer">
            <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="submitting" @click="emit('close')">
              Hủy
            </button>
            <button type="submit" class="btn btn-success btn-sm px-3" :disabled="loading || submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-1" />
              Lưu thay đổi
            </button>
          </div>
        </form>
      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.gt-modal-backdrop {
  position: fixed;
  inset: 0;
  z-index: 1050;
  background: rgba(15, 23, 42, 0.48);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}

.gt-account-dialog {
  width: 100%;
  max-width: 620px;
  max-height: 92vh;
  background: #fff;
  border-radius: 0.75rem;
  box-shadow: 0 20px 50px rgba(15, 23, 42, 0.22);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.gt-modal-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 1rem;
  padding: 1rem 1.25rem;
  border-bottom: 1px solid #e2e8f0;
}

.gt-modal-body {
  padding: 1.25rem;
  overflow-y: auto;
}

.gt-modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
  margin-top: 1.25rem;
  padding-top: 1rem;
  border-top: 1px solid #e2e8f0;
}
</style>
