// Cấu hình giao diện dùng chung cho trang Ứng viên / Công nhân (không phải dữ liệu mẫu).
export const PERSON_STATUS = {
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
