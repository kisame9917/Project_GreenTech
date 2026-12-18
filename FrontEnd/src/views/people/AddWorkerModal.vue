<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { authUser, canEditOwned, isAdmin, isHr, isLeader } from '../../utils/auth.js'
import { isValidCccd, isValidPhone } from '../../utils/validators.js'
import { showToast } from '../../utils/toast.js'
import CccdScannerModal from '../../components/CccdScannerModal.vue'

const props = defineProps({
  open: { type: Boolean, default: false },
  worker: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.worker?.maHoSo))
const isReadOnly = computed(() => isEdit.value && !canEditOwned(props.worker?.maNhanVien))

const HOC_VAN_OPTIONS = ['THCS', 'THPT', 'Cao đẳng', 'Đại học']

const TRANG_THAI_OPTIONS = [
  'Sẵn sàng đi làm',
  'Đang làm việc',
  'PV trượt',
  'Tạm nghỉ',
  'Đã nghỉ việc',
]

const emptyForm = () => ({
  hoTen: '',
  ngaySinh: '',
  gioiTinh: true,
  soCccd: '',
  soDienThoai: '',
  hocVan: '',
  diaChiCccd: '',
  ktx: true,
  trangThai: 'Sẵn sàng đi làm',
  maDuAn: '',
  maNhanVien: '',
})

const form = reactive(emptyForm())
const projects = ref([])
const activeHrs = ref([])
const submitting = ref(false)
const errorMessage = ref('')
const showCccdScanner = ref(false)
const scanSuccessMessage = ref('')

function handleCccdScanned(data) {
  form.soCccd = data.soCccd
  form.hoTen = data.hoTen
  form.ngaySinh = data.ngaySinh
  form.gioiTinh = data.gioiTinh
  if (data.diaChiCccd) {
    form.diaChiCccd = data.diaChiCccd
  }
  errorMessage.value = ''
  scanSuccessMessage.value = 'Đã quét CCCD và tự động điền thông tin thành công.'
}

const canAssignHr = () => isAdmin() || isLeader()

async function loadOptions() {
  try {
    const reqs = [fetch('/api/du-an-cong-nhan', { credentials: 'include' })]
    if (canAssignHr()) {
      reqs.push(fetch('/api/users/active-hr', { credentials: 'include' }))
    }
    const [projRes, hrRes] = await Promise.all(reqs)
    if (projRes?.ok) {
      const list = await projRes.json()
      projects.value = isHr() && Array.isArray(list) ? list.filter((p) => p.trangThai !== false) : list
    }
    if (hrRes?.ok) {
      activeHrs.value = await hrRes.json()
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
      scanSuccessMessage.value = ''
      showCccdScanner.value = false
      if (props.worker) {
        Object.assign(form, {
          hoTen: props.worker.hoTen || '',
          ngaySinh: props.worker.ngaySinh ? String(props.worker.ngaySinh).slice(0, 10) : '',
          gioiTinh: props.worker.gioiTinh ?? true,
          soCccd: props.worker.soCccd || '',
          soDienThoai: props.worker.soDienThoai || '',
          hocVan: props.worker.hocVan || '',
          diaChiCccd: props.worker.diaChiCccd || '',
          ktx: props.worker.ktx ?? true,
          trangThai: props.worker.trangThai || 'Sẵn sàng đi làm',
          maDuAn: props.worker.maDuAn || '',
          maNhanVien: props.worker.maNhanVien || '',
        })
      } else {
        Object.assign(form, emptyForm())
      }
      loadOptions()
    }
  },
)

async function handleSubmit() {
  if (isReadOnly.value) return
  errorMessage.value = ''
  if (!form.hoTen.trim() || !form.ngaySinh || !form.soCccd.trim() || !form.soDienThoai.trim()) {
    errorMessage.value = 'Vui lòng nhập đầy đủ Họ tên, Ngày sinh, Số CCCD và Số điện thoại.'
    return
  }
  if (!isValidCccd(form.soCccd)) {
    errorMessage.value = 'Số CCCD phải gồm đúng 12 chữ số.'
    return
  }
  if (!isValidPhone(form.soDienThoai)) {
    errorMessage.value = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
    return
  }

  submitting.value = true
  try {
    const payload = {
      hoTen: form.hoTen.trim(),
      ngaySinh: form.ngaySinh,
      gioiTinh: form.gioiTinh,
      soCccd: form.soCccd.trim(),
      soDienThoai: form.soDienThoai.trim(),
      hocVan: form.hocVan || null,
      diaChiCccd: form.diaChiCccd.trim() || null,
      ktx: form.ktx,
      trangThai: form.trangThai,
      duAnCongNhan: form.maDuAn ? { maDuAn: form.maDuAn } : null,
      nhanVien: form.maNhanVien ? { maNhanVien: form.maNhanVien } : null,
    }

    const url = isEdit.value
      ? `/api/cong-nhan/${encodeURIComponent(props.worker.maHoSo)}`
      : '/api/cong-nhan'
    const res = await fetch(url, {
      method: isEdit.value ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể lưu công nhân (HTTP ${res.status})`)
    }

    showToast(isEdit.value ? 'Cập nhật công nhân thành công.' : 'Thêm công nhân mới thành công.')
    emit('saved', data)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu công nhân.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="add-worker-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="add-worker-title" class="h5 fw-bold mb-0">
              {{ isEdit ? (isReadOnly ? 'Chi tiết công nhân' : 'Sửa thông tin công nhân') : 'Đăng ký công nhân mới' }}
              <span v-if="isEdit" class="text-success font-monospace fs-6 ms-1">#{{ worker.maHoSo }}</span>
            </h2>
            <p class="small text-muted mb-0">
              {{ isEdit ? 'Cập nhật thông tin hồ sơ lao động phổ thông' : 'Nhập đầy đủ thông tin hồ sơ lao động phổ thông' }}
            </p>
          </div>
          <div class="d-flex align-items-center gap-2">
            <button
              v-if="!isEdit"
              type="button"
              class="btn btn-outline-success btn-sm text-nowrap"
              @click="showCccdScanner = true"
            >
              <i class="bi bi-qr-code-scan me-1" />Quét CCCD
            </button>
            <button type="button" class="btn-close" aria-label="Đóng" @click="emit('close')" />
          </div>
        </div>

        <form class="gt-modal-body" @submit.prevent="handleSubmit">
          <div v-if="scanSuccessMessage" class="alert alert-success py-2 px-3 small mb-3 d-flex align-items-center justify-content-between">
            <span><i class="bi bi-check-circle me-1" />{{ scanSuccessMessage }}</span>
            <button type="button" class="btn-close btn-sm" aria-label="Đóng thông báo" @click="scanSuccessMessage = ''" />
          </div>

          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <fieldset :disabled="isReadOnly || submitting">
          <div class="row g-3">
            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Họ và tên <span class="text-danger">*</span></label>
              <input v-model="form.hoTen" type="text" class="form-control form-control-sm" placeholder="Nguyễn Văn A" required />
            </div>

            <div class="col-12 col-md-3">
              <label class="form-label small fw-semibold">Ngày sinh <span class="text-danger">*</span></label>
              <input v-model="form.ngaySinh" type="date" class="form-control form-control-sm" required />
            </div>

            <div class="col-12 col-md-3">
              <label class="form-label small fw-semibold">Giới tính <span class="text-danger">*</span></label>
              <select v-model="form.gioiTinh" class="form-select form-select-sm">
                <option :value="true">Nam</option>
                <option :value="false">Nữ</option>
              </select>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Số CCCD <span class="text-danger">*</span></label>
              <input v-model="form.soCccd" type="text" class="form-control form-control-sm" placeholder="024098001234" required />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
              <input v-model="form.soDienThoai" type="text" class="form-control form-control-sm" placeholder="038xxxxxxx" required />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Học vấn <span v-if="!isEdit" class="text-danger">*</span></label>
              <select v-model="form.hocVan" class="form-select form-select-sm" :required="!isEdit">
                <option value="">-- Chọn học vấn --</option>
                <option v-for="hv in HOC_VAN_OPTIONS" :key="hv" :value="hv">{{ hv }}</option>
              </select>
            </div>

            <div class="col-12 col-md-8">
              <label class="form-label small fw-semibold">Địa chỉ theo CCCD <span v-if="!isEdit" class="text-danger">*</span></label>
              <input v-model="form.diaChiCccd" type="text" class="form-control form-control-sm" placeholder="Xã/Phường, Huyện/Quận, Tỉnh/Thành phố" :required="!isEdit" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Ký túc xá (KTX)</label>
              <select v-model="form.ktx" class="form-select form-select-sm">
                <option :value="true">Có</option>
                <option :value="false">Không</option>
              </select>
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Trạng thái</label>
              <select v-model="form.trangThai" class="form-select form-select-sm">
                <option v-for="st in TRANG_THAI_OPTIONS" :key="st" :value="st">{{ st }}</option>
              </select>
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Dự án công nhân <span v-if="!isEdit" class="text-danger">*</span></label>
              <select v-model="form.maDuAn" class="form-select form-select-sm" :required="!isEdit">
                <option value="">-- Chưa chọn dự án --</option>
                <option v-for="p in projects" :key="p.maDuAn" :value="p.maDuAn">
                  {{ p.maDuAn }} - {{ p.tenDuAn }}
                </option>
              </select>
            </div>

            <div v-if="canAssignHr()" class="col-12">
              <label class="form-label small fw-semibold">Nhân viên phụ trách</label>
              <select v-model="form.maNhanVien" class="form-select form-select-sm">
                <option value="">Cá nhân ({{ authUser?.hoTen || authUser?.tenDangNhap }})</option>
                <option v-for="hr in activeHrs" :key="hr.maNhanVien" :value="hr.maNhanVien">
                  {{ hr.maNhanVien }} - {{ hr.hoTen }} (HR)
                </option>
              </select>
            </div>
          </div>
          </fieldset>

          <div class="gt-modal-footer mt-4">
            <button type="button" class="btn btn-outline-secondary btn-sm" :disabled="submitting" @click="emit('close')">
              {{ isReadOnly ? 'Đóng' : 'Hủy' }}
            </button>
            <button v-if="!isReadOnly" type="submit" class="btn btn-success btn-sm px-4" :disabled="submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-1" />
              {{ submitting ? 'Đang lưu...' : (isEdit ? 'Lưu thay đổi' : 'Lưu công nhân') }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <CccdScannerModal
      :open="showCccdScanner"
      @close="showCccdScanner = false"
      @scanned="handleCccdScanned"
    />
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
  max-width: 740px;
  max-height: 92vh;
  background: #ffffff;
  border-radius: 16px;
  box-shadow: 0 24px 56px -16px rgba(15, 23, 42, 0.3);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.gt-modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 1.15rem 1.5rem;
  border-bottom: 1px solid #e2e8f0;
  background: #f0fdf4;
}

.gt-modal-body {
  padding: 1.25rem 1.5rem;
  overflow-y: auto;
}

.gt-modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
  padding-top: 1rem;
  border-top: 1px solid #e2e8f0;
}
</style>
