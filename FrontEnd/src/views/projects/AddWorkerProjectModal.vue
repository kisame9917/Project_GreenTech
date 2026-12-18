<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { isAdmin } from '../../utils/auth.js'

const props = defineProps({
  open: { type: Boolean, default: false },
  project: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.project?.maDuAn))
const isReadOnly = computed(() => isEdit.value && !isAdmin())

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
const factories = ref([])
const submitting = ref(false)
const errorMessage = ref('')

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
  if (!form.maNhaMay || !form.tenDuAn.trim()) {
    errorMessage.value = 'Vui lòng chọn Nhà máy và nhập Tên dự án.'
    return
  }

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

        <form class="gt-modal-body" @submit.prevent="handleSubmit">
          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <fieldset :disabled="isReadOnly || submitting">
            <div class="row g-3">
              <div class="col-12">
                <label class="form-label small fw-semibold">Nhà máy <span class="text-danger">*</span></label>
                <select v-model="form.maNhaMay" class="form-select form-select-sm" required>
                  <option value="">-- Chọn nhà máy --</option>
                  <option v-for="nm in factories" :key="nm.maNhaMay" :value="nm.maNhaMay">
                    {{ nm.maNhaMay }} - {{ nm.tenNhaMay }}
                  </option>
                </select>
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Tên dự án <span class="text-danger">*</span></label>
                <input
                  v-model="form.tenDuAn"
                  type="text"
                  class="form-control form-control-sm"
                  placeholder="VD: Tuyển công nhân lắp ráp linh kiện..."
                  required
                />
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
                  placeholder="Tên / SĐT người phụ trách"
                  :required="!isEdit"
                />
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
                  placeholder="Mô tả chi tiết ca làm, mức lương, quyền lợi..."
                  :required="!isEdit"
                />
              </div>

              <div class="col-12">
                <label class="form-label small fw-semibold">Yêu cầu công nhân <span v-if="!isEdit" class="text-danger">*</span></label>
                <textarea
                  v-model="form.yeuCau"
                  rows="3"
                  class="form-control form-control-sm"
                  placeholder="Độ tuổi, sức khỏe, hồ sơ..."
                  :required="!isEdit"
                />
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
