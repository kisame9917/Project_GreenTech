/**
 * Phân tích chuỗi QR từ Căn cước công dân (CCCD) gắn chip Việt Nam.
 * Định dạng chuẩn: soCccd|soCmndCu|hoTen|ddMMyyyy|gioiTinh|diaChiThuongTru|ngayCap
 *
 * @param {string} rawText Chuỗi đọc được từ mã QR
 * @returns {{ soCccd: string, hoTen: string, ngaySinh: string, gioiTinh: boolean, diaChiCccd: string }}
 * @throws {Error} Nếu chuỗi không đúng định dạng QR CCCD
 */
export function parseCccdQr(rawText) {
  if (!rawText || typeof rawText !== 'string') {
    throw new Error('Không đọc được dữ liệu từ mã QR.')
  }

  const trimmed = rawText.trim()
  const parts = trimmed.split('|')
  if (parts.length < 6) {
    throw new Error('Mã QR không phải định dạng CCCD hợp lệ.')
  }

  const soCccd = (parts[0] || '').trim()
  const hoTen = (parts[2] || '').trim()
  const dobRaw = (parts[3] || '').trim()
  const genderRaw = (parts[4] || '').trim()
  const diaChiCccd = (parts[5] || '').trim()

  if (!/^\d{12}$/.test(soCccd)) {
    throw new Error('Số CCCD trong mã QR không hợp lệ (cần đúng 12 chữ số).')
  }

  if (!hoTen) {
    throw new Error('Không tìm thấy họ tên trong mã QR CCCD.')
  }

  const ngaySinh = parseDdMmYyyyToIso(dobRaw)
  if (!ngaySinh) {
    throw new Error('Ngày sinh trong mã QR CCCD không hợp lệ.')
  }

  const gioiTinh = parseGender(genderRaw)

  return {
    soCccd,
    hoTen,
    ngaySinh,
    gioiTinh,
    diaChiCccd,
  }
}

function parseDdMmYyyyToIso(raw) {
  if (!/^\d{8}$/.test(raw)) return ''
  const dd = raw.slice(0, 2)
  const mm = raw.slice(2, 4)
  const yyyy = raw.slice(4, 8)
  const day = Number(dd)
  const month = Number(mm)
  const year = Number(yyyy)

  if (year < 1900 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 31) {
    return ''
  }

  const date = new Date(year, month - 1, day)
  if (date.getFullYear() !== year || date.getMonth() !== month - 1 || date.getDate() !== day) {
    return ''
  }

  return `${yyyy}-${mm}-${dd}`
}

function parseGender(raw) {
  const normalized = raw
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim()

  if (normalized === 'nu' || normalized === 'female' || normalized === 'f') {
    return false
  }
  return true
}
