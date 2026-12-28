<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { authUser, canEditOwned, isAdmin, isHr, isLeader } from '../../utils/auth.js'
import { isOlderThan15, isValidCccd, isValidName, isValidPhone, sanitizeDigits, sanitizeName } from '../../utils/validators.js'
import { showToast } from '../../utils/toast.js'
import { confirmDialog } from '../../utils/confirm.js'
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
const fieldErrors = reactive({})
const showCccdScanner = ref(false)
const scanSuccessMessage = ref('')

function clearFieldErrors() {
  Object.keys(fieldErrors).forEach((k) => delete fieldErrors[k])
}

function validateField(field) {
  if (field === 'hoTen') {
    if (!form.hoTen.trim()) fieldErrors.hoTen = 'Vui lòng nhập họ và tên.'
    else if (!isValidName(form.hoTen)) fieldErrors.hoTen = 'Họ và tên chỉ được chứa chữ cái và khoảng trắng.'
    else delete fieldErrors.hoTen
  } else if (field === 'ngaySinh') {
    if (!form.ngaySinh) fieldErrors.ngaySinh = 'Vui lòng chọn ngày sinh.'
    else if (!isOlderThan15(form.ngaySinh)) fieldErrors.ngaySinh = 'Ngày sinh phải lớn hơn 15 tuổi.'
    else delete fieldErrors.ngaySinh
  } else if (field === 'soCccd') {
    if (!form.soCccd.trim()) fieldErrors.soCccd = 'Vui lòng nhập số CCCD.'
    else if (!isValidCccd(form.soCccd)) fieldErrors.soCccd = 'Số CCCD phải gồm đúng 12 chữ số.'
    else delete fieldErrors.soCccd
  } else if (field === 'soDienThoai') {
    if (!form.soDienThoai.trim()) fieldErrors.soDienThoai = 'Vui lòng nhập số điện thoại.'
    else if (!isValidPhone(form.soDienThoai)) fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
    else delete fieldErrors.soDienThoai
  }
}

const cvInputRef = ref(null)
const selectedCvFile = ref(null)
const existingCvName = ref('')
const removeExistingCv = ref(false)

const MAX_CV_SIZE_BYTES = 10 * 1024 * 1024
const ALLOWED_CV_EXT = ['.pdf', '.doc', '.docx', '.png', '.jpg', '.jpeg']

function formatFileSize(bytes) {
  if (!bytes) return ''
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`
}

function handleCvFileChange(event) {
  const file = event.target.files?.[0]
  if (!file) return
  const lowerName = file.name.toLowerCase()
  const hasValidExt = ALLOWED_CV_EXT.some((ext) => lowerName.endsWith(ext))
  if (!hasValidExt) {
    errorMessage.value = 'Định dạng file CV không được hỗ trợ. Chỉ chấp nhận PDF, DOC, DOCX, PNG, JPG.'
    if (cvInputRef.value) cvInputRef.value.value = ''
    return
  }
  if (file.size > MAX_CV_SIZE_BYTES) {
    errorMessage.value = 'File CV vượt quá dung lượng tối đa 10MB.'
    if (cvInputRef.value) cvInputRef.value.value = ''
    return
  }
  errorMessage.value = ''
  selectedCvFile.value = file
  removeExistingCv.value = false
}

function clearSelectedCv() {
  selectedCvFile.value = null
  if (cvInputRef.value) cvInputRef.value.value = ''
}

function markRemoveExistingCv() {
  removeExistingCv.value = true
  selectedCvFile.value = null
  if (cvInputRef.value) cvInputRef.value.value = ''
}

const existingCvUrl = computed(() =>
  isEdit.value && props.candidate?.maHoSo
    ? `/api/ung-vien/${encodeURIComponent(props.candidate.maHoSo)}/cv`
    : '',
)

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
      clearFieldErrors()
      scanSuccessMessage.value = ''
      showCccdScanner.value = false
      selectedCvFile.value = null
      removeExistingCv.value = false
      if (cvInputRef.value) cvInputRef.value.value = ''
      if (props.candidate) {
        existingCvName.value = props.candidate.cvFileName || ''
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
        existingCvName.value = ''
        Object.assign(form, emptyForm())
      }
      loadOptions()
    }
  },
)

async function handleSubmit() {
  if (isReadOnly.value) return
  errorMessage.value = ''
  clearFieldErrors()

  if (!form.hoTen.trim()) fieldErrors.hoTen = 'Vui lòng nhập họ và tên.'
  if (!form.ngaySinh) {
    fieldErrors.ngaySinh = 'Vui lòng chọn ngày sinh.'
  } else if (!isOlderThan15(form.ngaySinh)) {
    fieldErrors.ngaySinh = 'Ngày sinh phải lớn hơn 15 tuổi.'
  }
  if (!form.soCccd.trim()) {
    fieldErrors.soCccd = 'Vui lòng nhập số CCCD.'
  } else if (!isValidCccd(form.soCccd)) {
    fieldErrors.soCccd = 'Số CCCD phải gồm đúng 12 chữ số.'
  }
  if (!form.soDienThoai.trim()) {
    fieldErrors.soDienThoai = 'Vui lòng nhập số điện thoại.'
  } else if (!isValidPhone(form.soDienThoai)) {
    fieldErrors.soDienThoai = 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.'
  }
  if (!isEdit.value) {
    if (!form.hocVan) fieldErrors.hocVan = 'Vui lòng chọn học vấn.'
    if (!form.diaChiCccd.trim()) fieldErrors.diaChiCccd = 'Vui lòng nhập địa chỉ theo CCCD.'
    if (!form.ngoaiNguTrinhDo.trim()) fieldErrors.ngoaiNguTrinhDo = 'Vui lòng nhập ngoại ngữ & trình độ.'
    if (!form.chungChiChuyenMon.trim()) fieldErrors.chungChiChuyenMon = 'Vui lòng nhập chứng chỉ chuyên môn.'
    if (!String(form.mucLuongMongMuon || '').replace(/\D/g, '')) {
      fieldErrors.mucLuongMongMuon = 'Vui lòng nhập mức lương mong muốn.'
    }
    if (!form.maDuAn) fieldErrors.maDuAn = 'Vui lòng chọn dự án ứng viên.'
  }

  if (Object.keys(fieldErrors).length > 0) return

  const ok = await confirmDialog({
    title: isEdit.value ? 'Xác nhận cập nhật ứng viên' : 'Xác nhận thêm ứng viên',
    message: isEdit.value
      ? `Bạn có chắc muốn lưu thay đổi cho ứng viên "${form.hoTen.trim()}"?`
      : `Bạn có chắc muốn thêm ứng viên mới "${form.hoTen.trim()}"?`,
    confirmText: isEdit.value ? 'Lưu thay đổi' : 'Thêm mới',
    variant: 'success',
  })
  if (!ok) return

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

    let finalData = data
    const savedMaHoSo = data.maHoSo || props.candidate?.maHoSo
    if (savedMaHoSo) {
      if (selectedCvFile.value) {
        const formData = new FormData()
        formData.append('file', selectedCvFile.value)
        const cvRes = await fetch(`/api/ung-vien/${encodeURIComponent(savedMaHoSo)}/cv`, {
          method: 'POST',
          credentials: 'include',
          body: formData,
        })
        const cvData = await cvRes.json().catch(() => ({}))
        if (!cvRes.ok) {
          throw new Error(cvData.message || `Đã lưu ứng viên nhưng tải file CV thất bại (HTTP ${cvRes.status})`)
        }
        finalData = cvData
      } else if (isEdit.value && removeExistingCv.value && existingCvName.value) {
        const delRes = await fetch(`/api/ung-vien/${encodeURIComponent(savedMaHoSo)}/cv`, {
          method: 'DELETE',
          credentials: 'include',
        })
        const delData = await delRes.json().catch(() => ({}))
        if (!delRes.ok) {
          throw new Error(delData.message || `Đã lưu ứng viên nhưng xóa file CV thất bại (HTTP ${delRes.status})`)
        }
        finalData = delData
      }
    }

    showToast(isEdit.value ? 'Cập nhật ứng viên thành công.' : 'Thêm ứng viên mới thành công.')
    emit('saved', finalData)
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

        <form class="gt-modal-body" novalidate @submit.prevent="handleSubmit">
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

            <div class="col-12 col-md-3">
              <label class="form-label small fw-semibold">Ngày sinh <span class="text-danger">*</span></label>
              <input
                v-model="form.ngaySinh"
                type="date"
                class="form-control form-control-sm"
                :class="{ 'is-empty': !form.ngaySinh, 'is-invalid': Boolean(fieldErrors.ngaySinh) }"
                @change="validateField('ngaySinh')"
                @blur="validateField('ngaySinh')"
              />
              <span v-if="fieldErrors.ngaySinh" class="gt-field-error">{{ fieldErrors.ngaySinh }}</span>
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
              <input
                :value="form.soCccd"
                type="text"
                inputmode="numeric"
                maxlength="12"
                class="form-control form-control-sm"
                :class="{ 'is-invalid': Boolean(fieldErrors.soCccd) }"
                placeholder="001092001234"
                @input="(e) => { const v = sanitizeDigits(e.target.value, 12); form.soCccd = v; e.target.value = v; validateField('soCccd') }"
                @blur="validateField('soCccd')"
              />
              <span v-if="fieldErrors.soCccd" class="gt-field-error">{{ fieldErrors.soCccd }}</span>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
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

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Học vấn <span v-if="!isEdit" class="text-danger">*</span></label>
              <select v-model="form.hocVan" class="form-select form-select-sm" :class="{ 'is-empty': !form.hocVan, 'is-invalid': Boolean(fieldErrors.hocVan) }" @change="delete fieldErrors.hocVan">
                <option value="">-- Chọn học vấn --</option>
                <option v-for="hv in HOC_VAN_OPTIONS" :key="hv" :value="hv">{{ hv }}</option>
              </select>
              <span v-if="fieldErrors.hocVan" class="gt-field-error">{{ fieldErrors.hocVan }}</span>
            </div>

            <div class="col-12 col-md-8">
              <label class="form-label small fw-semibold">Địa chỉ theo CCCD <span v-if="!isEdit" class="text-danger">*</span></label>
              <input v-model="form.diaChiCccd" type="text" class="form-control form-control-sm" :class="{ 'is-invalid': Boolean(fieldErrors.diaChiCccd) }" placeholder="Quận/Huyện, Tỉnh/Thành phố" @input="delete fieldErrors.diaChiCccd" />
              <span v-if="fieldErrors.diaChiCccd" class="gt-field-error">{{ fieldErrors.diaChiCccd }}</span>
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
              <input v-model="form.ngoaiNguTrinhDo" type="text" class="form-control form-control-sm" :class="{ 'is-invalid': Boolean(fieldErrors.ngoaiNguTrinhDo) }" placeholder="VD: Tiếng Anh - TOEIC 750" @input="delete fieldErrors.ngoaiNguTrinhDo" />
              <span v-if="fieldErrors.ngoaiNguTrinhDo" class="gt-field-error">{{ fieldErrors.ngoaiNguTrinhDo }}</span>
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label small fw-semibold">Chứng chỉ chuyên môn <span v-if="!isEdit" class="text-danger">*</span></label>
              <input v-model="form.chungChiChuyenMon" type="text" class="form-control form-control-sm" :class="{ 'is-invalid': Boolean(fieldErrors.chungChiChuyenMon) }" placeholder="VD: PLC Siemens, ISO 9001..." @input="delete fieldErrors.chungChiChuyenMon" />
              <span v-if="fieldErrors.chungChiChuyenMon" class="gt-field-error">{{ fieldErrors.chungChiChuyenMon }}</span>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Mức lương mong muốn (VNĐ) <span v-if="!isEdit" class="text-danger">*</span></label>
              <input
                :value="form.mucLuongMongMuon"
                type="text"
                inputmode="numeric"
                class="form-control form-control-sm"
                :class="{ 'is-invalid': Boolean(fieldErrors.mucLuongMongMuon) }"
                placeholder="20.000.000"
                @input="handleSalaryInput($event); delete fieldErrors.mucLuongMongMuon"
              />
              <span v-if="fieldErrors.mucLuongMongMuon" class="gt-field-error">{{ fieldErrors.mucLuongMongMuon }}</span>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Trạng thái</label>
              <select v-model="form.trangThai" class="form-select form-select-sm">
                <option v-for="st in TRANG_THAI_OPTIONS" :key="st" :value="st">{{ st }}</option>
              </select>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label small fw-semibold">Dự án ứng viên <span v-if="!isEdit" class="text-danger">*</span></label>
              <select v-model="form.maDuAn" class="form-select form-select-sm" :class="{ 'is-empty': !form.maDuAn, 'is-invalid': Boolean(fieldErrors.maDuAn) }" @change="delete fieldErrors.maDuAn">
                <option value="">-- Chưa chọn dự án --</option>
                <option v-for="p in projects" :key="p.maDuAn" :value="p.maDuAn">
                  {{ p.maDuAn }} - {{ p.tenDuAn }}
                </option>
              </select>
              <span v-if="fieldErrors.maDuAn" class="gt-field-error">{{ fieldErrors.maDuAn }}</span>
            </div>

            <div v-if="canAssignHr()" class="col-12">
              <label class="form-label small fw-semibold">Nhân viên phụ trách</label>
              <select v-model="form.maNhanVien" class="form-select form-select-sm" :class="{ 'is-empty': !form.maNhanVien }">
                <option value="" disabled hidden>-- Chọn nhân viên phụ trách --</option>
                <option v-for="hr in activeHrs" :key="hr.maNhanVien" :value="hr.maNhanVien">
                  {{ hr.maNhanVien }} - {{ hr.maVaiTro || 'HR' }} - {{ hr.hoTen }}
                </option>
              </select>
            </div>

            <div class="col-12">
              <label class="form-label small fw-semibold">File CV đính kèm</label>
              <div v-if="!isReadOnly">
                <input
                  ref="cvInputRef"
                  type="file"
                  class="form-control form-control-sm"
                  accept=".pdf,.doc,.docx,.png,.jpg,.jpeg"
                  @change="handleCvFileChange"
                />
                <div class="form-text small">Hỗ trợ PDF, DOC, DOCX, PNG, JPG (tối đa 10MB).</div>
              </div>

              <div v-if="selectedCvFile" class="mt-2 d-flex align-items-center justify-content-between gap-2 p-2 rounded border bg-light small">
                <div class="text-truncate">
                  <i class="bi bi-file-earmark-arrow-up text-success me-1" />
                  <span class="fw-medium">{{ selectedCvFile.name }}</span>
                  <span class="text-muted ms-1">({{ formatFileSize(selectedCvFile.size) }})</span>
                </div>
                <button type="button" class="btn btn-outline-danger btn-sm py-0 px-2" @click="clearSelectedCv">
                  <i class="bi bi-x" />
                </button>
              </div>

              <div
                v-else-if="existingCvName && !removeExistingCv"
                class="mt-2 d-flex align-items-center justify-content-between gap-2 p-2 rounded border bg-light small"
              >
                <div class="text-truncate">
                  <i class="bi bi-file-earmark-text text-success me-1" />
                  <a :href="existingCvUrl" target="_blank" rel="noopener noreferrer" class="fw-medium text-decoration-none">
                    {{ existingCvName }}
                  </a>
                </div>
                <div class="d-flex align-items-center gap-1 flex-shrink-0">
                  <a
                    :href="existingCvUrl"
                    target="_blank"
                    rel="noopener noreferrer"
                    class="btn btn-outline-success btn-sm py-0 px-2"
                  >
                    <i class="bi bi-eye me-1" />Xem CV
                  </a>
                  <button
                    v-if="!isReadOnly"
                    type="button"
                    class="btn btn-outline-danger btn-sm py-0 px-2"
                    title="Xóa file CV hiện tại"
                    @click="markRemoveExistingCv"
                  >
                    <i class="bi bi-trash" />
                  </button>
                </div>
              </div>

              <div v-else-if="isReadOnly" class="small text-muted">
                Chưa có file CV đính kèm.
              </div>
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
