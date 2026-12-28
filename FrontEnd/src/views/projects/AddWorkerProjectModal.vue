<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { confirmDialog } from '../../utils/confirm.js'
import { isAdminOrLeader } from '../../utils/auth.js'

const props = defineProps({
  open: { type: Boolean, default: false },
  project: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.project?.maDuAn))
const isReadOnly = computed(() => isEdit.value && !isAdminOrLeader())

const emptyForm = () => ({
  maNhaMay: '',
  tenDuAn: '',
  hinhThuc: true,
  dauMoiLienHe: '',
  moTa: '',
  yeuCau: '',
  trangThai: true,
})

const form = reactive(emptyForm())
const fieldErrors = reactive({})
const factories = ref([])
const submitting = ref(false)
const errorMessage = ref('')

function clearFieldErrors() {
  Object.keys(fieldErrors).forEach((k) => delete fieldErrors[k])
}

async function loadFactories() {
  try {
    const res = await fetch('/api/nha-may', { credentials: 'include' })
    if (res.ok) {
      factories.value = await res.json()
    }
  } catch {
    // ignore dropdown load errors
  }
}

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      errorMessage.value = ''
      clearFieldErrors()
      if (props.project) {
        Object.assign(form, {
          maNhaMay: props.project.maNhaMay || '',
          tenDuAn: props.project.tenDuAn || '',
          hinhThuc: props.project.hinhThuc ?? true,
          dauMoiLienHe: props.project.dauMoiLienHe || '',
          moTa: props.project.moTa || '',
          yeuCau: props.project.yeuCau || '',
          trangThai: props.project.trangThai ?? true,
        })
      } else {
        Object.assign(form, emptyForm())
      }
      loadFactories()
    }
  },
)

async function handleSubmit() {
  if (isReadOnly.value) return
  errorMessage.value = ''
  clearFieldErrors()

  if (!form.maNhaMay) fieldErrors.maNhaMay = 'Vui lòng chọn nhà máy.'
  if (!form.tenDuAn.trim()) fieldErrors.tenDuAn = 'Vui lòng nhập tên dự án.'
  if (!isEdit.value && !form.dauMoiLienHe.trim()) fieldErrors.dauMoiLienHe = 'Vui lòng nhập đầu mối liên hệ.'
  if (!isEdit.value && !form.moTa.trim()) fieldErrors.moTa = 'Vui lòng nhập mô tả công việc.'
  if (!isEdit.value && !form.yeuCau.trim()) fieldErrors.yeuCau = 'Vui lòng nhập yêu cầu công nhân.'

  if (Object.keys(fieldErrors).length > 0) return

  const ok = await confirmDialog({
    title: isEdit.value ? 'Xác nhận cập nhật dự án' : 'Xác nhận thêm dự án công nhân',
    message: isEdit.value
      ? `Bạn có chắc muốn lưu thay đổi cho dự án "${form.tenDuAn.trim()}"?`
      : `Bạn có chắc muốn thêm dự án mới "${form.tenDuAn.trim()}"?`,
    confirmText: isEdit.value ? 'Lưu thay đổi' : 'Thêm mới',
    variant: 'success',
  })
  if (!ok) return

  submitting.value = true
  try {
    const payload = {
      nhaMay: { maNhaMay: form.maNhaMay },
      tenDuAn: form.tenDuAn.trim(),
      hinhThuc: form.hinhThuc,
      dauMoiLienHe: form.dauMoiLienHe.trim() || null,
      moTa: form.moTa.trim() || null,
      yeuCau: form.yeuCau.trim() || null,
      trangThai: form.trangThai,
    }

    const url = isEdit.value
      ? `/api/du-an-cong-nhan/${encodeURIComponent(props.project.maDuAn)}`
      : '/api/du-an-cong-nhan'
    const res = await fetch(url, {
      method: isEdit.value ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể lưu dự án công nhân (HTTP ${res.status})`)
    }

    emit('saved', data)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu dự án công nhân.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="add-worker-project-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="add-worker-project-title" class="h5 fw-bold mb-0">
              {{ isEdit ? (isReadOnly ? 'Chi tiết dự án công nhân' : 'Sửa thông tin dự án công nhân') : 'Thêm dự án công nhân mới' }}
              <span v-if="isEdit" class="text-success font-monospace fs-6 ms-1">#{{ project.maDuAn }}</span>
            </h2>
            <p class="small text-muted mb-0">
              {{ isEdit ? 'Cập nhật thông tin dự án tuyển dụng lao động phổ thông' : 'Nhập thông tin dự án tuyển dụng lao động phổ thông' }}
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
                <label class="form-label small fw-semibold">Nhà máy <span class="text-danger">*</span></label>
                <select
                  v-model="form.maNhaMay"
                  class="form-select form-select-sm"
                  :class="{ 'is-empty': !form.maNhaMay, 'is-invalid': Boolean(fieldErrors.maNhaMay) }"
                  @change="delete fieldErrors.maNhaMay"
                >
                  <option value="">-- Chọn nhà máy --</option>
                  <option v-for="nm in factories" :key="nm.maNhaMay" :value="nm.maNhaMay">
                    {{ nm.maNhaMay }} - {{ nm.tenNhaMay }}
                  </option>
                </select>
                <span v-if="fieldErrors.maNhaMay" class="gt-field-error">{{ fieldErrors.maNhaMay }}</span>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Tên dự án <span class="text-danger">*</span></label>
                <input
                  v-model="form.tenDuAn"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.tenDuAn) }"
                  placeholder="VD: Tuyển công nhân lắp ráp linh kiện..."
                  @input="delete fieldErrors.tenDuAn"
                />
                <span v-if="fieldErrors.tenDuAn" class="gt-field-error">{{ fieldErrors.tenDuAn }}</span>
              </div>

              <div class="col-12 col-md-4">
                <label class="form-label small fw-semibold">Hình thức</label>
                <select v-model="form.hinhThuc" class="form-select form-select-sm">
                  <option :value="true">Chính thức</option>
                  <option :value="false">Thời vụ</option>
                </select>
              </div>

              <div class="col-12 col-md-4">
                <label class="form-label small fw-semibold">Đầu mối liên hệ <span v-if="!isEdit" class="text-danger">*</span></label>
                <input
                  v-model="form.dauMoiLienHe"
                  type="text"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.dauMoiLienHe) }"
                  placeholder="Tên / SĐT người phụ trách"
                  @input="delete fieldErrors.dauMoiLienHe"
                />
                <span v-if="fieldErrors.dauMoiLienHe" class="gt-field-error">{{ fieldErrors.dauMoiLienHe }}</span>
              </div>

              <div class="col-12 col-md-4">
                <label class="form-label small fw-semibold">Trạng thái</label>
                <select v-model="form.trangThai" class="form-select form-select-sm">
                  <option :value="true">Đang chạy</option>
                  <option :value="false">Đã đóng</option>
                </select>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Mô tả công việc <span v-if="!isEdit" class="text-danger">*</span></label>
                <textarea
                  v-model="form.moTa"
                  rows="3"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.moTa) }"
                  placeholder="Mô tả chi tiết ca làm, mức lương, quyền lợi..."
                  @input="delete fieldErrors.moTa"
                />
                <span v-if="fieldErrors.moTa" class="gt-field-error">{{ fieldErrors.moTa }}</span>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Yêu cầu công nhân <span v-if="!isEdit" class="text-danger">*</span></label>
                <textarea
                  v-model="form.yeuCau"
                  rows="3"
                  class="form-control form-control-sm"
                  :class="{ 'is-invalid': Boolean(fieldErrors.yeuCau) }"
                  placeholder="Độ tuổi, sức khỏe, hồ sơ..."
                  @input="delete fieldErrors.yeuCau"
                />
                <span v-if="fieldErrors.yeuCau" class="gt-field-error">{{ fieldErrors.yeuCau }}</span>
              </div>
            </div>
          </fieldset>

          <div class="gt-modal-footer mt-4">
            <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="submitting" @click="emit('close')">
              {{ isReadOnly ? 'Đóng' : 'Hủy' }}
            </button>
            <button v-if="!isReadOnly" type="submit" class="btn btn-success btn-sm px-4" :disabled="submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-1" />
              {{ submitting ? 'Đang lưu...' : (isEdit ? 'Lưu thay đổi' : 'Lưu dự án') }}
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
  max-width: 680px;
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
