<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { authUser, canEditOwned, isAdmin, isHr, isLeader } from '../../utils/auth.js'
import { isValidCccd, isValidPhone } from '../../utils/validators.js'
import { showToast } from '../../utils/toast.js'
import CccdScannerModal from '../../components/CccdScannerModal.vue'

const props = defineProps({
  open: { type: Boolean, default: false },
  candidate: { type: Object, default: null },
})

const emit = defineEmits(['close', 'saved'])

const isEdit = computed(() => Boolean(props.candidate?.maHoSo))
const isReadOnly = computed(() => isEdit.value && !canEditOwned(props.candidate?.maNhanVien))

const HOC_VAN_OPTIONS = ['THCS', 'THPT', 'Cao đẳng', 'Đại học']

const TRANG_THAI_OPTIONS = [
  'Sẵn sàng nhận việc',
  'Đang làm việc',
  'Tạm nghỉ',
  'PV trượt',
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
  ngoaiNguTrinhDo: '',
  chungChiChuyenMon: '',
  mucLuongMongMuon: '',
  trangThai: 'Sẵn sàng nhận việc',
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

function formatSalary(val) {
  if (val === null || val === undefined || val === '') return ''
  const num = Math.round(Number(val))
  if (Number.isNaN(num)) return ''
  return String(num).replace(/\B(?=(\d{3})+(?!\d))/g, '.')
}

function handleSalaryInput(event) {
  const digits = event.target.value.replace(/\D/g, '')
  form.mucLuongMongMuon = digits ? digits.replace(/\B(?=(\d{3})+(?!\d))/g, '.') : ''
}

async function loadOptions() {
  try {
    const reqs = [fetch('/api/du-an-ung-vien', { credentials: 'include' })]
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
      if (props.candidate) {
        Object.assign(form, {
          hoTen: props.candidate.hoTen || '',
          ngaySinh: props.candidate.ngaySinh ? String(props.candidate.ngaySinh).slice(0, 10) : '',
          gioiTinh: props.candidate.gioiTinh ?? true,
          soCccd: props.candidate.soCccd || '',
          soDienThoai: props.candidate.soDienThoai || '',
          hocVan: props.candidate.hocVan || '',
          diaChiCccd: props.candidate.diaChiCccd || '',
          ktx: props.candidate.ktx ?? true,
          ngoaiNguTrinhDo: props.candidate.ngoaiNguTrinhDo || '',
          chungChiChuyenMon: props.candidate.chungChiChuyenMon || '',
          mucLuongMongMuon: formatSalary(props.candidate.mucLuongMongMuon),
          trangThai: props.candidate.trangThai || 'Sẵn sàng nhận việc',
          maDuAn: props.candidate.maDuAn || '',
          maNhanVien: props.candidate.maNhanVien || '',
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
    const rawSalary = String(form.mucLuongMongMuon || '').replace(/\D/g, '')
    const payload = {
      hoTen: form.hoTen.trim(),
      ngaySinh: form.ngaySinh,
      gioiTinh: form.gioiTinh,
      soCccd: form.soCccd.trim(),
      soDienThoai: form.soDienThoai.trim(),
      hocVan: form.hocVan.trim() || null,
      diaChiCccd: form.diaChiCccd.trim() || null,
      ktx: form.ktx,
      ngoaiNguTrinhDo: form.ngoaiNguTrinhDo.trim() || null,
      chungChiChuyenMon: form.chungChiChuyenMon.trim() || null,
      mucLuongMongMuon: rawSalary ? Number(rawSalary) : null,
      trangThai: form.trangThai,
      duAnUngVien: form.maDuAn ? { maDuAn: form.maDuAn } : null,
      nhanVien: form.maNhanVien ? { maNhanVien: form.maNhanVien } : null,
    }

    const url = isEdit.value
      ? `/api/ung-vien/${encodeURIComponent(props.candidate.maHoSo)}`
      : '/api/ung-vien'
    const res = await fetch(url, {
      method: isEdit.value ? 'PUT' : 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify(payload),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || `Không thể lưu ứng viên (HTTP ${res.status})`)
    }

    showToast(isEdit.value ? 'Cập nhật ứng viên thành công.' : 'Thêm ứng viên mới thành công.')
    emit('saved', data)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Có lỗi xảy ra khi lưu ứng viên.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-modal-backdrop" @click.self="emit('close')">
      <div class="gt-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="add-candidate-title">
        <div class="gt-modal-header">
          <div>
            <h2 id="add-candidate-title" class="h5 fw-bold mb-0">
              {{ isEdit ? (isReadOnly ? 'Chi tiết ứng viên' : 'Sửa thông tin ứng viên') : 'Đăng ký ứng viên mới' }}
              <span v-if="isEdit" class="text-success font-monospace fs-6 ms-1">#{{ candidate.maHoSo }}</span>
            </h2>
            <p class="small text-muted mb-0">
              {{ isEdit ? 'Cập nhật thông tin hồ sơ nhân sự cấp cao' : 'Nhập đầy đủ thông tin hồ sơ nhân sự cấp cao' }}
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
              <input v-model="form.soCccd" type="text" class="form-control form-control-sm" placeholder="001092001234" required />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
              <input v-model="form.soDienThoai" type="text" class="form-control form-control-sm" placeholder="09xxxxxxxx" required />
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
              <input v-model="form.diaChiCccd" type="text" class="form-control form-control-sm" placeholder="Quận/Huyện, Tỉnh/Thành phố" :required="!isEdit" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Ký túc xá (KTX)</label>
              <select v-model="form.ktx" class="form-select form-select-sm">
                <option :value="true">Có</option>
                <option :value="false">Không</option>
              </select>
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Ngoại ngữ &amp; trình độ <span v-if="!isEdit" class="text-danger">*</span></label>
              <input v-model="form.ngoaiNguTrinhDo" type="text" class="form-control form-control-sm" placeholder="VD: Tiếng Anh - TOEIC 750" :required="!isEdit" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Chứng chỉ chuyên môn <span v-if="!isEdit" class="text-danger">*</span></label>
              <input v-model="form.chungChiChuyenMon" type="text" class="form-control form-control-sm" placeholder="VD: PLC Siemens, ISO 9001..." :required="!isEdit" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Mức lương mong muốn (VNĐ) <span v-if="!isEdit" class="text-danger">*</span></label>
              <input
                :value="form.mucLuongMongMuon"
                type="text"
                inputmode="numeric"
                class="form-control form-control-sm"
                placeholder="20.000.000"
                :required="!isEdit"
                @input="handleSalaryInput"
              />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Trạng thái</label>
              <select v-model="form.trangThai" class="form-select form-select-sm">
                <option v-for="st in TRANG_THAI_OPTIONS" :key="st" :value="st">{{ st }}</option>
              </select>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Dự án ứng viên <span v-if="!isEdit" class="text-danger">*</span></label>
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
              {{ submitting ? 'Đang lưu...' : (isEdit ? 'Lưu thay đổi' : 'Lưu ứng viên') }}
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
  max-width: 780px;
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
