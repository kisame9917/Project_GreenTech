<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { confirmDialog } from '../../utils/confirm.js'
import { isAdminOrLeader } from '../../utils/auth.js'

const props = defineProps({
  open: { type: Boolean, default: false },
  factory: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.factory?.maNhaMay))
const isReadOnly = computed(() => isEdit.value && !isAdminOrLeader())

const emptyForm = () => ({
  tenNhaMay: '',
  khuCongNghiep: '',
  tinhThanhPho: '',
  nganhNgheSanXuat: '',
  diaChiChiTiet: '',
  trangThaiHopTac: true,
})

const form = reactive(emptyForm())
const fieldErrors = reactive({})
const submitting = ref(false)
const errorMessage = ref('')

function clearFieldErrors() {
  Object.keys(fieldErrors).forEach((k) => delete fieldErrors[k])
}

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      errorMessage.value = ''
      clearFieldErrors()
      if (props.factory) {
        Object.assign(form, {
          tenNhaMay: props.factory.tenNhaMay || '',
          khuCongNghiep: props.factory.khuCongNghiep || '',
          tinhThanhPho: props.factory.tinhThanhPho || '',
          nganhNgheSanXuat: props.factory.nganhNgheSanXuat || '',
          diaChiChiTiet: props.factory.diaChiChiTiet || '',
          trangThaiHopTac: props.factory.trangThaiHopTac ?? true,
        })
      } else {
        Object.assign(form, emptyForm())
      }
    }
  },
)

async function handleSubmit() {
  if (isReadOnly.value) return
  errorMessage.value = ''
  clearFieldErrors()

  if (!form.tenNhaMay.trim()) fieldErrors.tenNhaMay = 'Vui lòng nhập tên nhà máy.'
  if (!isEdit.value && !form.khuCongNghiep.trim()) fieldErrors.khuCongNghiep = 'Vui lòng nhập khu công nghiệp.'
  if (!form.tinhThanhPho.trim()) fieldErrors.tinhThanhPho = 'Vui lòng nhập tỉnh / thành phố.'
  if (!isEdit.value && !form.nganhNgheSanXuat.trim()) fieldErrors.nganhNgheSanXuat = 'Vui lòng nhập ngành nghề sản xuất.'
  if (!isEdit.value && !form.diaChiChiTiet.trim()) fieldErrors.diaChiChiTiet = 'Vui lòng nhập địa chỉ chi tiết.'

  if (Object.keys(fieldErrors).length > 0) return

  const ok = await confirmDialog({
    title: isEdit.value ? 'Xác nhận cập nhật nhà máy' : 'Xác nhận thêm nhà máy',
    message: isEdit.value
      ? `Bạn có chắc muốn lưu thay đổi cho nhà máy "${form.tenNhaMay.trim()}"?`
      : `Bạn có chắc muốn thêm nhà máy mới "${form.tenNhaMay.trim()}"?`,
    confirmText: isEdit.value ? 'Lưu thay đổi' : 'Thêm mới',
    variant: 'success',
  })
  if (!ok) return

  submitting.value = true
  try {
    const payload = {
      tenNhaMay: form.tenNhaMay.trim(),
      khuCongNghiep: form.khuCongNghiep.trim() || null,
      tinhThanhPho: form.tinhThanhPho.trim(),
      nganhNgheSanXuat: form.nganhNgheSanXuat.trim() || null,
      diaChiChiTiet: form.diaChiChiTiet.trim() || null,
      trangThaiHopTac: form.trangThaiHopTac,
    }

    const url = isEdit.value
      ? `/api/nha-may/${encodeURIComponent(props.factory.maNhaMay)}`
      : '/api/nha-may'
    const res = await fetch(url, {
      method: isEdit.value ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể lưu nhà máy (HTTP ${res.status})`)
    }

    emit('saved', data)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu nhà máy.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="add-factory-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="add-factory-title" class="h5 fw-bold mb-0">
              {{ isEdit ? (isReadOnly ? 'Chi tiết nhà máy' : 'Sửa thông tin nhà máy') : 'Thêm nhà máy mới' }}
              <span v-if="isEdit" class="text-success font-monospace fs-6 ms-1">#{{ factory.maNhaMay }}</span>
            </h2>
            <p class="small text-muted mb-0">
              {{ isEdit ? 'Cập nhật thông tin doanh nghiệp / nhà máy đối tác' : 'Nhập thông tin doanh nghiệp / nhà máy đối tác' }}
            </p>
          </div>
          <button type="button" class="btn-close" aria-label="Đóng" @click="emit('close')" />
        </div>

        <form class="gt-modal-body" novalidate @submit.prevent="handleSubmit">
          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <fieldset :disabled="isReadOnly || submitting">
            <div class="row g-3">
              <div class="col-12">
                <label class="form-label small fw-semibold">Tên nhà máy <span class="text-danger">*</span></label>
                <input
                  v-model="form.tenNhaMay"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.tenNhaMay) }"
                  placeholder="VD: Công ty TNHH Điện tử ABC..."
                  @input="delete fieldErrors.tenNhaMay"
                />
                <span v-if="fieldErrors.tenNhaMay" class="gt-field-error">{{ fieldErrors.tenNhaMay }}</span>
              </div>

              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Khu công nghiệp <span v-if="!isEdit" class="text-danger">*</span></label>
                <input
                  v-model="form.khuCongNghiep"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.khuCongNghiep) }"
                  placeholder="VD: KCN Quế Võ, KCN VSIP..."
                  @input="delete fieldErrors.khuCongNghiep"
                />
                <span v-if="fieldErrors.khuCongNghiep" class="gt-field-error">{{ fieldErrors.khuCongNghiep }}</span>
              </div>

              <div class="col-12 col-md-6">
                <label class="form-label small fw-semibold">Tỉnh / Thành phố <span class="text-danger">*</span></label>
                <input
                  v-model="form.tinhThanhPho"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.tinhThanhPho) }"
                  placeholder="VD: Bắc Ninh, Hải Phòng..."
                  @input="delete fieldErrors.tinhThanhPho"
                />
                <span v-if="fieldErrors.tinhThanhPho" class="gt-field-error">{{ fieldErrors.tinhThanhPho }}</span>
              </div>

              <div class="col-12 col-md-8">
                <label class="form-label small fw-semibold">Ngành nghề sản xuất <span v-if="!isEdit" class="text-danger">*</span></label>
                <input
                  v-model="form.nganhNgheSanXuat"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.nganhNgheSanXuat) }"
                  placeholder="VD: Linh kiện điện tử, Cơ khí..."
                  @input="delete fieldErrors.nganhNgheSanXuat"
                />
                <span v-if="fieldErrors.nganhNgheSanXuat" class="gt-field-error">{{ fieldErrors.nganhNgheSanXuat }}</span>
              </div>

              <div class="col-12 col-md-4">
                <label class="form-label small fw-semibold">Trạng thái hợp tác</label>
                <select v-model="form.trangThaiHopTac" class="form-select form-select-sm">
                  <option :value="true">Hoạt động</option>
                  <option :value="false">Ngừng</option>
                </select>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Địa chỉ chi tiết <span v-if="!isEdit" class="text-danger">*</span></label>
                <input
                  v-model="form.diaChiChiTiet"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.diaChiChiTiet) }"
                  placeholder="Số nhà, đường, lô, khu công nghiệp..."
                  @input="delete fieldErrors.diaChiChiTiet"
                />
                <span v-if="fieldErrors.diaChiChiTiet" class="gt-field-error">{{ fieldErrors.diaChiChiTiet }}</span>
              </div>
            </div>
          </fieldset>

          <div class="gt-modal-footer mt-4">
            <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="submitting" @click="emit('close')">
              {{ isReadOnly ? 'Đóng' : 'Hủy' }}
            </button>
            <button v-if="!isReadOnly" type="submit" class="btn btn-success btn-sm px-4" :disabled="submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-1" />
              {{ submitting ? 'Đang lưu...' : (isEdit ? 'Lưu thay đổi' : 'Lưu nhà máy') }}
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
  background: rgba(15, 23, 42, 0.5);
  backdrop-filter: blur(2px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}

.gt-modal-dialog {
  width: 100%;
  max-width: 640px;
  max-height: 92vh;
  background: #fff;
  border-radius: 14px;
  box-shadow: 0 20px 50px rgba(15, 23, 42, 0.2);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.gt-modal-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 1rem;
  padding: 1.1rem 1.4rem;
  border-bottom: 1px solid #e5e7eb;
}

.gt-modal-body {
  padding: 1.25rem 1.4rem;
  overflow-y: auto;
}

.gt-modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 0.6rem;
  padding-top: 1rem;
  border-top: 1px solid #e5e7eb;
}
</style>
