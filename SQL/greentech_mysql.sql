-- ============================================================
-- Database: Greentech (Converted from SQL Server to MySQL)
-- ============================================================

CREATE DATABASE IF NOT EXISTS `Greentech`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `Greentech`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for nha_may
-- ----------------------------
DROP TABLE IF EXISTS `nha_may`;
CREATE TABLE `nha_may` (
  `ma_nha_may` VARCHAR(20) NOT NULL,
  `ten_nha_may` VARCHAR(200) NOT NULL,
  `khu_cong_nghiep` VARCHAR(150) NULL,
  `tinh_thanh_pho` VARCHAR(100) NOT NULL,
  `dia_chi_chi_tiet` VARCHAR(300) NULL,
  `nganh_nghe_san_xuat` VARCHAR(150) NULL,
  `trang_thai_hop_tac` TINYINT(1) NOT NULL DEFAULT 1,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`ma_nha_may`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `ma_nhan_vien` VARCHAR(20) NOT NULL,
  `ho_ten` VARCHAR(100) NOT NULL,
  `ten_dang_nhap` VARCHAR(50) NOT NULL,
  `mat_khau` VARCHAR(255) NOT NULL,
  `so_dien_thoai` VARCHAR(20) NULL,
  `ma_vai_tro` VARCHAR(20) NULL,
  `trang_thai` TINYINT(1) NOT NULL DEFAULT 1,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`ma_nhan_vien`),
  UNIQUE KEY `UQ_users_ten_dang_nhap` (`ten_dang_nhap`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for du_an_cong_nhan
-- ----------------------------
DROP TABLE IF EXISTS `du_an_cong_nhan`;
CREATE TABLE `du_an_cong_nhan` (
  `ma_du_an` VARCHAR(20) NOT NULL,
  `ma_nha_may` VARCHAR(20) NOT NULL,
  `ten_du_an` VARCHAR(200) NOT NULL,
  `hinh_thuc` TINYINT(1) NOT NULL DEFAULT 1,
  `mo_ta` LONGTEXT NULL,
  `yeu_cau` LONGTEXT NULL,
  `dau_moi_lien_he` VARCHAR(200) NULL,
  `trang_thai` TINYINT(1) NOT NULL DEFAULT 1,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`ma_du_an`),
  CONSTRAINT `FK_du_an_cong_nhan_nha_may` FOREIGN KEY (`ma_nha_may`) REFERENCES `nha_may` (`ma_nha_may`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for du_an_ung_vien
-- ----------------------------
DROP TABLE IF EXISTS `du_an_ung_vien`;
CREATE TABLE `du_an_ung_vien` (
  `ma_du_an` VARCHAR(20) NOT NULL,
  `ma_nha_may` VARCHAR(20) NOT NULL,
  `ten_du_an` VARCHAR(200) NOT NULL,
  `mo_ta` LONGTEXT NULL,
  `yeu_cau` LONGTEXT NULL,
  `dau_moi_lien_he` VARCHAR(200) NULL,
  `trang_thai` TINYINT(1) NOT NULL DEFAULT 1,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`ma_du_an`),
  CONSTRAINT `FK_du_an_ung_vien_nha_may` FOREIGN KEY (`ma_nha_may`) REFERENCES `nha_may` (`ma_nha_may`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for lao_dong_pho_thong
-- ----------------------------
DROP TABLE IF EXISTS `lao_dong_pho_thong`;
CREATE TABLE `lao_dong_pho_thong` (
  `ma_ho_so` VARCHAR(20) NOT NULL,
  `ho_ten` VARCHAR(120) NOT NULL,
  `ngay_sinh` DATE NOT NULL,
  `gioi_tinh` TINYINT(1) NOT NULL DEFAULT 1,
  `so_cccd` VARCHAR(20) NOT NULL,
  `so_dien_thoai` VARCHAR(20) NOT NULL,
  `hoc_van` VARCHAR(20) NULL,
  `dia_chi_cccd` VARCHAR(300) NULL,
  `ktx` TINYINT(1) NOT NULL DEFAULT 1,
  `ngay_tao` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `trang_thai` VARCHAR(30) NOT NULL DEFAULT 'Sẵn sàng đi làm',
  `ma_du_an` VARCHAR(20) NULL,
  `ma_nhan_vien` VARCHAR(20) NULL,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`ma_ho_so`),
  UNIQUE KEY `UQ_lao_dong_pho_thong_so_cccd` (`so_cccd`),
  CONSTRAINT `FK_ldpt_du_an` FOREIGN KEY (`ma_du_an`) REFERENCES `du_an_cong_nhan` (`ma_du_an`),
  CONSTRAINT `FK_ldpt_users` FOREIGN KEY (`ma_nhan_vien`) REFERENCES `users` (`ma_nhan_vien`),
  CONSTRAINT `CHK_ldpt_trang_thai` CHECK (`trang_thai` IN ('Đã nghỉ việc', 'Tạm nghỉ', 'PV trượt', 'Đang làm việc', 'Sẵn sàng đi làm'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for nhan_su_cap_cao
-- ----------------------------
DROP TABLE IF EXISTS `nhan_su_cap_cao`;
CREATE TABLE `nhan_su_cap_cao` (
  `ma_ho_so` VARCHAR(20) NOT NULL,
  `ho_ten` VARCHAR(120) NOT NULL,
  `ngay_sinh` DATE NOT NULL,
  `gioi_tinh` TINYINT(1) NOT NULL DEFAULT 1,
  `so_cccd` VARCHAR(30) NOT NULL,
  `so_dien_thoai` VARCHAR(20) NOT NULL,
  `hoc_van` VARCHAR(50) NULL,
  `dia_chi_cccd` VARCHAR(300) NULL,
  `ktx` TINYINT(1) NOT NULL DEFAULT 1,
  `ngoai_ngu_trinh_do` VARCHAR(200) NULL,
  `chung_chi_chuyen_mon` VARCHAR(200) NULL,
  `muc_luong_mong_muon` DECIMAL(18, 2) NULL,
  `ngay_tao` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `trang_thai` VARCHAR(30) NOT NULL DEFAULT 'Sẵn sàng nhận việc',
  `ma_du_an` VARCHAR(20) NULL,
  `ma_nhan_vien` VARCHAR(20) NULL,
  `da_xoa` TINYINT(1) NOT NULL DEFAULT 0,
  `cv_file_name` VARCHAR(255) NULL,
  `cv_file_path` VARCHAR(500) NULL,
  PRIMARY KEY (`ma_ho_so`),
  UNIQUE KEY `UQ_nhan_su_cap_cao_so_cccd` (`so_cccd`),
  CONSTRAINT `FK_nscc_du_an_ung_vien` FOREIGN KEY (`ma_du_an`) REFERENCES `du_an_ung_vien` (`ma_du_an`),
  CONSTRAINT `FK_nscc_users` FOREIGN KEY (`ma_nhan_vien`) REFERENCES `users` (`ma_nhan_vien`),
  CONSTRAINT `CHK_nscc_trang_thai` CHECK (`trang_thai` IN ('Đã nghỉ việc', 'PV trượt', 'Tạm nghỉ', 'Đang làm việc', 'Sẵn sàng nhận việc'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for lich_su_chinh_sua
-- ----------------------------
DROP TABLE IF EXISTS `lich_su_chinh_sua`;
CREATE TABLE `lich_su_chinh_sua` (
  `id_log` BIGINT NOT NULL AUTO_INCREMENT,
  `ten_bang` VARCHAR(100) NOT NULL,
  `ma_ban_ghi` VARCHAR(50) NOT NULL,
  `hanh_dong` VARCHAR(20) NOT NULL,
  `du_lieu_cu` LONGTEXT NULL,
  `du_lieu_moi` LONGTEXT NULL,
  `ghi_chu` VARCHAR(500) NULL,
  `nguoi_thuc_hien` VARCHAR(20) NULL,
  `thoi_gian_sua` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id_log`),
  INDEX `IX_lich_su_chinh_sua_ban_ghi` (`ten_bang`, `ma_ban_ghi`, `thoi_gian_sua` DESC),
  CONSTRAINT `FK_lich_su_chinh_sua_users` FOREIGN KEY (`nguoi_thuc_hien`) REFERENCES `users` (`ma_nhan_vien`),
  CONSTRAINT `CHK_lich_su_du_lieu_cu_json` CHECK (`du_lieu_cu` IS NULL OR JSON_VALID(`du_lieu_cu`)),
  CONSTRAINT `CHK_lich_su_du_lieu_moi_json` CHECK (`du_lieu_moi` IS NULL OR JSON_VALID(`du_lieu_moi`)),
  CONSTRAINT `CHK_lich_su_hanh_dong` CHECK (`hanh_dong` IN ('DELETE', 'UPDATE', 'INSERT'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records
-- ----------------------------
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN001', 'NM001', 'Tuyển 200 Công nhân lắp ráp điện thoại Q1', 1, 'Làm việc trong phòng sạch, lắp ráp linh kiện điện thoại theo dây chuyền.', 'Nam/Nữ 18-35 tuổi, thị lực tốt, chấp nhận làm ca đêm.', 'Ms. Hằng - 0913111001', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN002', 'NM002', 'Tuyển 150 Công nhân kiểm tra màn hình OLED', 1, 'Kiểm tra ngoại quan màn hình bằng kính hiển vi và máy đo quang học.', 'Nữ 18-30 tuổi, không cận thị, cẩn thận, nhanh nhẹn.', 'Mr. Kiên - 0913111002', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN003', 'NM003', 'Tuyển 100 Công nhân lắp ráp máy in Canon', 1, 'Lắp ráp cơ khí nhẹ và đóng gói sản phẩm máy in văn phòng.', 'Nam/Nữ 18-38 tuổi, tốt nghiệp THCS trở lên, sức khỏe tốt.', 'Ms. Thảo - 0913111003', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN004', 'NM004', 'Tuyển 300 Công nhân sản xuất tai nghe Goertek', 0, 'Thời vụ 3 tháng, lắp ráp và kiểm thử tai nghe không dây.', 'Nam/Nữ 18-40 tuổi, có CCCD gốc, đi làm ngay.', 'Mr. Lâm - 0913111004', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN005', 'NM005', 'Tuyển 250 Công nhân vận hành máy SMT Foxconn', 1, 'Vận hành máy dán linh kiện bề mặt SMT, kiểm tra bản mạch.', 'Nam/Nữ 18-35 tuổi, biết đọc chữ cái Latinh, chấp nhận đứng máy.', 'Ms. Linh - 0913111005', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN006', 'NM006', 'Tuyển 400 Công nhân thời vụ lắp ráp Luxshare', 0, 'Tăng cường sản lượng đơn hàng cuối năm, làm xoay ca ngày/đêm.', 'Nam/Nữ 18-42 tuổi, không yêu cầu kinh nghiệm.', 'Mr. Trung - 0913111006', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN007', 'NM007', 'Tuyển 120 Công nhân sản xuất tấm pin JA Solar', 1, 'Vận hành dây chuyền cắt, hàn và đóng khung tấm pin năng lượng mặt trời.', 'Nam 18-38 tuổi, sức khỏe tốt, chịu được môi trường sản xuất.', 'Ms. Mai - 0913111007', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN008', 'NM008', 'Tuyển 180 Công nhân gia công kính Lens', 0, 'Đánh bóng, kiểm tra trầy xước và đóng gói mặt kính điện thoại.', 'Nam/Nữ 18-35 tuổi, không dị ứng hóa chất nhẹ.', 'Mr. Quân - 0913111008', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN009', 'NM009', 'Tuyển 80 Công nhân lắp ráp đồ gia dụng Panasonic', 1, 'Lắp ráp linh kiện tủ lạnh, máy giặt trên dây chuyền bán tự động.', 'Nam/Nữ 18-35 tuổi, tốt nghiệp THPT.', 'Ms. Nga - 0913111009', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN010', 'NM010', 'Tuyển 90 Công nhân cơ khí phụ tùng Denso', 1, 'Vận hành máy CNC bán tự động, kiểm tra chi tiết kim loại ô tô.', 'Nam 18-35 tuổi, ưu tiên có kinh nghiệm đứng máy cơ khí.', 'Mr. Dũng - 0913111010', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN011', 'NM011', 'Tuyển 220 Công nhân phòng sạch LG Display', 1, 'Sản xuất và kiểm tra chất lượng mô-đun màn hình TV và điện thoại.', 'Nam/Nữ 18-32 tuổi, không đeo kính, chấp nhận mặc đồ phòng sạch.', 'Ms. Phương - 0913111011', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN012', 'NM012', 'Tuyển 160 Công nhân lắp ráp camera LG Innotek', 1, 'Thao tác lắp ráp mô-đun camera siêu nhỏ trong môi trường kiểm soát bụi.', 'Nữ 18-30 tuổi, khéo tay, mắt 10/10.', 'Mr. Hải - 0913111012', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN013', 'NM013', 'Tuyển 200 Công nhân đóng gói linh kiện Pegatron', 0, 'Đóng gói, dán tem mã vạch và phân loại thiết bị viễn thông.', 'Nam/Nữ 18-40 tuổi, chăm chỉ, có thể tăng ca.', 'Ms. Vân - 0913111013', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN014', 'NM014', 'Tuyển 350 Công nhân lắp ráp Samsung Thái Nguyên', 1, 'Sản xuất và kiểm định chất lượng điện thoại xuất khẩu.', 'Nam/Nữ 18-35 tuổi, tốt nghiệp THPT trở lên.', 'Mr. Toàn - 0913111014', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN015', 'NM015', 'Tuyển 140 Công nhân kiểm tra bo mạch Hansol', 0, 'Test chức năng bo mạch chủ trên máy kiểm thử tự động.', 'Nam/Nữ 18-35 tuổi, ưu tiên có kinh nghiệm điện tử.', 'Ms. Hà - 0913111015', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN016', 'NM016', 'Tuyển 180 Công nhân lắp ráp laptop Compal', 1, 'Lắp ráp linh kiện máy tính xách tay và kiểm tra phần cứng.', 'Nam/Nữ 18-35 tuổi, biết sử dụng máy tính cơ bản.', 'Mr. Sơn - 0913111016', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN017', 'NM017', 'Tuyển 70 Công nhân sơn và lắp ráp Honda', 1, 'Lắp ráp khung xe máy và kiểm tra chất lượng bề mặt sơn.', 'Nam 18-32 tuổi, cao trên 1m65, sức khỏe loại A.', 'Ms. Yến - 0913111017', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN018', 'NM018', 'Tuyển 110 Công nhân lắp ráp máy may Brother', 1, 'Lắp ráp chi tiết cơ khí chính xác cho máy may gia đình.', 'Nam/Nữ 18-35 tuổi, tốt nghiệp THCS trở lên.', 'Mr. Đức - 0913111018', 1, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN019', 'NM019', 'Tuyển 60 Công nhân kiểm tra gốm kỹ thuật Kyocera', 0, 'Phân loại và đóng gói sản phẩm gốm linh kiện điện tử.', 'Nữ 18-38 tuổi, cẩn thận, không yêu cầu kinh nghiệm.', 'Ms. Hoa - 0913111019', 0, 0);
INSERT INTO `du_an_cong_nhan` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `hinh_thuc`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DACN020', 'NM020', 'Tuyển 90 Công nhân hàn mạch loa Foster', 0, 'Hàn linh kiện dây loa và kiểm tra âm thanh đầu ra.', 'Nam/Nữ 18-35 tuổi, ưu tiên biết hàn chì.', 'Mr. Tuấn - 0913111020', 0, 1);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV001', 'NM001', 'Tuyển Kỹ sư Tự động hóa PLC - Samsung Yên Phong', 'Thiết kế, lập trình và bảo trì hệ thống dây chuyền tự động hóa.', 'Đại học Tự động hóa/Cơ điện tử, thành thạo PLC Siemens/Mitsubishi, tiếng Anh TOEIC 650+.', 'Ms. Ngọc - 0904222001', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV002', 'NM002', 'Tuyển Kỹ sư Quản lý Chất lượng QA/QC', 'Kiểm soát chất lượng quy trình sản xuất màn hình và xử lý khiếu nại khách hàng.', 'Đại học chuyên ngành kỹ thuật, tối thiểu 2 năm kinh nghiệm QA/QC, biết tiếng Hàn là lợi thế.', 'Mr. Minh - 0904222002', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV003', 'NM003', 'Tuyển Phiên dịch tiếng Nhật N2 sản xuất', 'Biên phiên dịch tài liệu kỹ thuật và hỗ trợ chuyên gia Nhật Bản tại xưởng.', 'Tốt nghiệp Đại học, chứng chỉ JLPT N2 trở lên, ưu tiên có kinh nghiệm nhà máy.', 'Ms. Trang - 0904222003', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV004', 'NM004', 'Tuyển Kỹ sư Quy trình IE (Industrial Engineering)', 'Tối ưu hóa thao tác công nhân, cân bằng chuyền và tính toán định mức lao động.', 'Đại học Quản lý công nghiệp/Kỹ thuật, thành thạo Excel, biết tiếng Trung HSK4+.', 'Mr. Long - 0904222004', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV005', 'NM005', 'Tuyển Kỹ sư SMT cao cấp - Foxconn', 'Quản lý thông số máy dán chip SMT, phân tích lỗi hàn và cải tiến năng suất.', 'Cao đẳng/Đại học Điện tử, tối thiểu 3 năm kinh nghiệm vận hành dây chuyền SMT.', 'Ms. Huyền - 0904222005', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV006', 'NM006', 'Tuyển Trưởng phòng Nhân sự C&B - Luxshare', 'Xây dựng chính sách lương thưởng, bảo hiểm và quản lý chấm công cho 5000+ nhân sự.', 'Đại học QTNL/Luật, 4 năm kinh nghiệm vị trí tương đương, tiếng Trung giao tiếp tốt.', 'Mr. Cường - 0904222006', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV007', 'NM007', 'Tuyển Kỹ sư An toàn Môi trường HSE', 'Giám sát an toàn lao động, PCCC và tuân thủ tiêu chuẩn ISO 14001/45001.', 'Đại học Bảo hộ lao động/Môi trường, có chứng chỉ huấn luyện ATVSLĐ.', 'Ms. Dung - 0904222007', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV008', 'NM008', 'Tuyển Chuyên viên Kế hoạch Sản xuất (PMC)', 'Lập kế hoạch sản xuất tuần/tháng, theo dõi tiến độ nguyên vật liệu và xuất hàng.', 'Đại học Kinh tế/Chuỗi cung ứng, thành thạo ERP/SAP và tiếng Trung HSK4.', 'Mr. Thành - 0904222008', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV009', 'NM009', 'Tuyển Kỹ sư Cơ khí Khuôn mẫu - Panasonic', 'Thiết kế, bảo dưỡng khuôn ép nhựa và cải tiến đồ gá sản xuất.', 'Đại học Cơ khí chế tạo máy, thành thạo AutoCAD, SolidWorks hoặc NX.', 'Ms. Anh - 0904222009', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV010', 'NM010', 'Tuyển Chuyên viên Mua hàng (Purchasing)', 'Tìm kiếm nhà cung cấp nội địa, đàm phán giá và quản lý hợp đồng cung ứng.', 'Đại học Ngoại thương/Kinh tế, tiếng Anh hoặc tiếng Nhật giao tiếp tốt.', 'Mr. Việt - 0904222010', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV011', 'NM011', 'Tuyển Kỹ sư Hệ thống Điện - Cơ điện (Utility)', 'Quản lý vận hành trạm biến áp, hệ thống HVAC và khí nén toàn nhà máy.', 'Đại học Điện công nghiệp/Nhiệt lạnh, có kinh nghiệm bảo trì nhà máy phòng sạch.', 'Ms. Loan - 0904222011', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV012', 'NM012', 'Tuyển Thông dịch viên tiếng Hàn TOPIK 5', 'Phiên dịch các cuộc họp ban giám đốc và dịch tài liệu quản trị sản xuất.', 'Đại học Ngôn ngữ Hàn, chứng chỉ TOPIK 5 trở lên, tác phong chuyên nghiệp.', 'Mr. Tùng - 0904222012', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV013', 'NM013', 'Tuyển Kỹ sư Phần mềm Nhúng / Test Automation', 'Phát triển phần mềm kiểm thử tự động cho các bo mạch viễn thông.', 'Đại học CNTT/Điện tử viễn thông, thành thạo C/C++, Python, tiếng Anh đọc hiểu tốt.', 'Ms. Chi - 0904222013', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV014', 'NM014', 'Tuyển Quản lý Kho vận và Logistics', 'Điều phối nhập xuất kho linh kiện, tối ưu tồn kho và quản lý đội ngũ kho.', 'Đại học Logistics/Quản trị kinh doanh, 3 năm kinh nghiệm quản lý kho sản xuất.', 'Mr. Đạt - 0904222014', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV015', 'NM015', 'Tuyển Kế toán Tổng hợp kiêm Giá thành', 'Tính giá thành sản phẩm, lập báo cáo tài chính và quyết toán thuế nhà máy FDI.', 'Đại học Kế toán/Kiểm toán, có chứng chỉ Kế toán trưởng là lợi thế.', 'Ms. Nhàn - 0904222015', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV016', 'NM016', 'Tuyển Kỹ sư Công nghệ Thông tin (IT System)', 'Quản trị hệ thống mạng LAN/WAN, máy chủ MES và hỗ trợ vận hành dây chuyền.', 'Đại học CNTT, có chứng chỉ CCNA/MCSA, kinh nghiệm hệ thống mạng doanh nghiệp.', 'Mr. Phong - 0904222016', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV017', 'NM017', 'Tuyển Chuyên viên Phân tích Dữ liệu Sản xuất', 'Xây dựng dashboard Power BI theo dõi OEE, tỷ lệ lỗi và năng suất dây chuyền.', 'Đại học Khoa học dữ liệu/CNTT, thành thạo SQL, Python, Power BI.', 'Ms. Quyên - 0904222017', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV018', 'NM018', 'Tuyển Kỹ sư Cải tiến Lean / Six Sigma', 'Triển khai các dự án Kaizen, giảm lãng phí và nâng cao chất lượng sản xuất.', 'Đại học Kỹ thuật, có chứng chỉ Six Sigma Green Belt trở lên.', 'Mr. Hiếu - 0904222018', 1, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV019', 'NM019', 'Tuyển Trợ lý Giám đốc sản xuất tiếng Nhật', 'Hỗ trợ điều phối lịch trình, tổng hợp báo cáo và kết nối các phòng ban.', 'Đại học, JLPT N2 trở lên, kỹ năng giao tiếp và xử lý tình huống tốt.', 'Ms. Hạnh - 0904222019', 0, 0);
INSERT INTO `du_an_ung_vien` (`ma_du_an`, `ma_nha_may`, `ten_du_an`, `mo_ta`, `yeu_cau`, `dau_moi_lien_he`, `trang_thai`, `da_xoa`) VALUES ('DAUV020', 'NM020', 'Tuyển Kỹ sư Thiết kế Âm thanh (Acoustic)', 'Nghiên cứu, đo kiểm đặc tính âm học cho các dòng loa và tai nghe mới.', 'Đại học Vật lý kỹ thuật/Điện tử, có kinh nghiệm phòng đo âm thanh.', 'Mr. Bình - 0904222020', 0, 1);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT001', 'Nguyễn Văn An', '1998-03-15', 1, '024098001001', '0381000201', 'THPT', 'Xã Tân Dĩnh, Huyện Lạng Giang, Bắc Giang', 1, '2026-10-01 08:30:00.000000', 'Đang làm việc', 'DACN001', 'NV005', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT002', 'Trần Thị Bích', '2000-07-22', 0, '027200001002', '0381000202', 'THPT', 'Xã Yên Trung, Huyện Yên Phong, Bắc Ninh', 0, '2026-10-02 09:15:00.000000', 'Đang làm việc', 'DACN002', 'NV006', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT003', 'Lê Văn Cường', '1995-11-05', 1, '038095001003', '0381000203', 'THCS', 'Xã Quảng Xương, Huyện Quảng Xương, Thanh Hóa', 1, '2026-10-03 10:00:00.000000', 'Sẵn sàng đi làm', 'DACN003', 'NV005', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT004', 'Phạm Thị Dung', '2001-01-18', 0, '040201001004', '0381000204', 'THPT', 'Xã Diễn Châu, Huyện Diễn Châu, Nghệ An', 1, '2026-10-04 14:20:00.000000', 'Đang làm việc', 'DACN004', 'NV007', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT005', 'Hoàng Minh Đức', '1999-05-30', 1, '019099001005', '0381000205', 'Trung cấp', 'Phường Ba Hàng, TP Phổ Yên, Thái Nguyên', 0, '2026-10-05 08:45:00.000000', 'Đang làm việc', 'DACN005', 'NV008', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT006', 'Vũ Thị Hà', '2002-09-12', 0, '034202001006', '0381000206', 'THPT', 'Xã Đông Hưng, Huyện Đông Hưng, Thái Bình', 1, '2026-10-06 11:10:00.000000', 'Sẵn sàng đi làm', 'DACN006', 'NV006', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT007', 'Đỗ Văn Hải', '1996-12-03', 1, '036096001007', '0381000207', 'THPT', 'Xã Hải Hậu, Huyện Hải Hậu, Nam Định', 1, '2026-10-07 15:00:00.000000', 'Đang làm việc', 'DACN007', 'NV009', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT008', 'Bùi Thị Hằng', '2003-04-25', 0, '025203001008', '0381000208', 'THPT', 'Xã Thanh Sơn, Huyện Thanh Sơn, Phú Thọ', 1, '2026-10-08 09:30:00.000000', 'PV trượt', 'DACN008', 'NV010', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT009', 'Ngô Văn Hiếu', '1997-08-19', 1, '030097001009', '0381000209', 'Trung cấp', 'Xã Cẩm Giàng, Huyện Cẩm Giàng, Hải Dương', 0, '2026-10-09 13:45:00.000000', 'Đang làm việc', 'DACN009', 'NV005', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT010', 'Đặng Thị Hoa', '2000-02-14', 0, '033200001010', '0381000210', 'THPT', 'Xã Khoái Châu, Huyện Khoái Châu, Hưng Yên', 1, '2026-10-10 16:20:00.000000', 'Tạm nghỉ', 'DACN010', 'NV007', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT011', 'Dương Văn Hùng', '1994-06-28', 1, '020094001011', '0381000211', 'THCS', 'Xã Hữu Lũng, Huyện Hữu Lũng, Lạng Sơn', 1, '2026-10-11 08:15:00.000000', 'Đang làm việc', 'DACN011', 'NV008', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT012', 'Nguyễn Thị Lan', '2004-10-09', 0, '022204001012', '0381000212', 'THPT', 'Xã Đông Triều, Thị xã Đông Triều, Quảng Ninh', 1, '2026-10-12 10:40:00.000000', 'Đang làm việc', 'DACN012', 'NV009', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT013', 'Trịnh Văn Lợi', '1993-01-21', 1, '037093001013', '0381000213', 'THCS', 'Xã Yên Mô, Huyện Yên Mô, Ninh Bình', 1, '2026-10-13 14:05:00.000000', 'Đã nghỉ việc', 'DACN013', 'NV010', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT014', 'Lý Thị Mai', '2001-11-17', 0, '008201001014', '0381000214', 'THPT', 'Xã Sơn Dương, Huyện Sơn Dương, Tuyên Quang', 1, '2026-10-14 09:00:00.000000', 'Đang làm việc', 'DACN014', 'NV015', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT015', 'Phan Văn Nam', '1999-04-04', 1, '015099001015', '0381000215', 'Cao đẳng', 'Xã Văn Yên, Huyện Văn Yên, Yên Bái', 1, '2026-10-15 11:30:00.000000', 'Sẵn sàng đi làm', NULL, 'NV016', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT016', 'Tạ Thị Nga', '1998-07-08', 0, '026298001016', '0381000216', 'THPT', 'Xã Bình Xuyên, Huyện Bình Xuyên, Vĩnh Phúc', 0, '2026-10-16 15:45:00.000000', 'Đang làm việc', 'DACN016', 'NV015', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT017', 'Chu Văn Phong', '1996-09-29', 1, '017096001017', '0381000217', 'Trung cấp', 'Xã Lương Sơn, Huyện Lương Sơn, Hòa Bình', 1, '2026-10-17 08:50:00.000000', 'Đang làm việc', 'DACN017', 'NV005', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT018', 'Cao Thị Quỳnh', '2002-12-11', 0, '035202001018', '0381000218', 'THPT', 'Xã Duy Tiên, Thị xã Duy Tiên, Hà Nam', 1, '2026-10-18 13:15:00.000000', 'PV trượt', 'DACN018', 'NV006', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT019', 'Vương Văn Sơn', '1995-05-02', 1, '010095001019', '0381000219', 'THCS', 'Xã Bảo Thắng, Huyện Bảo Thắng, Lào Cai', 1, '2026-10-19 16:00:00.000000', 'Đã nghỉ việc', 'DACN019', 'NV016', 0);
INSERT INTO `lao_dong_pho_thong` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`) VALUES ('LDPT020', 'Đinh Thị Thảo', '2000-08-23', 0, '004200001020', '0381000220', 'THPT', 'Xã Hòa An, Huyện Hòa An, Cao Bằng', 1, '2026-10-20 10:20:00.000000', 'Sẵn sàng đi làm', NULL, 'NV007', 1);
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (1, 'users', 'NV005', 'INSERT', NULL, '{"ma_nhan_vien":"NV005","ho_ten":"Hoàng Đức Mạnh","ma_vai_tro":"RECRUITER","trang_thai":1}', 'Tạo mới tài khoản nhân viên tuyển dụng', 'NV001', '2026-10-01 08:00:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (2, 'users', 'NV018', 'UPDATE', '{"trang_thai":1}', '{"trang_thai":0}', 'Khóa tài khoản do nhân viên tạm nghỉ chế độ', 'NV001', '2026-10-02 09:30:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (3, 'users', 'NV020', 'DELETE', '{"da_xoa":0,"trang_thai":1}', '{"da_xoa":1,"trang_thai":0}', 'Xóa mềm tài khoản nhân viên đã nghỉ việc', 'NV002', '2026-10-03 10:15:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (4, 'nha_may', 'NM001', 'INSERT', NULL, '{"ma_nha_may":"NM001","ten_nha_may":"Công ty TNHH Samsung Electronics Việt Nam","tinh_thanh_pho":"Bắc Ninh"}', 'Thêm mới đối tác nhà máy Samsung Yên Phong', 'NV003', '2026-10-04 08:45:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (5, 'nha_may', 'NM019', 'UPDATE', '{"trang_thai_hop_tac":1}', '{"trang_thai_hop_tac":0}', 'Cập nhật tạm ngưng hợp tác quý IV', 'NV003', '2026-10-05 14:00:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (6, 'nha_may', 'NM020', 'DELETE', '{"da_xoa":0,"trang_thai_hop_tac":1}', '{"da_xoa":1,"trang_thai_hop_tac":0}', 'Xóa mềm nhà máy đã chấm dứt hợp đồng', 'NV004', '2026-10-06 16:20:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (7, 'du_an_cong_nhan', 'DACN001', 'INSERT', NULL, '{"ma_du_an":"DACN001","ma_nha_may":"NM001","hinh_thuc":1,"trang_thai":1}', 'Mở dự án tuyển 200 công nhân lắp ráp Samsung', 'NV003', '2026-10-07 09:00:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (8, 'du_an_cong_nhan', 'DACN004', 'UPDATE', '{"dau_moi_lien_he":"Mr. Lâm - 0913111000"}', '{"dau_moi_lien_he":"Mr. Lâm - 0913111004"}', 'Cập nhật số điện thoại đầu mối Goertek', 'NV004', '2026-10-08 11:10:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (9, 'du_an_cong_nhan', 'DACN020', 'DELETE', '{"da_xoa":0,"trang_thai":1}', '{"da_xoa":1,"trang_thai":0}', 'Xóa mềm dự án đã đóng của Foster', 'NV004', '2026-10-09 15:40:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (10, 'du_an_ung_vien', 'DAUV001', 'INSERT', NULL, '{"ma_du_an":"DAUV001","ma_nha_may":"NM001","ten_du_an":"Tuyển Kỹ sư Tự động hóa PLC - Samsung Yên Phong"}', 'Tạo mới dự án tuyển kỹ sư tự động hóa', 'NV003', '2026-10-10 08:30:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (11, 'du_an_ung_vien', 'DAUV019', 'UPDATE', '{"trang_thai":1}', '{"trang_thai":0}', 'Đóng dự án do đã tuyển đủ vị trí', 'NV004', '2026-10-11 13:25:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (12, 'du_an_ung_vien', 'DAUV020', 'DELETE', '{"da_xoa":0}', '{"da_xoa":1}', 'Xóa mềm dự án ứng viên hết hiệu lực', 'NV003', '2026-10-12 17:00:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (13, 'lao_dong_pho_thong', 'LDPT001', 'INSERT', NULL, '{"ma_ho_so":"LDPT001","ho_ten":"Nguyễn Văn An","trang_thai":"Sẵn sàng đi làm","ma_du_an":"DACN001"}', 'Tiếp nhận hồ sơ lao động phổ thông mới', 'NV005', '2026-10-13 09:10:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (14, 'lao_dong_pho_thong', 'LDPT001', 'UPDATE', '{"trang_thai":"Sẵn sàng đi làm"}', '{"trang_thai":"Đang làm việc"}', 'Ứng viên đã nhận việc tại Samsung Yên Phong', 'NV005', '2026-10-14 10:00:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (15, 'lao_dong_pho_thong', 'LDPT008', 'UPDATE', '{"trang_thai":"Sẵn sàng đi làm"}', '{"trang_thai":"PV trượt"}', 'Cập nhật kết quả phỏng vấn trượt bài test thị lực', 'NV010', '2026-10-15 14:50:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (16, 'lao_dong_pho_thong', 'LDPT020', 'DELETE', '{"da_xoa":0}', '{"da_xoa":1}', 'Xóa mềm hồ sơ trùng lặp theo yêu cầu ứng viên', 'NV007', '2026-10-16 16:30:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (17, 'nhan_su_cap_cao', 'NSCC001', 'INSERT', NULL, '{"ma_ho_so":"NSCC001","ho_ten":"Nguyễn Tuấn Anh","muc_luong_mong_muon":26000000,"trang_thai":"Sẵn sàng nhận việc"}', 'Thêm mới hồ sơ kỹ sư PLC', 'NV011', '2026-10-17 08:20:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (18, 'nhan_su_cap_cao', 'NSCC001', 'UPDATE', '{"trang_thai":"Sẵn sàng nhận việc"}', '{"trang_thai":"Đang làm việc"}', 'Ứng viên đã ký hợp đồng chính thức', 'NV011', '2026-10-18 11:05:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (19, 'nhan_su_cap_cao', 'NSCC010', 'UPDATE', '{"trang_thai":"Đang làm việc","muc_luong_mong_muon":22000000}', '{"trang_thai":"Tạm nghỉ","muc_luong_mong_muon":23000000}', 'Cập nhật trạng thái tạm nghỉ và mức lương mong muốn', 'NV011', '2026-10-19 15:15:00.000000');
INSERT INTO `lich_su_chinh_sua` (`id_log`, `ten_bang`, `ma_ban_ghi`, `hanh_dong`, `du_lieu_cu`, `du_lieu_moi`, `ghi_chu`, `nguoi_thuc_hien`, `thoi_gian_sua`) VALUES (20, 'nhan_su_cap_cao', 'NSCC020', 'DELETE', '{"da_xoa":0}', '{"da_xoa":1}', 'Xóa mềm hồ sơ nhân sự cấp cao không còn nhu cầu tìm việc', 'NV011', '2026-10-20 16:45:00.000000');
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM001', 'Công ty TNHH Samsung Electronics Việt Nam', 'KCN Yên Phong', 'Bắc Ninh', 'Lô CN1, KCN Yên Phong, Xã Yên Trung, Huyện Yên Phong', 'Sản xuất linh kiện và thiết bị điện tử', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM002', 'Công ty TNHH Samsung Display Việt Nam', 'KCN Yên Phong', 'Bắc Ninh', 'Lô CN2, KCN Yên Phong, Huyện Yên Phong', 'Sản xuất màn hình OLED và linh kiện hiển thị', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM003', 'Công ty TNHH Canon Việt Nam - Nhà máy Quế Võ', 'KCN Quế Võ', 'Bắc Ninh', 'Lô B1, KCN Quế Võ, Thị xã Quế Võ', 'Sản xuất máy in và thiết bị văn phòng', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM004', 'Công ty TNHH Goertek Vina', 'KCN Quế Võ', 'Bắc Ninh', 'Lô N1, KCN Quế Võ mở rộng, Thị xã Quế Võ', 'Sản xuất thiết bị âm thanh và công nghệ cao', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM005', 'Công ty TNHH Foxconn Việt Nam (Fuhong)', 'KCN Đình Trám', 'Bắc Giang', 'Lô B, KCN Đình Trám, Thị xã Việt Yên', 'Gia công bảng mạch và linh kiện điện tử', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM006', 'Công ty TNHH Luxshare-ICT Việt Nam', 'KCN Quang Châu', 'Bắc Giang', 'Lô E, KCN Quang Châu, Thị xã Việt Yên', 'Sản xuất dây cáp, tai nghe và phụ kiện số', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM007', 'Công ty TNHH JA Solar Việt Nam', 'KCN Quang Châu', 'Bắc Giang', 'Lô G, KCN Quang Châu, Thị xã Việt Yên', 'Sản xuất tấm pin năng lượng mặt trời', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM008', 'Công ty TNHH Công nghệ Lens Việt Nam', 'KCN Quang Châu', 'Bắc Giang', 'Lô R, KCN Quang Châu, Thị xã Việt Yên', 'Gia công mặt kính cường lực thiết bị điện tử', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM009', 'Công ty TNHH Panasonic Việt Nam', 'KCN Thăng Long', 'Hà Nội', 'Lô J1-J2, KCN Thăng Long, Huyện Đông Anh', 'Sản xuất thiết bị gia dụng và điện tử', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM010', 'Công ty TNHH Denso Việt Nam', 'KCN Thăng Long', 'Hà Nội', 'Lô E1, KCN Thăng Long, Huyện Đông Anh', 'Sản xuất linh kiện và phụ tùng ô tô', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM011', 'Công ty TNHH LG Display Việt Nam Hải Phòng', 'KCN Tràng Duệ', 'Hải Phòng', 'Lô E, KCN Tràng Duệ, Huyện An Dương', 'Sản xuất mô-đun màn hình hiển thị', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM012', 'Công ty TNHH LG Innotek Việt Nam Hải Phòng', 'KCN Tràng Duệ', 'Hải Phòng', 'Lô I, KCN Tràng Duệ, Huyện An Dương', 'Sản xuất mô-đun camera điện thoại', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM013', 'Công ty TNHH Pegatron Việt Nam', 'KCN DEEP C 2A', 'Hải Phòng', 'Lô CN3, KCN DEEP C 2A, Quận Hải An', 'Sản xuất thiết bị viễn thông và máy tính', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM014', 'Công ty TNHH Samsung Electronics Thái Nguyên', 'KCN Yên Bình', 'Thái Nguyên', 'KCN Yên Bình, TP Phổ Yên', 'Lắp ráp điện thoại thông minh', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM015', 'Công ty TNHH Hansol Electronics Việt Nam', 'KCN Yên Bình', 'Thái Nguyên', 'Lô CN4, KCN Yên Bình, TP Phổ Yên', 'Sản xuất bo mạch chủ và linh kiện điện thoại', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM016', 'Công ty TNHH Compal Việt Nam', 'KCN Bá Thiện', 'Vĩnh Phúc', 'Lô A1, KCN Bá Thiện, Huyện Bình Xuyên', 'Lắp ráp máy tính xách tay và thiết bị thông minh', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM017', 'Công ty TNHH Honda Việt Nam', 'KCN Phúc Thắng', 'Vĩnh Phúc', 'Phường Phúc Thắng, TP Phúc Yên', 'Sản xuất và lắp ráp ô tô, xe máy', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM018', 'Công ty TNHH Công nghiệp Brother Việt Nam', 'KCN Phúc Điền', 'Hải Dương', 'KCN Phúc Điền, Huyện Cẩm Giàng', 'Sản xuất máy in và máy may công nghiệp', 1, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM019', 'Công ty TNHH Kyocera Việt Nam', 'KCN Thăng Long II', 'Hưng Yên', 'Lô B2, KCN Thăng Long II, Thị xã Mỹ Hào', 'Sản xuất linh kiện gốm kỹ thuật và điện tử', 0, 0);
INSERT INTO `nha_may` (`ma_nha_may`, `ten_nha_may`, `khu_cong_nghiep`, `tinh_thanh_pho`, `dia_chi_chi_tiet`, `nganh_nghe_san_xuat`, `trang_thai_hop_tac`, `da_xoa`) VALUES ('NM020', 'Công ty TNHH Điện tử Foster Bắc Ninh', 'KCN VSIP Bắc Ninh', 'Bắc Ninh', 'Số 23 Đường số 6, KCN VSIP, TP Từ Sơn', 'Sản xuất loa và tai nghe điện tử', 0, 1);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC001', 'Nguyễn Tuấn Anh', '1992-04-12', 1, '001092002001', '0945000301', 'Đại học', 'Quận Cầu Giấy, TP Hà Nội', 0, 'Tiếng Anh - TOEIC 780', 'Chứng chỉ PLC Siemens S7-1500', 26000000.00, '2026-10-01 09:00:00.000000', 'Đang làm việc', 'DAUV001', 'NV011', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC002', 'Trần Thị Thu Hà', '1994-08-25', 0, '027194002002', '0945000302', 'Đại học', 'TP Bắc Ninh, Tỉnh Bắc Ninh', 0, 'Tiếng Hàn - TOPIK 4', 'Chứng chỉ ISO 9001:2015 Lead Auditor', 22000000.00, '2026-10-02 10:15:00.000000', 'Đang làm việc', 'DAUV002', 'NV012', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC003', 'Lê Thị Ngọc Mai', '1995-02-18', 0, '031195002003', '0945000303', 'Đại học', 'Quận Ngô Quyền, TP Hải Phòng', 1, 'Tiếng Nhật - JLPT N2', 'Chứng chỉ Biên phiên dịch thương mại', 20000000.00, '2026-10-03 11:00:00.000000', 'Sẵn sàng nhận việc', 'DAUV003', 'NV011', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC004', 'Phạm Quốc Khánh', '1991-11-09', 1, '024091002004', '0945000304', 'Thạc sĩ', 'TP Bắc Giang, Tỉnh Bắc Giang', 0, 'Tiếng Trung - HSK 5', 'Chứng chỉ Lean Six Sigma Green Belt', 28000000.00, '2026-10-04 14:30:00.000000', 'Đang làm việc', 'DAUV004', 'NV013', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC005', 'Hoàng Văn Tiến', '1990-06-30', 1, '030090002005', '0945000305', 'Đại học', 'TP Hải Dương, Tỉnh Hải Dương', 1, 'Tiếng Anh - TOEIC 650', 'Chứng chỉ IPC-A-610 SMT', 24000000.00, '2026-10-05 08:20:00.000000', 'Đang làm việc', 'DAUV005', 'NV014', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC006', 'Vũ Thị Minh Nguyệt', '1989-09-14', 0, '001189002006', '0945000306', 'Thạc sĩ', 'Quận Hai Bà Trưng, TP Hà Nội', 0, 'Tiếng Trung - HSK 5', 'Chứng chỉ Quản trị Nhân sự SHRM-CP', 35000000.00, '2026-10-06 15:10:00.000000', 'Đang làm việc', 'DAUV006', 'NV012', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC007', 'Đỗ Mạnh Cường', '1993-01-27', 1, '033093002007', '0945000307', 'Đại học', 'TP Hưng Yên, Tỉnh Hưng Yên', 0, 'Tiếng Anh - IELTS 6.0', 'Chứng chỉ Huấn luyện viên ATVSLĐ', 21000000.00, '2026-10-07 09:40:00.000000', 'Sẵn sàng nhận việc', 'DAUV007', 'NV013', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC008', 'Bùi Thị Phương Thảo', '1996-05-05', 0, '034196002008', '0945000308', 'Đại học', 'TP Thái Bình, Tỉnh Thái Bình', 1, 'Tiếng Trung - HSK 4', 'Chứng chỉ SAP ERP Production', 19500000.00, '2026-10-08 13:50:00.000000', 'PV trượt', 'DAUV008', 'NV014', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC009', 'Ngô Đức Thắng', '1992-12-19', 1, '001092002009', '0945000309', 'Đại học', 'Huyện Đông Anh, TP Hà Nội', 0, 'Tiếng Nhật - JLPT N3', 'Chứng chỉ SolidWorks CSWP', 25000000.00, '2026-10-09 16:00:00.000000', 'Đang làm việc', 'DAUV009', 'NV017', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC010', 'Đặng Thị Kim Chi', '1995-07-03', 0, '036195002010', '0945000310', 'Đại học', 'TP Nam Định, Tỉnh Nam Định', 0, 'Tiếng Anh - IELTS 7.0', 'Chứng chỉ CIPS Supply Chain', 23000000.00, '2026-10-10 10:30:00.000000', 'Tạm nghỉ', 'DAUV010', 'NV011', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC011', 'Dương Hoàng Long', '1988-03-22', 1, '031088002011', '0945000311', 'Đại học', 'Quận Lê Chân, TP Hải Phòng', 0, 'Tiếng Anh - TOEIC 600', 'Chứng chỉ Vận hành Trạm biến áp', 27000000.00, '2026-10-11 08:45:00.000000', 'Đang làm việc', 'DAUV011', 'NV012', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC012', 'Nguyễn Thị Khánh Ly', '1997-10-11', 0, '019197002012', '0945000312', 'Đại học', 'TP Thái Nguyên, Tỉnh Thái Nguyên', 1, 'Tiếng Hàn - TOPIK 6', 'Chứng chỉ Phiên dịch Hội nghị', 24500000.00, '2026-10-12 14:15:00.000000', 'Đang làm việc', 'DAUV012', 'NV013', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC013', 'Trịnh Xuân Bách', '1994-04-08', 1, '001094002013', '0945000313', 'Đại học', 'Quận Nam Từ Liêm, TP Hà Nội', 0, 'Tiếng Anh - IELTS 6.5', 'Chứng chỉ ISTQB Foundation', 29000000.00, '2026-10-13 09:25:00.000000', 'Đang làm việc', 'DAUV013', 'NV017', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC014', 'Lý Văn Quang', '1990-08-16', 1, '026090002014', '0945000314', 'Đại học', 'TP Vĩnh Yên, Tỉnh Vĩnh Phúc', 0, 'Tiếng Anh - TOEIC 700', 'Chứng chỉ Quản trị Chuỗi cung ứng', 26500000.00, '2026-10-14 11:45:00.000000', 'Đã nghỉ việc', 'DAUV014', 'NV014', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC015', 'Phan Thị Thu Thủy', '1991-01-29', 0, '027191002015', '0945000315', 'Đại học', 'TP Từ Sơn, Tỉnh Bắc Ninh', 0, 'Tiếng Anh - TOEIC 680', 'Chứng chỉ Kế toán trưởng', 27500000.00, '2026-10-15 15:30:00.000000', 'Sẵn sàng nhận việc', 'DAUV002', 'NV011', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC016', 'Tạ Minh Quân', '1993-06-14', 1, '001093002016', '0945000316', 'Đại học', 'Quận Thanh Xuân, TP Hà Nội', 0, 'Tiếng Anh - TOEIC 750', 'Chứng chỉ CCNA, MCSA', 23500000.00, '2026-10-16 08:10:00.000000', 'Đang làm việc', 'DAUV016', 'NV012', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC017', 'Chu Thị Thanh Hương', '1996-11-20', 0, '025196002017', '0945000317', 'Đại học', 'TP Việt Trì, Tỉnh Phú Thọ', 1, 'Tiếng Anh - IELTS 7.0', 'Chứng chỉ Microsoft Power BI PL-300', 25000000.00, '2026-10-17 13:20:00.000000', 'Đang làm việc', 'DAUV017', 'NV013', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC018', 'Cao Xuân Trường', '1987-05-07', 1, '030087002018', '0945000318', 'Thạc sĩ', 'TP Chí Linh, Tỉnh Hải Dương', 0, 'Tiếng Anh - IELTS 6.5', 'Chứng chỉ Six Sigma Black Belt', 38000000.00, '2026-10-18 10:50:00.000000', 'PV trượt', 'DAUV018', 'NV014', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC019', 'Vương Thị Diệu Linh', '1995-09-02', 0, '001195002019', '0945000319', 'Đại học', 'Quận Đống Đa, TP Hà Nội', 0, 'Tiếng Nhật - JLPT N1', 'Chứng chỉ Thư ký Giám đốc', 26000000.00, '2026-10-19 14:40:00.000000', 'Đã nghỉ việc', 'DAUV019', 'NV017', 0, NULL, NULL);
INSERT INTO `nhan_su_cap_cao` (`ma_ho_so`, `ho_ten`, `ngay_sinh`, `gioi_tinh`, `so_cccd`, `so_dien_thoai`, `hoc_van`, `dia_chi_cccd`, `ktx`, `ngoai_ngu_trinh_do`, `chung_chi_chuyen_mon`, `muc_luong_mong_muon`, `ngay_tao`, `trang_thai`, `ma_du_an`, `ma_nhan_vien`, `da_xoa`, `cv_file_name`, `cv_file_path`) VALUES ('NSCC020', 'Đinh Hoàng Phúc', '1992-02-28', 1, '027092002020', '0945000320', 'Đại học', 'Thị xã Quế Võ, Tỉnh Bắc Ninh', 0, 'Tiếng Anh - TOEIC 720', 'Chứng chỉ Đo kiểm Âm học', 22500000.00, '2026-10-20 16:15:00.000000', 'Sẵn sàng nhận việc', NULL, 'NV011', 1, NULL, NULL);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV001', 'Nguyễn Văn Hùng', 'admin.hung', '12345678', '0912000101', 'ADMIN', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV002', 'Trần Thị Minh Thư', 'admin.thu', '12345678', '0912000102', 'ADMIN', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV003', 'Lê Hoàng Nam', 'ql.namlh', '12345678', '0912000103', 'LEADER', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV004', 'Phạm Thị Lan Anh', 'ql.lananhpt', '12345678', '0912000104', 'LEADER', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV005', 'Hoàng Đức Mạnh', 'td.manhhd', '12345678', '0983000105', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV006', 'Vũ Thị Hồng Nhung', 'td.nhungvth', '12345678', '0983000106', 'LEADER', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV007', 'Đỗ Quang Huy', 'td.huydq', '12345678', '0983000107', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV008', 'Bùi Thị Thanh Tâm', 'td.tambtt', '12345678', '0983000108', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV009', 'Ngô Tiến Dũng', 'td.dungnt', '12345678', '0983000109', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV010', 'Đặng Thị Thu Trang', 'td.trangdtt', '12345678', '0983000110', 'LEADER', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV011', 'Dương Văn Khánh', 'hr.khanhdv', '12345678', '0974000111', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV012', 'Nguyễn Thị Ngọc Ánh', 'hr.anhntn', '12345678', '0974000112', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV013', 'Trịnh Công Sơn', 'hr.sontc', '12345678', '0974000113', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV014', 'Lý Thị Mai Phương', 'hr.phuongltm', '12345678', '0974000114', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV015', 'Phan Văn Tuấn', 'td.tuanpv', '12345678', '0965000115', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV016', 'Tạ Thị Bích Ngọc', 'td.ngocttb', '12345678', '0965000116', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV017', 'Chu Văn Long', 'hr.longcv', '12345678', '0965000117', 'HR', 1, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV018', 'Cao Thị Hải Yến', 'td.yencth', '12345678', '0965000118', 'HR', 0, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV019', 'Vương Quốc Bảo', 'td.baovq', '12345678', '0965000119', 'HR', 0, 0);
INSERT INTO `users` (`ma_nhan_vien`, `ho_ten`, `ten_dang_nhap`, `mat_khau`, `so_dien_thoai`, `ma_vai_tro`, `trang_thai`, `da_xoa`) VALUES ('NV020', 'Đinh Thị Kim Oanh', 'hr.oanhdtk', '12345678', '0965000120', 'HR', 0, 1);

SET FOREIGN_KEY_CHECKS = 1;
