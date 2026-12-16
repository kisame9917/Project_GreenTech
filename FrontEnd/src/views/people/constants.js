// Cấu hình giao diện dùng chung cho trang Ứng viên / Công nhân (không phải dữ liệu mẫu).
export const PERSON_STATUS = {
  'Sẵn sàng nhận việc': { label: 'Sẵn sàng nhận việc', tone: 'primary' },
  'Sẵn sàng đi làm': { label: 'Sẵn sàng đi làm', tone: 'primary' },
  'Đang làm việc': { label: 'Đang làm việc', tone: 'success' },
  'Tạm nghỉ': { label: 'Tạm nghỉ', tone: 'warning' },
  'PV trượt': { label: 'PV trượt', tone: 'danger' },
  'Đã nghỉ việc': { label: 'Đã nghỉ việc', tone: 'secondary' },
  cv: { label: 'CV', tone: 'secondary' },
  report_not_sent: { label: 'Báo cáo chưa gửi', tone: 'warning' },
  report_sent: { label: 'Báo cáo đã gửi', tone: 'primary' },
  report_ng: { label: 'Báo cáo NG', tone: 'danger' },
  wait_interview: { label: 'Đợi phỏng vấn', tone: 'info' },
  interview_passed: { label: 'Phỏng vấn đạt', tone: 'success' },
  wait_ob: { label: 'Đợi OB', tone: 'warning' },
  onboarded: { label: 'Đã OB', tone: 'success' },
  blacklist: { label: 'Blacklist', tone: 'dark' },
}

export const DORMITORY = { yes: 'Có', no: 'Không' }
