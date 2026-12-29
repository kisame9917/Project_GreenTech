<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { isValidName, isValidPhone, sanitizeDigits, sanitizeName } from '../../utils/validators.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'

const props = defineProps({
  open: { type: Boolean, default: false },
  account: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.account?.id))

const ROLE_OPTIONS = [
  { value: 'LEADER', label: 'LEADER' },
  { value: 'HR', label: 'HR' },
]

const emptyForm = () => ({
  hoTen: '',
  tenDangNhap: '',
  soDienThoai: '',
  maVaiTro: 'HR',
  trangThai: true,
  matKhau: '',
})

const form = reactive(emptyForm())
const fieldErrors = reactive({})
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
    if (!isEdit.value && !form.soDienThoai.trim()) fieldErrors.soDienThoai = 'Vui lòng nhập số điện thoại.'
    else if (form.soDienThoai.trim() && !isValidPhone(form.soDienThoai)) fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
    else delete fieldErrors.soDienThoai
  }
}

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      errorMessage.value = ''
      clearFieldErrors()
      if (props.account) {
        Object.assign(form, {
          hoTen: props.account.fullName || '',
          tenDangNhap: props.account.username || '',
          soDienThoai: props.account.phone === '—' ? '' : (props.account.phone || ''),
          maVaiTro: props.account.role || 'HR',
          trangThai: props.account.status === 'active',
          matKhau: '',
        })
      } else {
        Object.assign(form, emptyForm())
      }
    }
  },
)

async function handleSubmit() {
  errorMessage.value = ''
  clearFieldErrors()

  if (!form.hoTen.trim()) fieldErrors.hoTen = 'Vui lòng nhập họ và tên.'
  if (!form.tenDangNhap.trim()) fieldErrors.tenDangNhap = 'Vui lòng nhập tên đăng nhập.'
  if (!isEdit.value && !form.soDienThoai.trim()) {
    fieldErrors.soDienThoai = 'Vui lòng nhập số điện thoại.'
  } else if (form.soDienThoai.trim() && !isValidPhone(form.soDienThoai)) {
    fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
  }
  if (!isEdit.value && !form.matKhau.trim()) {
    fieldErrors.matKhau = 'Vui lòng nhập mật khẩu cho tài khoản mới.'
  }

  if (Object.keys(fieldErrors).length > 0) return

  const ok = await confirmDialog({
    title: isEdit.value ? 'Xác nhận cập nhật nhân viên' : 'Xác nhận tạo tài khoản',
    message: isEdit.value
      ? `Bạn có chắc muốn lưu thay đổi cho tài khoản "${form.hoTen.trim()}"?`
      : `Bạn có chắc muốn tạo tài khoản mới cho "${form.hoTen.trim()}" (${form.tenDangNhap.trim()})?`,
    confirmText: isEdit.value ? 'Lưu thay đổi' : 'Tạo tài khoản',
    variant: 'success',
  })
  if (!ok) return

  submitting.value = true
  try {
    const payload = {
      hoTen: form.hoTen.trim(),
      tenDangNhap: form.tenDangNhap.trim(),
      soDienThoai: form.soDienThoai.trim() || null,
      maVaiTro: form.maVaiTro,
      trangThai: Boolean(form.trangThai),
    }
    if (form.matKhau.trim()) {
      payload.matKhau = form.matKhau.trim()
    }

    const url = isEdit.value
      ? `/api/users/${encodeURIComponent(props.account.id)}`
      : '/api/users'

    const res = await fetch(url, {
      method: isEdit.value ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể ${isEdit.value ? 'cập nhật' : 'tạo'} tài khoản (HTTP ${res.status})`)
    }

    showToast(isEdit.value ? 'Cập nhật nhân viên thành công.' : 'Tạo tài khoản mới thành công.')
    emit('saved', data)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu tài khoản.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog gt-account-dialog" role="dialog" aria-modal="true" aria-labelledby="edit-account-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="edit-account-title" class="h5 fw-bold mb-0">
              {{ isEdit ? 'Sửa thông tin nhân viên' : 'Thêm tài khoản mới' }}
              <span v-if="isEdit && account?.code" class="text-success font-monospace fs-6 ms-1">#{{ account.code }}</span>
            </h2>
            <p class="small text-muted mb-0">
              {{ isEdit ? 'Cập nhật thông tin tài khoản và phân quyền nhân viên' : 'Tạo tài khoản mới cho nhân viên (LEADER / HR)' }}
            </p>
          </div>
          <button type="button" class="btn-close" aria-label="Đóng" @click="emit('close')" />
        </div>

        <form class="gt-modal-body" novalidate @submit.prevent="handleSubmit">
          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <fieldset :disabled="submitting">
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
                  :disabled="isEdit"
                  placeholder="nguyenvana"
                  @input="delete fieldErrors.tenDangNhap"
                />
                <span v-if="fieldErrors.tenDangNhap" class="gt-field-error">{{ fieldErrors.tenDangNhap }}</span>
              </div>

              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Số điện thoại <span v-if="!isEdit" class="text-danger">*</span></label>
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
                <select v-model="form.maVaiTro" class="form-select form-select-sm">
                  <option v-for="r in ROLE_OPTIONS" :key="r.value" :value="r.value">{{ r.label }}</option>
                </select>
              </div>

              <div class="col-12 col-md-3">
                <label class="form-label small fw-semibold">Trạng thái</label>
                <select v-model="form.trangThai" class="form-select form-select-sm">
                  <option :value="true">Hoạt động</option>
                  <option :value="false">Đã nghỉ</option>
                </select>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">
                  {{ isEdit ? 'Mật khẩu mới' : 'Mật khẩu' }}
                  <span v-if="!isEdit" class="text-danger">*</span>
                </label>
                <input
                  v-model="form.matKhau"
                  type="password"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.matKhau) }"
                  :placeholder="isEdit ? 'Để trống nếu không muốn đổi mật khẩu' : 'Nhập mật khẩu đăng nhập'"
                  autocomplete="new-password"
                  @input="delete fieldErrors.matKhau"
                />
                <span v-if="fieldErrors.matKhau" class="gt-field-error">{{ fieldErrors.matKhau }}</span>
              </div>
            </div>
          </fieldset>

          <div class="gt-modal-footer">
            <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="submitting" @click="emit('close')">
              Hủy
            </button>
            <button type="submit" class="btn btn-success btn-sm px-3" :disabled="submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-1" />
              {{ isEdit ? 'Lưu thay đổi' : 'Tạo tài khoản' }}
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
