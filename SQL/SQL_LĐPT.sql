CREATE DATABASE Greentech;
GO

USE Greentech;
GO

-- 1. Bảng users (đã bỏ FK tới phan_quyen, phân quyền xử lý ở backend)
CREATE TABLE users (
    ma_nhan_vien    VARCHAR(20) PRIMARY KEY,
    ho_ten          NVARCHAR(100) NOT NULL,
    ten_dang_nhap   VARCHAR(50) NOT NULL UNIQUE,
    mat_khau        VARCHAR(255) NOT NULL,
    so_dien_thoai   VARCHAR(20) NULL,
    ma_vai_tro      VARCHAR(20) NULL,
    trang_thai      BIT NOT NULL DEFAULT 1, -- 1: Đang hoạt động | 0: Đã khóa
    da_xoa          BIT NOT NULL DEFAULT 0  -- 0: Chưa xóa | 1: Đã xóa mềm
);
GO

-- 2. Bảng nha_may
CREATE TABLE nha_may (
    ma_nha_may          VARCHAR(20) PRIMARY KEY,
    ten_nha_may         NVARCHAR(200) NOT NULL,
    khu_cong_nghiep     NVARCHAR(150) NULL,
    tinh_thanh_pho      NVARCHAR(100) NOT NULL,
    dia_chi_chi_tiet    NVARCHAR(300) NULL,
    nganh_nghe_san_xuat NVARCHAR(150) NULL,
    trang_thai_hop_tac  BIT NOT NULL DEFAULT 1, -- 1: Đang hợp tác | 0: Tạm ngưng
    da_xoa              BIT NOT NULL DEFAULT 0  -- 0: Chưa xóa | 1: Đã xóa mềm
);
GO

-- 3. Bảng du_an_cong_nhan
CREATE TABLE du_an_cong_nhan (
    ma_du_an        VARCHAR(20) PRIMARY KEY,
    ma_nha_may      VARCHAR(20) NOT NULL,
    ten_du_an       NVARCHAR(200) NOT NULL,
    hinh_thuc       BIT NOT NULL DEFAULT 1,
    mo_ta           NVARCHAR(MAX) NULL,
    yeu_cau         NVARCHAR(MAX) NULL,
    dau_moi_lien_he NVARCHAR(200) NULL,
    trang_thai      BIT NOT NULL DEFAULT 1, -- 1: Hoạt động | 0: Ngừng
    da_xoa          BIT NOT NULL DEFAULT 0, -- 0: Chưa xóa | 1: Đã xóa mềm

    CONSTRAINT FK_du_an_cong_nhan_nha_may FOREIGN KEY (ma_nha_may) REFERENCES nha_may(ma_nha_may)
);
GO

-- 4. Bảng du_an_ung_vien
CREATE TABLE du_an_ung_vien (
    ma_du_an        VARCHAR(20) PRIMARY KEY,
    ma_nha_may      VARCHAR(20) NOT NULL,
    ten_du_an       NVARCHAR(200) NOT NULL,
    mo_ta           NVARCHAR(MAX) NULL,
    yeu_cau         NVARCHAR(MAX) NULL,
    dau_moi_lien_he NVARCHAR(200) NULL,
    trang_thai      BIT NOT NULL DEFAULT 1, -- 1: Hoạt động | 0: Ngừng
    da_xoa          BIT NOT NULL DEFAULT 0, -- 0: Chưa xóa | 1: Đã xóa mềm

    CONSTRAINT FK_du_an_ung_vien_nha_may FOREIGN KEY (ma_nha_may) REFERENCES nha_may(ma_nha_may)
);
GO

-- 5. Bảng lao_dong_pho_thong
CREATE TABLE lao_dong_pho_thong (
    ma_ho_so        VARCHAR(20) PRIMARY KEY,
    ho_ten          NVARCHAR(120) NOT NULL,
    ngay_sinh       DATE NOT NULL,
    gioi_tinh       BIT NOT NULL DEFAULT 1,
    so_cccd         VARCHAR(20) NOT NULL UNIQUE,
    so_dien_thoai   VARCHAR(20) NOT NULL,
    hoc_van         NVARCHAR(20) NULL,
    dia_chi_cccd    NVARCHAR(300) NULL,
    ktx             BIT NOT NULL DEFAULT 1,
    ngay_tao        DATETIME2 NOT NULL DEFAULT GETDATE(),
    trang_thai      NVARCHAR(30) NOT NULL DEFAULT N'Sẵn sàng đi làm'
                    CHECK (trang_thai IN (N'Sẵn sàng đi làm', N'Đang làm việc', N'PV trượt', N'Tạm nghỉ', N'Đã nghỉ việc')),
    ma_du_an        VARCHAR(20) NULL,
    ma_nhan_vien    VARCHAR(20) NULL,
    da_xoa          BIT NOT NULL DEFAULT 0, -- 0: Chưa xóa | 1: Đã xóa mềm

    CONSTRAINT FK_ldpt_du_an FOREIGN KEY (ma_du_an) REFERENCES du_an_cong_nhan(ma_du_an),
    CONSTRAINT FK_ldpt_users   FOREIGN KEY (ma_nhan_vien) REFERENCES users(ma_nhan_vien)
);
GO

-- 6. Bảng nhan_su_cap_cao
CREATE TABLE nhan_su_cap_cao (
    ma_ho_so                VARCHAR(20) PRIMARY KEY,
    ho_ten                  NVARCHAR(120) NOT NULL,
    ngay_sinh               DATE NOT NULL,
    gioi_tinh               BIT NOT NULL DEFAULT 1,
    so_cccd                 VARCHAR(30) NOT NULL UNIQUE,
    so_dien_thoai           VARCHAR(20) NOT NULL,
    hoc_van                 NVARCHAR(50) NULL,
    dia_chi_cccd            NVARCHAR(300) NULL,
    ktx                     BIT NOT NULL DEFAULT 1,
    ngoai_ngu_trinh_do      NVARCHAR(200) NULL,
    chung_chi_chuyen_mon    NVARCHAR(200) NULL,
    muc_luong_mong_muon     DECIMAL(18, 2) NULL,
    ngay_tao                DATETIME2 NOT NULL DEFAULT GETDATE(),
    trang_thai              NVARCHAR(30) NOT NULL DEFAULT N'Sẵn sàng nhận việc'
                            CHECK (trang_thai IN (N'Sẵn sàng nhận việc', N'Đang làm việc', N'Tạm nghỉ', N'PV trượt', N'Đã nghỉ việc')),
    ma_du_an                VARCHAR(20) NULL,
    ma_nhan_vien            VARCHAR(20) NULL,
    da_xoa                  BIT NOT NULL DEFAULT 0, -- 0: Chưa xóa | 1: Đã xóa mềm

    CONSTRAINT FK_nscc_du_an_ung_vien FOREIGN KEY (ma_du_an) REFERENCES du_an_ung_vien(ma_du_an),
    CONSTRAINT FK_nscc_users          FOREIGN KEY (ma_nhan_vien) REFERENCES users(ma_nhan_vien)
);
GO

-- 7. Bảng lich_su_chinh_sua: Lưu toàn bộ lịch sử chỉnh sửa thông tin
CREATE TABLE lich_su_chinh_sua (
    id_log              BIGINT IDENTITY(1,1) PRIMARY KEY,
    ten_bang            VARCHAR(100) NOT NULL,          -- VD: 'lao_dong_pho_thong', 'nhan_su_cap_cao', 'users'
    ma_ban_ghi          VARCHAR(50) NOT NULL,           -- Khóa chính / mã của bản ghi bị tác động (VD: 'HS001', 'NV01')
    hanh_dong           VARCHAR(20) NOT NULL            -- 'INSERT', 'UPDATE', 'DELETE'
                        CHECK (hanh_dong IN ('INSERT', 'UPDATE', 'DELETE')),
    du_lieu_cu          NVARCHAR(MAX) NULL,           -- Snapshot JSON trước khi sửa/xóa
    du_lieu_moi         NVARCHAR(MAX) NULL,           -- Snapshot JSON sau khi thêm/sửa
    ghi_chu             NVARCHAR(500) NULL,           -- Tóm tắt các trường thay đổi nếu cần
    nguoi_thuc_hien     VARCHAR(20) NULL,             -- ma_nhan_vien thực hiện thao tác
    thoi_gian_sua       DATETIME2 NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_lich_su_chinh_sua_users FOREIGN KEY (nguoi_thuc_hien) REFERENCES users(ma_nhan_vien),
    CONSTRAINT CHK_lich_su_du_lieu_cu_json CHECK (du_lieu_cu IS NULL OR ISJSON(du_lieu_cu) = 1),
    CONSTRAINT CHK_lich_su_du_lieu_moi_json CHECK (du_lieu_moi IS NULL OR ISJSON(du_lieu_moi) = 1)
);
GO

-- Index phục vụ tra cứu nhanh toàn bộ lịch sử chỉnh sửa của 1 bản ghi theo thời gian
CREATE INDEX IX_lich_su_chinh_sua_ban_ghi
ON lich_su_chinh_sua (ten_bang, ma_ban_ghi, thoi_gian_sua DESC);
GO

-- ============================================================================
-- 1. BẢNG users (20 dòng)
-- Lưu ý: mat_khau mẫu đang dùng chuỗi hash BCrypt (mật khẩu gốc mẫu: 123456)
-- ============================================================================
INSERT INTO users (ma_nhan_vien, ho_ten, ten_dang_nhap, mat_khau, so_dien_thoai, ma_vai_tro, trang_thai, da_xoa)
VALUES
('NV001', N'Nguyễn Văn Hùng',      'admin.hung',      '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0912000101', 'ADMIN',     1, 0),
('NV002', N'Trần Thị Minh Thư',    'admin.thu',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0912000102', 'ADMIN',     1, 0),
('NV003', N'Lê Hoàng Nam',         'ql.namlh',        '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0912000103', 'MANAGER',   1, 0),
('NV004', N'Phạm Thị Lan Anh',     'ql.lananhpt',     '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0912000104', 'MANAGER',   1, 0),
('NV005', N'Hoàng Đức Mạnh',       'td.manhhd',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000105', 'RECRUITER', 1, 0),
('NV006', N'Vũ Thị Hồng Nhung',    'td.nhungvth',     '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000106', 'RECRUITER', 1, 0),
('NV007', N'Đỗ Quang Huy',         'td.huydq',        '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000107', 'RECRUITER', 1, 0),
('NV008', N'Bùi Thị Thanh Tâm',    'td.tambtt',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000108', 'RECRUITER', 1, 0),
('NV009', N'Ngô Tiến Dũng',        'td.dungnt',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000109', 'RECRUITER', 1, 0),
('NV010', N'Đặng Thị Thu Trang',   'td.trangdtt',     '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0983000110', 'RECRUITER', 1, 0),
('NV011', N'Dương Văn Khánh',      'hr.khanhdv',      '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0974000111', 'HR_STAFF',  1, 0),
('NV012', N'Nguyễn Thị Ngọc Ánh',  'hr.anhntn',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0974000112', 'HR_STAFF',  1, 0),
('NV013', N'Trịnh Công Sơn',       'hr.sontc',        '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0974000113', 'HR_STAFF',  1, 0),
('NV014', N'Lý Thị Mai Phương',    'hr.phuongltm',    '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0974000114', 'HR_STAFF',  1, 0),
('NV015', N'Phan Văn Tuấn',        'td.tuanpv',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000115', 'RECRUITER', 1, 0),
('NV016', N'Tạ Thị Bích Ngọc',     'td.ngocttb',      '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000116', 'RECRUITER', 1, 0),
('NV017', N'Chu Văn Long',         'hr.longcv',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000117', 'HR_STAFF',  1, 0),
('NV018', N'Cao Thị Hải Yến',      'td.yencth',       '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000118', 'RECRUITER', 0, 0),
('NV019', N'Vương Quốc Bảo',       'td.baovq',        '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000119', 'RECRUITER', 0, 0),
('NV020', N'Đinh Thị Kim Oanh',    'hr.oanhdtk',      '$2a$10$7EqJtq98hPqEX7fNZaFWoO5r5vV3lL1J3k6uK1l9vY8uZ9eX2bW1a', '0965000120', 'HR_STAFF',  0, 1);
GO

-- ============================================================================
-- 2. BẢNG nha_may (20 dòng)
-- ============================================================================
INSERT INTO nha_may (ma_nha_may, ten_nha_may, khu_cong_nghiep, tinh_thanh_pho, dia_chi_chi_tiet, nganh_nghe_san_xuat, trang_thai_hop_tac, da_xoa)
VALUES
('NM001', N'Công ty TNHH Samsung Electronics Việt Nam',        N'KCN Yên Phong',        N'Bắc Ninh',   N'Lô CN1, KCN Yên Phong, Xã Yên Trung, Huyện Yên Phong',              N'Sản xuất linh kiện và thiết bị điện tử',       1, 0),
('NM002', N'Công ty TNHH Samsung Display Việt Nam',            N'KCN Yên Phong',        N'Bắc Ninh',   N'Lô CN2, KCN Yên Phong, Huyện Yên Phong',                            N'Sản xuất màn hình OLED và linh kiện hiển thị', 1, 0),
('NM003', N'Công ty TNHH Canon Việt Nam - Nhà máy Quế Võ',     N'KCN Quế Võ',           N'Bắc Ninh',   N'Lô B1, KCN Quế Võ, Thị xã Quế Võ',                                  N'Sản xuất máy in và thiết bị văn phòng',        1, 0),
('NM004', N'Công ty TNHH Goertek Vina',                        N'KCN Quế Võ',           N'Bắc Ninh',   N'Lô N1, KCN Quế Võ mở rộng, Thị xã Quế Võ',                          N'Sản xuất thiết bị âm thanh và công nghệ cao',  1, 0),
('NM005', N'Công ty TNHH Foxconn Việt Nam (Fuhong)',           N'KCN Đình Trám',        N'Bắc Giang',  N'Lô B, KCN Đình Trám, Thị xã Việt Yên',                              N'Gia công bảng mạch và linh kiện điện tử',      1, 0),
('NM006', N'Công ty TNHH Luxshare-ICT Việt Nam',               N'KCN Quang Châu',       N'Bắc Giang',  N'Lô E, KCN Quang Châu, Thị xã Việt Yên',                             N'Sản xuất dây cáp, tai nghe và phụ kiện số',    1, 0),
('NM007', N'Công ty TNHH JA Solar Việt Nam',                   N'KCN Quang Châu',       N'Bắc Giang',  N'Lô G, KCN Quang Châu, Thị xã Việt Yên',                             N'Sản xuất tấm pin năng lượng mặt trời',         1, 0),
('NM008', N'Công ty TNHH Công nghệ Lens Việt Nam',             N'KCN Quang Châu',       N'Bắc Giang',  N'Lô R, KCN Quang Châu, Thị xã Việt Yên',                             N'Gia công mặt kính cường lực thiết bị điện tử', 1, 0),
('NM009', N'Công ty TNHH Panasonic Việt Nam',                  N'KCN Thăng Long',       N'Hà Nội',     N'Lô J1-J2, KCN Thăng Long, Huyện Đông Anh',                          N'Sản xuất thiết bị gia dụng và điện tử',        1, 0),
('NM010', N'Công ty TNHH Denso Việt Nam',                      N'KCN Thăng Long',       N'Hà Nội',     N'Lô E1, KCN Thăng Long, Huyện Đông Anh',                             N'Sản xuất linh kiện và phụ tùng ô tô',          1, 0),
('NM011', N'Công ty TNHH LG Display Việt Nam Hải Phòng',       N'KCN Tràng Duệ',        N'Hải Phòng',  N'Lô E, KCN Tràng Duệ, Huyện An Dương',                               N'Sản xuất mô-đun màn hình hiển thị',            1, 0),
('NM012', N'Công ty TNHH LG Innotek Việt Nam Hải Phòng',       N'KCN Tràng Duệ',        N'Hải Phòng',  N'Lô I, KCN Tràng Duệ, Huyện An Dương',                               N'Sản xuất mô-đun camera điện thoại',            1, 0),
('NM013', N'Công ty TNHH Pegatron Việt Nam',                   N'KCN DEEP C 2A',        N'Hải Phòng',  N'Lô CN3, KCN DEEP C 2A, Quận Hải An',                                N'Sản xuất thiết bị viễn thông và máy tính',     1, 0),
('NM014', N'Công ty TNHH Samsung Electronics Thái Nguyên',     N'KCN Yên Bình',         N'Thái Nguyên',N'KCN Yên Bình, TP Phổ Yên',                                          N'Lắp ráp điện thoại thông minh',                1, 0),
('NM015', N'Công ty TNHH Hansol Electronics Việt Nam',         N'KCN Yên Bình',         N'Thái Nguyên',N'Lô CN4, KCN Yên Bình, TP Phổ Yên',                                  N'Sản xuất bo mạch chủ và linh kiện điện thoại', 1, 0),
('NM016', N'Công ty TNHH Compal Việt Nam',                     N'KCN Bá Thiện',         N'Vĩnh Phúc',  N'Lô A1, KCN Bá Thiện, Huyện Bình Xuyên',                             N'Lắp ráp máy tính xách tay và thiết bị thông minh', 1, 0),
('NM017', N'Công ty TNHH Honda Việt Nam',                      N'KCN Phúc Thắng',       N'Vĩnh Phúc',  N'Phường Phúc Thắng, TP Phúc Yên',                                    N'Sản xuất và lắp ráp ô tô, xe máy',             1, 0),
('NM018', N'Công ty TNHH Công nghiệp Brother Việt Nam',        N'KCN Phúc Điền',        N'Hải Dương',  N'KCN Phúc Điền, Huyện Cẩm Giàng',                                    N'Sản xuất máy in và máy may công nghiệp',       1, 0),
('NM019', N'Công ty TNHH Kyocera Việt Nam',                    N'KCN Thăng Long II',    N'Hưng Yên',   N'Lô B2, KCN Thăng Long II, Thị xã Mỹ Hào',                           N'Sản xuất linh kiện gốm kỹ thuật và điện tử',   0, 0),
('NM020', N'Công ty TNHH Điện tử Foster Bắc Ninh',             N'KCN VSIP Bắc Ninh',    N'Bắc Ninh',   N'Số 23 Đường số 6, KCN VSIP, TP Từ Sơn',                             N'Sản xuất loa và tai nghe điện tử',             0, 1);
GO

-- ============================================================================
-- 3. BẢNG du_an_cong_nhan (20 dòng)
-- hinh_thuc: 1 = Chính thức | 0 = Thời vụ
-- ============================================================================
INSERT INTO du_an_cong_nhan (ma_du_an, ma_nha_may, ten_du_an, hinh_thuc, mo_ta, yeu_cau, dau_moi_lien_he, trang_thai, da_xoa)
VALUES
('DACN001', 'NM001', N'Tuyển 200 Công nhân lắp ráp điện thoại Q1',          1, N'Làm việc trong phòng sạch, lắp ráp linh kiện điện thoại theo dây chuyền.',            N'Nam/Nữ 18-35 tuổi, thị lực tốt, chấp nhận làm ca đêm.',              N'Ms. Hằng - 0913111001', 1, 0),
('DACN002', 'NM002', N'Tuyển 150 Công nhân kiểm tra màn hình OLED',         1, N'Kiểm tra ngoại quan màn hình bằng kính hiển vi và máy đo quang học.',                 N'Nữ 18-30 tuổi, không cận thị, cẩn thận, nhanh nhẹn.',                N'Mr. Kiên - 0913111002', 1, 0),
('DACN003', 'NM003', N'Tuyển 100 Công nhân lắp ráp máy in Canon',           1, N'Lắp ráp cơ khí nhẹ và đóng gói sản phẩm máy in văn phòng.',                           N'Nam/Nữ 18-38 tuổi, tốt nghiệp THCS trở lên, sức khỏe tốt.',          N'Ms. Thảo - 0913111003', 1, 0),
('DACN004', 'NM004', N'Tuyển 300 Công nhân sản xuất tai nghe Goertek',      0, N'Thời vụ 3 tháng, lắp ráp và kiểm thử tai nghe không dây.',                            N'Nam/Nữ 18-40 tuổi, có CCCD gốc, đi làm ngay.',                       N'Mr. Lâm - 0913111004',  1, 0),
('DACN005', 'NM005', N'Tuyển 250 Công nhân vận hành máy SMT Foxconn',       1, N'Vận hành máy dán linh kiện bề mặt SMT, kiểm tra bản mạch.',                           N'Nam/Nữ 18-35 tuổi, biết đọc chữ cái Latinh, chấp nhận đứng máy.',    N'Ms. Linh - 0913111005', 1, 0),
('DACN006', 'NM006', N'Tuyển 400 Công nhân thời vụ lắp ráp Luxshare',       0, N'Tăng cường sản lượng đơn hàng cuối năm, làm xoay ca ngày/đêm.',                       N'Nam/Nữ 18-42 tuổi, không yêu cầu kinh nghiệm.',                      N'Mr. Trung - 0913111006',1, 0),
('DACN007', 'NM007', N'Tuyển 120 Công nhân sản xuất tấm pin JA Solar',      1, N'Vận hành dây chuyền cắt, hàn và đóng khung tấm pin năng lượng mặt trời.',             N'Nam 18-38 tuổi, sức khỏe tốt, chịu được môi trường sản xuất.',       N'Ms. Mai - 0913111007',  1, 0),
('DACN008', 'NM008', N'Tuyển 180 Công nhân gia công kính Lens',             0, N'Đánh bóng, kiểm tra trầy xước và đóng gói mặt kính điện thoại.',                      N'Nam/Nữ 18-35 tuổi, không dị ứng hóa chất nhẹ.',                      N'Mr. Quân - 0913111008', 1, 0),
('DACN009', 'NM009', N'Tuyển 80 Công nhân lắp ráp đồ gia dụng Panasonic',   1, N'Lắp ráp linh kiện tủ lạnh, máy giặt trên dây chuyền bán tự động.',                    N'Nam/Nữ 18-35 tuổi, tốt nghiệp THPT.',                                N'Ms. Nga - 0913111009',  1, 0),
('DACN010', 'NM010', N'Tuyển 90 Công nhân cơ khí phụ tùng Denso',           1, N'Vận hành máy CNC bán tự động, kiểm tra chi tiết kim loại ô tô.',                      N'Nam 18-35 tuổi, ưu tiên có kinh nghiệm đứng máy cơ khí.',            N'Mr. Dũng - 0913111010', 1, 0),
('DACN011', 'NM011', N'Tuyển 220 Công nhân phòng sạch LG Display',          1, N'Sản xuất và kiểm tra chất lượng mô-đun màn hình TV và điện thoại.',                   N'Nam/Nữ 18-32 tuổi, không đeo kính, chấp nhận mặc đồ phòng sạch.',    N'Ms. Phương - 0913111011',1, 0),
('DACN012', 'NM012', N'Tuyển 160 Công nhân lắp ráp camera LG Innotek',      1, N'Thao tác lắp ráp mô-đun camera siêu nhỏ trong môi trường kiểm soát bụi.',             N'Nữ 18-30 tuổi, khéo tay, mắt 10/10.',                                N'Mr. Hải - 0913111012',  1, 0),
('DACN013', 'NM013', N'Tuyển 200 Công nhân đóng gói linh kiện Pegatron',    0, N'Đóng gói, dán tem mã vạch và phân loại thiết bị viễn thông.',                         N'Nam/Nữ 18-40 tuổi, chăm chỉ, có thể tăng ca.',                       N'Ms. Vân - 0913111013',  1, 0),
('DACN014', 'NM014', N'Tuyển 350 Công nhân lắp ráp Samsung Thái Nguyên',    1, N'Sản xuất và kiểm định chất lượng điện thoại xuất khẩu.',                              N'Nam/Nữ 18-35 tuổi, tốt nghiệp THPT trở lên.',                        N'Mr. Toàn - 0913111014', 1, 0),
('DACN015', 'NM015', N'Tuyển 140 Công nhân kiểm tra bo mạch Hansol',        0, N'Test chức năng bo mạch chủ trên máy kiểm thử tự động.',                               N'Nam/Nữ 18-35 tuổi, ưu tiên có kinh nghiệm điện tử.',                 N'Ms. Hà - 0913111015',   1, 0),
('DACN016', 'NM016', N'Tuyển 180 Công nhân lắp ráp laptop Compal',          1, N'Lắp ráp linh kiện máy tính xách tay và kiểm tra phần cứng.',                          N'Nam/Nữ 18-35 tuổi, biết sử dụng máy tính cơ bản.',                   N'Mr. Sơn - 0913111016',  1, 0),
('DACN017', 'NM017', N'Tuyển 70 Công nhân sơn và lắp ráp Honda',            1, N'Lắp ráp khung xe máy và kiểm tra chất lượng bề mặt sơn.',                             N'Nam 18-32 tuổi, cao trên 1m65, sức khỏe loại A.',                    N'Ms. Yến - 0913111017',  1, 0),
('DACN018', 'NM018', N'Tuyển 110 Công nhân lắp ráp máy may Brother',        1, N'Lắp ráp chi tiết cơ khí chính xác cho máy may gia đình.',                             N'Nam/Nữ 18-35 tuổi, tốt nghiệp THCS trở lên.',                        N'Mr. Đức - 0913111018',  1, 0),
('DACN019', 'NM019', N'Tuyển 60 Công nhân kiểm tra gốm kỹ thuật Kyocera',   0, N'Phân loại và đóng gói sản phẩm gốm linh kiện điện tử.',                               N'Nữ 18-38 tuổi, cẩn thận, không yêu cầu kinh nghiệm.',                N'Ms. Hoa - 0913111019',  0, 0),
('DACN020', 'NM020', N'Tuyển 90 Công nhân hàn mạch loa Foster',             0, N'Hàn linh kiện dây loa và kiểm tra âm thanh đầu ra.',                                  N'Nam/Nữ 18-35 tuổi, ưu tiên biết hàn chì.',                           N'Mr. Tuấn - 0913111020', 0, 1);
GO

-- ============================================================================
-- 4. BẢNG du_an_ung_vien (20 dòng)
-- ============================================================================
INSERT INTO du_an_ung_vien (ma_du_an, ma_nha_may, ten_du_an, mo_ta, yeu_cau, dau_moi_lien_he, trang_thai, da_xoa)
VALUES
('DAUV001', 'NM001', N'Tuyển Kỹ sư Tự động hóa PLC - Samsung Yên Phong',   N'Thiết kế, lập trình và bảo trì hệ thống dây chuyền tự động hóa.',                N'Đại học Tự động hóa/Cơ điện tử, thành thạo PLC Siemens/Mitsubishi, tiếng Anh TOEIC 650+.', N'Ms. Ngọc - 0904222001', 1, 0),
('DAUV002', 'NM002', N'Tuyển Kỹ sư Quản lý Chất lượng QA/QC',              N'Kiểm soát chất lượng quy trình sản xuất màn hình và xử lý khiếu nại khách hàng.', N'Đại học chuyên ngành kỹ thuật, tối thiểu 2 năm kinh nghiệm QA/QC, biết tiếng Hàn là lợi thế.', N'Mr. Minh - 0904222002', 1, 0),
('DAUV003', 'NM003', N'Tuyển Phiên dịch tiếng Nhật N2 sản xuất',           N'Biên phiên dịch tài liệu kỹ thuật và hỗ trợ chuyên gia Nhật Bản tại xưởng.',      N'Tốt nghiệp Đại học, chứng chỉ JLPT N2 trở lên, ưu tiên có kinh nghiệm nhà máy.',           N'Ms. Trang - 0904222003', 1, 0),
('DAUV004', 'NM004', N'Tuyển Kỹ sư Quy trình IE (Industrial Engineering)', N'Tối ưu hóa thao tác công nhân, cân bằng chuyền và tính toán định mức lao động.',  N'Đại học Quản lý công nghiệp/Kỹ thuật, thành thạo Excel, biết tiếng Trung HSK4+.',           N'Mr. Long - 0904222004', 1, 0),
('DAUV005', 'NM005', N'Tuyển Kỹ sư SMT cao cấp - Foxconn',                 N'Quản lý thông số máy dán chip SMT, phân tích lỗi hàn và cải tiến năng suất.',     N'Cao đẳng/Đại học Điện tử, tối thiểu 3 năm kinh nghiệm vận hành dây chuyền SMT.',            N'Ms. Huyền - 0904222005', 1, 0),
('DAUV006', 'NM006', N'Tuyển Trưởng phòng Nhân sự C&B - Luxshare',         N'Xây dựng chính sách lương thưởng, bảo hiểm và quản lý chấm công cho 5000+ nhân sự.',N'Đại học QTNL/Luật, 4 năm kinh nghiệm vị trí tương đương, tiếng Trung giao tiếp tốt.',      N'Mr. Cường - 0904222006', 1, 0),
('DAUV007', 'NM007', N'Tuyển Kỹ sư An toàn Môi trường HSE',                N'Giám sát an toàn lao động, PCCC và tuân thủ tiêu chuẩn ISO 14001/45001.',         N'Đại học Bảo hộ lao động/Môi trường, có chứng chỉ huấn luyện ATVSLĐ.',                       N'Ms. Dung - 0904222007', 1, 0),
('DAUV008', 'NM008', N'Tuyển Chuyên viên Kế hoạch Sản xuất (PMC)',         N'Lập kế hoạch sản xuất tuần/tháng, theo dõi tiến độ nguyên vật liệu và xuất hàng.',N'Đại học Kinh tế/Chuỗi cung ứng, thành thạo ERP/SAP và tiếng Trung HSK4.',                   N'Mr. Thành - 0904222008', 1, 0),
('DAUV009', 'NM009', N'Tuyển Kỹ sư Cơ khí Khuôn mẫu - Panasonic',          N'Thiết kế, bảo dưỡng khuôn ép nhựa và cải tiến đồ gá sản xuất.',                   N'Đại học Cơ khí chế tạo máy, thành thạo AutoCAD, SolidWorks hoặc NX.',                       N'Ms. Anh - 0904222009', 1, 0),
('DAUV010', 'NM010', N'Tuyển Chuyên viên Mua hàng (Purchasing)',           N'Tìm kiếm nhà cung cấp nội địa, đàm phán giá và quản lý hợp đồng cung ứng.',       N'Đại học Ngoại thương/Kinh tế, tiếng Anh hoặc tiếng Nhật giao tiếp tốt.',                    N'Mr. Việt - 0904222010', 1, 0),
('DAUV011', 'NM011', N'Tuyển Kỹ sư Hệ thống Điện - Cơ điện (Utility)',     N'Quản lý vận hành trạm biến áp, hệ thống HVAC và khí nén toàn nhà máy.',           N'Đại học Điện công nghiệp/Nhiệt lạnh, có kinh nghiệm bảo trì nhà máy phòng sạch.',           N'Ms. Loan - 0904222011', 1, 0),
('DAUV012', 'NM012', N'Tuyển Thông dịch viên tiếng Hàn TOPIK 5',           N'Phiên dịch các cuộc họp ban giám đốc và dịch tài liệu quản trị sản xuất.',        N'Đại học Ngôn ngữ Hàn, chứng chỉ TOPIK 5 trở lên, tác phong chuyên nghiệp.',                 N'Mr. Tùng - 0904222012', 1, 0),
('DAUV013', 'NM013', N'Tuyển Kỹ sư Phần mềm Nhúng / Test Automation',      N'Phát triển phần mềm kiểm thử tự động cho các bo mạch viễn thông.',                N'Đại học CNTT/Điện tử viễn thông, thành thạo C/C++, Python, tiếng Anh đọc hiểu tốt.',        N'Ms. Chi - 0904222013', 1, 0),
('DAUV014', 'NM014', N'Tuyển Quản lý Kho vận và Logistics',                N'Điều phối nhập xuất kho linh kiện, tối ưu tồn kho và quản lý đội ngũ kho.',       N'Đại học Logistics/Quản trị kinh doanh, 3 năm kinh nghiệm quản lý kho sản xuất.',            N'Mr. Đạt - 0904222014', 1, 0),
('DAUV015', 'NM015', N'Tuyển Kế toán Tổng hợp kiêm Giá thành',             N'Tính giá thành sản phẩm, lập báo cáo tài chính và quyết toán thuế nhà máy FDI.',  N'Đại học Kế toán/Kiểm toán, có chứng chỉ Kế toán trưởng là lợi thế.',                        N'Ms. Nhàn - 0904222015', 1, 0),
('DAUV016', 'NM016', N'Tuyển Kỹ sư Công nghệ Thông tin (IT System)',       N'Quản trị hệ thống mạng LAN/WAN, máy chủ MES và hỗ trợ vận hành dây chuyền.',      N'Đại học CNTT, có chứng chỉ CCNA/MCSA, kinh nghiệm hệ thống mạng doanh nghiệp.',             N'Mr. Phong - 0904222016', 1, 0),
('DAUV017', 'NM017', N'Tuyển Chuyên viên Phân tích Dữ liệu Sản xuất',      N'Xây dựng dashboard Power BI theo dõi OEE, tỷ lệ lỗi và năng suất dây chuyền.',    N'Đại học Khoa học dữ liệu/CNTT, thành thạo SQL, Python, Power BI.',                          N'Ms. Quyên - 0904222017', 1, 0),
('DAUV018', 'NM018', N'Tuyển Kỹ sư Cải tiến Lean / Six Sigma',             N'Triển khai các dự án Kaizen, giảm lãng phí và nâng cao chất lượng sản xuất.',     N'Đại học Kỹ thuật, có chứng chỉ Six Sigma Green Belt trở lên.',                              N'Mr. Hiếu - 0904222018', 1, 0),
('DAUV019', 'NM019', N'Tuyển Trợ lý Giám đốc sản xuất tiếng Nhật',         N'Hỗ trợ điều phối lịch trình, tổng hợp báo cáo và kết nối các phòng ban.',         N'Đại học, JLPT N2 trở lên, kỹ năng giao tiếp và xử lý tình huống tốt.',                      N'Ms. Hạnh - 0904222019', 0, 0),
('DAUV020', 'NM020', N'Tuyển Kỹ sư Thiết kế Âm thanh (Acoustic)',          N'Nghiên cứu, đo kiểm đặc tính âm học cho các dòng loa và tai nghe mới.',           N'Đại học Vật lý kỹ thuật/Điện tử, có kinh nghiệm phòng đo âm thanh.',                         N'Mr. Bình - 0904222020', 0, 1);
GO

-- ============================================================================
-- 5. BẢNG lao_dong_pho_thong (20 dòng)
-- trang_thai hợp lệ: 'Sẵn sàng đi làm', 'Đang làm việc', 'PV trượt', 'Tạm nghỉ', 'Đã nghỉ việc'
-- ============================================================================
INSERT INTO lao_dong_pho_thong (ma_ho_so, ho_ten, ngay_sinh, gioi_tinh, so_cccd, so_dien_thoai, hoc_van, dia_chi_cccd, ktx, ngay_tao, trang_thai, ma_du_an, ma_nhan_vien, da_xoa)
VALUES
('LDPT001', N'Nguyễn Văn An',       '1998-03-15', 1, '024098001001', '0381000201', N'THPT',      N'Xã Tân Dĩnh, Huyện Lạng Giang, Bắc Giang',         1, '2026-10-01 08:30:00', N'Đang làm việc',    'DACN001', 'NV005', 0),
('LDPT002', N'Trần Thị Bích',       '2000-07-22', 0, '027200001002', '0381000202', N'THPT',      N'Xã Yên Trung, Huyện Yên Phong, Bắc Ninh',          0, '2026-10-02 09:15:00', N'Đang làm việc',    'DACN002', 'NV006', 0),
('LDPT003', N'Lê Văn Cường',        '1995-11-05', 1, '038095001003', '0381000203', N'THCS',      N'Xã Quảng Xương, Huyện Quảng Xương, Thanh Hóa',     1, '2026-10-03 10:00:00', N'Sẵn sàng đi làm',  'DACN003', 'NV005', 0),
('LDPT004', N'Phạm Thị Dung',       '2001-01-18', 0, '040201001004', '0381000204', N'THPT',      N'Xã Diễn Châu, Huyện Diễn Châu, Nghệ An',           1, '2026-10-04 14:20:00', N'Đang làm việc',    'DACN004', 'NV007', 0),
('LDPT005', N'Hoàng Minh Đức',      '1999-05-30', 1, '019099001005', '0381000205', N'Trung cấp', N'Phường Ba Hàng, TP Phổ Yên, Thái Nguyên',          0, '2026-10-05 08:45:00', N'Đang làm việc',    'DACN005', 'NV008', 0),
('LDPT006', N'Vũ Thị Hà',           '2002-09-12', 0, '034202001006', '0381000206', N'THPT',      N'Xã Đông Hưng, Huyện Đông Hưng, Thái Bình',         1, '2026-10-06 11:10:00', N'Sẵn sàng đi làm',  'DACN006', 'NV006', 0),
('LDPT007', N'Đỗ Văn Hải',          '1996-12-03', 1, '036096001007', '0381000207', N'THPT',      N'Xã Hải Hậu, Huyện Hải Hậu, Nam Định',              1, '2026-10-07 15:00:00', N'Đang làm việc',    'DACN007', 'NV009', 0),
('LDPT008', N'Bùi Thị Hằng',        '2003-04-25', 0, '025203001008', '0381000208', N'THPT',      N'Xã Thanh Sơn, Huyện Thanh Sơn, Phú Thọ',           1, '2026-10-08 09:30:00', N'PV trượt',         'DACN008', 'NV010', 0),
('LDPT009', N'Ngô Văn Hiếu',        '1997-08-19', 1, '030097001009', '0381000209', N'Trung cấp', N'Xã Cẩm Giàng, Huyện Cẩm Giàng, Hải Dương',         0, '2026-10-09 13:45:00', N'Đang làm việc',    'DACN009', 'NV005', 0),
('LDPT010', N'Đặng Thị Hoa',        '2000-02-14', 0, '033200001010', '0381000210', N'THPT',      N'Xã Khoái Châu, Huyện Khoái Châu, Hưng Yên',        1, '2026-10-10 16:20:00', N'Tạm nghỉ',         'DACN010', 'NV007', 0),
('LDPT011', N'Dương Văn Hùng',      '1994-06-28', 1, '020094001011', '0381000211', N'THCS',      N'Xã Hữu Lũng, Huyện Hữu Lũng, Lạng Sơn',            1, '2026-10-11 08:15:00', N'Đang làm việc',    'DACN011', 'NV008', 0),
('LDPT012', N'Nguyễn Thị Lan',      '2004-10-09', 0, '022204001012', '0381000212', N'THPT',      N'Xã Đông Triều, Thị xã Đông Triều, Quảng Ninh',     1, '2026-10-12 10:40:00', N'Đang làm việc',    'DACN012', 'NV009', 0),
('LDPT013', N'Trịnh Văn Lợi',       '1993-01-21', 1, '037093001013', '0381000213', N'THCS',      N'Xã Yên Mô, Huyện Yên Mô, Ninh Bình',               1, '2026-10-13 14:05:00', N'Đã nghỉ việc',     'DACN013', 'NV010', 0),
('LDPT014', N'Lý Thị Mai',          '2001-11-17', 0, '008201001014', '0381000214', N'THPT',      N'Xã Sơn Dương, Huyện Sơn Dương, Tuyên Quang',       1, '2026-10-14 09:00:00', N'Đang làm việc',    'DACN014', 'NV015', 0),
('LDPT015', N'Phan Văn Nam',        '1999-04-04', 1, '015099001015', '0381000215', N'Cao đẳng',  N'Xã Văn Yên, Huyện Văn Yên, Yên Bái',               1, '2026-10-15 11:30:00', N'Sẵn sàng đi làm',  NULL,      'NV016', 0),
('LDPT016', N'Tạ Thị Nga',          '1998-07-08', 0, '026298001016', '0381000216', N'THPT',      N'Xã Bình Xuyên, Huyện Bình Xuyên, Vĩnh Phúc',       0, '2026-10-16 15:45:00', N'Đang làm việc',    'DACN016', 'NV015', 0),
('LDPT017', N'Chu Văn Phong',       '1996-09-29', 1, '017096001017', '0381000217', N'Trung cấp', N'Xã Lương Sơn, Huyện Lương Sơn, Hòa Bình',          1, '2026-10-17 08:50:00', N'Đang làm việc',    'DACN017', 'NV005', 0),
('LDPT018', N'Cao Thị Quỳnh',       '2002-12-11', 0, '035202001018', '0381000218', N'THPT',      N'Xã Duy Tiên, Thị xã Duy Tiên, Hà Nam',             1, '2026-10-18 13:15:00', N'PV trượt',         'DACN018', 'NV006', 0),
('LDPT019', N'Vương Văn Sơn',       '1995-05-02', 1, '010095001019', '0381000219', N'THCS',      N'Xã Bảo Thắng, Huyện Bảo Thắng, Lào Cai',           1, '2026-10-19 16:00:00', N'Đã nghỉ việc',     'DACN019', 'NV016', 0),
('LDPT020', N'Đinh Thị Thảo',       '2000-08-23', 0, '004200001020', '0381000220', N'THPT',      N'Xã Hòa An, Huyện Hòa An, Cao Bằng',                1, '2026-10-20 10:20:00', N'Sẵn sàng đi làm',  NULL,      'NV007', 1);
GO

-- ============================================================================
-- 6. BẢNG nhan_su_cap_cao (20 dòng)
-- trang_thai hợp lệ: 'Sẵn sàng nhận việc', 'Đang làm việc', 'Tạm nghỉ', 'PV trượt', 'Đã nghỉ việc'
-- ============================================================================
INSERT INTO nhan_su_cap_cao (ma_ho_so, ho_ten, ngay_sinh, gioi_tinh, so_cccd, so_dien_thoai, hoc_van, dia_chi_cccd, ktx, ngoai_ngu_trinh_do, chung_chi_chuyen_mon, muc_luong_mong_muon, ngay_tao, trang_thai, ma_du_an, ma_nhan_vien, da_xoa)
VALUES
('NSCC001', N'Nguyễn Tuấn Anh',     '1992-04-12', 1, '001092002001', '0945000301', N'Đại học',  N'Quận Cầu Giấy, TP Hà Nội',             0, N'Tiếng Anh - TOEIC 780',       N'Chứng chỉ PLC Siemens S7-1500',      26000000.00, '2026-10-01 09:00:00', N'Đang làm việc',      'DAUV001', 'NV011', 0),
('NSCC002', N'Trần Thị Thu Hà',     '1994-08-25', 0, '027194002002', '0945000302', N'Đại học',  N'TP Bắc Ninh, Tỉnh Bắc Ninh',           0, N'Tiếng Hàn - TOPIK 4',         N'Chứng chỉ ISO 9001:2015 Lead Auditor',22000000.00, '2026-10-02 10:15:00', N'Đang làm việc',      'DAUV002', 'NV012', 0),
('NSCC003', N'Lê Thị Ngọc Mai',     '1995-02-18', 0, '031195002003', '0945000303', N'Đại học',  N'Quận Ngô Quyền, TP Hải Phòng',         1, N'Tiếng Nhật - JLPT N2',        N'Chứng chỉ Biên phiên dịch thương mại',20000000.00, '2026-10-03 11:00:00', N'Sẵn sàng nhận việc', 'DAUV003', 'NV011', 0),
('NSCC004', N'Phạm Quốc Khánh',     '1991-11-09', 1, '024091002004', '0945000304', N'Thạc sĩ',  N'TP Bắc Giang, Tỉnh Bắc Giang',         0, N'Tiếng Trung - HSK 5',         N'Chứng chỉ Lean Six Sigma Green Belt', 28000000.00, '2026-10-04 14:30:00', N'Đang làm việc',      'DAUV004', 'NV013', 0),
('NSCC005', N'Hoàng Văn Tiến',      '1990-06-30', 1, '030090002005', '0945000305', N'Đại học',  N'TP Hải Dương, Tỉnh Hải Dương',         1, N'Tiếng Anh - TOEIC 650',       N'Chứng chỉ IPC-A-610 SMT',            24000000.00, '2026-10-05 08:20:00', N'Đang làm việc',      'DAUV005', 'NV014', 0),
('NSCC006', N'Vũ Thị Minh Nguyệt',  '1989-09-14', 0, '001189002006', '0945000306', N'Thạc sĩ',  N'Quận Hai Bà Trưng, TP Hà Nội',         0, N'Tiếng Trung - HSK 5',         N'Chứng chỉ Quản trị Nhân sự SHRM-CP', 35000000.00, '2026-10-06 15:10:00', N'Đang làm việc',      'DAUV006', 'NV012', 0),
('NSCC007', N'Đỗ Mạnh Cường',       '1993-01-27', 1, '033093002007', '0945000307', N'Đại học',  N'TP Hưng Yên, Tỉnh Hưng Yên',           0, N'Tiếng Anh - IELTS 6.0',       N'Chứng chỉ Huấn luyện viên ATVSLĐ',   21000000.00, '2026-10-07 09:40:00', N'Sẵn sàng nhận việc', 'DAUV007', 'NV013', 0),
('NSCC008', N'Bùi Thị Phương Thảo', '1996-05-05', 0, '034196002008', '0945000308', N'Đại học',  N'TP Thái Bình, Tỉnh Thái Bình',         1, N'Tiếng Trung - HSK 4',         N'Chứng chỉ SAP ERP Production',       19500000.00, '2026-10-08 13:50:00', N'PV trượt',           'DAUV008', 'NV014', 0),
('NSCC009', N'Ngô Đức Thắng',       '1992-12-19', 1, '001092002009', '0945000309', N'Đại học',  N'Huyện Đông Anh, TP Hà Nội',            0, N'Tiếng Nhật - JLPT N3',        N'Chứng chỉ SolidWorks CSWP',          25000000.00, '2026-10-09 16:00:00', N'Đang làm việc',      'DAUV009', 'NV017', 0),
('NSCC010', N'Đặng Thị Kim Chi',    '1995-07-03', 0, '036195002010', '0945000310', N'Đại học',  N'TP Nam Định, Tỉnh Nam Định',           0, N'Tiếng Anh - IELTS 7.0',       N'Chứng chỉ CIPS Supply Chain',        23000000.00, '2026-10-10 10:30:00', N'Tạm nghỉ',           'DAUV010', 'NV011', 0),
('NSCC011', N'Dương Hoàng Long',    '1988-03-22', 1, '031088002011', '0945000311', N'Đại học',  N'Quận Lê Chân, TP Hải Phòng',           0, N'Tiếng Anh - TOEIC 600',       N'Chứng chỉ Vận hành Trạm biến áp',    27000000.00, '2026-10-11 08:45:00', N'Đang làm việc',      'DAUV011', 'NV012', 0),
('NSCC012', N'Nguyễn Thị Khánh Ly', '1997-10-11', 0, '019197002012', '0945000312', N'Đại học',  N'TP Thái Nguyên, Tỉnh Thái Nguyên',     1, N'Tiếng Hàn - TOPIK 6',         N'Chứng chỉ Phiên dịch Hội nghị',      24500000.00, '2026-10-12 14:15:00', N'Đang làm việc',      'DAUV012', 'NV013', 0),
('NSCC013', N'Trịnh Xuân Bách',     '1994-04-08', 1, '001094002013', '0945000313', N'Đại học',  N'Quận Nam Từ Liêm, TP Hà Nội',          0, N'Tiếng Anh - IELTS 6.5',       N'Chứng chỉ ISTQB Foundation',         29000000.00, '2026-10-13 09:25:00', N'Đang làm việc',      'DAUV013', 'NV017', 0),
('NSCC014', N'Lý Văn Quang',        '1990-08-16', 1, '026090002014', '0945000314', N'Đại học',  N'TP Vĩnh Yên, Tỉnh Vĩnh Phúc',          0, N'Tiếng Anh - TOEIC 700',       N'Chứng chỉ Quản trị Chuỗi cung ứng',  26500000.00, '2026-10-14 11:45:00', N'Đã nghỉ việc',       'DAUV014', 'NV014', 0),
('NSCC015', N'Phan Thị Thu Thủy',   '1991-01-29', 0, '027191002015', '0945000315', N'Đại học',  N'TP Từ Sơn, Tỉnh Bắc Ninh',             0, N'Tiếng Anh - TOEIC 680',       N'Chứng chỉ Kế toán trưởng',           27500000.00, '2026-10-15 15:30:00', N'Sẵn sàng nhận việc', NULL,      'NV011', 0),
('NSCC016', N'Tạ Minh Quân',        '1993-06-14', 1, '001093002016', '0945000316', N'Đại học',  N'Quận Thanh Xuân, TP Hà Nội',           0, N'Tiếng Anh - TOEIC 750',       N'Chứng chỉ CCNA, MCSA',               23500000.00, '2026-10-16 08:10:00', N'Đang làm việc',      'DAUV016', 'NV012', 0),
('NSCC017', N'Chu Thị Thanh Hương', '1996-11-20', 0, '025196002017', '0945000317', N'Đại học',  N'TP Việt Trì, Tỉnh Phú Thọ',            1, N'Tiếng Anh - IELTS 7.0',       N'Chứng chỉ Microsoft Power BI PL-300',25000000.00, '2026-10-17 13:20:00', N'Đang làm việc',      'DAUV017', 'NV013', 0),
('NSCC018', N'Cao Xuân Trường',     '1987-05-07', 1, '030087002018', '0945000318', N'Thạc sĩ',  N'TP Chí Linh, Tỉnh Hải Dương',          0, N'Tiếng Anh - IELTS 6.5',       N'Chứng chỉ Six Sigma Black Belt',     38000000.00, '2026-10-18 10:50:00', N'PV trượt',           'DAUV018', 'NV014', 0),
('NSCC019', N'Vương Thị Diệu Linh', '1995-09-02', 0, '001195002019', '0945000319', N'Đại học',  N'Quận Đống Đa, TP Hà Nội',              0, N'Tiếng Nhật - JLPT N1',        N'Chứng chỉ Thư ký Giám đốc',          26000000.00, '2026-10-19 14:40:00', N'Đã nghỉ việc',       'DAUV019', 'NV017', 0),
('NSCC020', N'Đinh Hoàng Phúc',     '1992-02-28', 1, '027092002020', '0945000320', N'Đại học',  N'Thị xã Quế Võ, Tỉnh Bắc Ninh',         0, N'Tiếng Anh - TOEIC 720',       N'Chứng chỉ Đo kiểm Âm học',           22500000.00, '2026-10-20 16:15:00', N'Sẵn sàng nhận việc', NULL,      'NV011', 1);
GO

-- ============================================================================
-- 7. BẢNG lich_su_chinh_sua (20 dòng)
-- id_log tự tăng (IDENTITY), du_lieu_cu / du_lieu_moi là JSON hợp lệ hoặc NULL
-- ============================================================================
INSERT INTO lich_su_chinh_sua (ten_bang, ma_ban_ghi, hanh_dong, du_lieu_cu, du_lieu_moi, ghi_chu, nguoi_thuc_hien, thoi_gian_sua)
VALUES
('users',              'NV005',   'INSERT', NULL, N'{"ma_nhan_vien":"NV005","ho_ten":"Hoàng Đức Mạnh","ma_vai_tro":"RECRUITER","trang_thai":1}', N'Tạo mới tài khoản nhân viên tuyển dụng', 'NV001', '2026-10-01 08:00:00'),
('users',              'NV018',   'UPDATE', N'{"trang_thai":1}', N'{"trang_thai":0}', N'Khóa tài khoản do nhân viên tạm nghỉ chế độ', 'NV001', '2026-10-02 09:30:00'),
('users',              'NV020',   'DELETE', N'{"da_xoa":0,"trang_thai":1}', N'{"da_xoa":1,"trang_thai":0}', N'Xóa mềm tài khoản nhân viên đã nghỉ việc', 'NV002', '2026-10-03 10:15:00'),
('nha_may',            'NM001',   'INSERT', NULL, N'{"ma_nha_may":"NM001","ten_nha_may":"Công ty TNHH Samsung Electronics Việt Nam","tinh_thanh_pho":"Bắc Ninh"}', N'Thêm mới đối tác nhà máy Samsung Yên Phong', 'NV003', '2026-10-04 08:45:00'),
('nha_may',            'NM019',   'UPDATE', N'{"trang_thai_hop_tac":1}', N'{"trang_thai_hop_tac":0}', N'Cập nhật tạm ngưng hợp tác quý IV', 'NV003', '2026-10-05 14:00:00'),
('nha_may',            'NM020',   'DELETE', N'{"da_xoa":0,"trang_thai_hop_tac":1}', N'{"da_xoa":1,"trang_thai_hop_tac":0}', N'Xóa mềm nhà máy đã chấm dứt hợp đồng', 'NV004', '2026-10-06 16:20:00'),
('du_an_cong_nhan',    'DACN001', 'INSERT', NULL, N'{"ma_du_an":"DACN001","ma_nha_may":"NM001","hinh_thuc":1,"trang_thai":1}', N'Mở dự án tuyển 200 công nhân lắp ráp Samsung', 'NV003', '2026-10-07 09:00:00'),
('du_an_cong_nhan',    'DACN004', 'UPDATE', N'{"dau_moi_lien_he":"Mr. Lâm - 0913111000"}', N'{"dau_moi_lien_he":"Mr. Lâm - 0913111004"}', N'Cập nhật số điện thoại đầu mối Goertek', 'NV004', '2026-10-08 11:10:00'),
('du_an_cong_nhan',    'DACN020', 'DELETE', N'{"da_xoa":0,"trang_thai":1}', N'{"da_xoa":1,"trang_thai":0}', N'Xóa mềm dự án đã đóng của Foster', 'NV004', '2026-10-09 15:40:00'),
('du_an_ung_vien',     'DAUV001', 'INSERT', NULL, N'{"ma_du_an":"DAUV001","ma_nha_may":"NM001","ten_du_an":"Tuyển Kỹ sư Tự động hóa PLC - Samsung Yên Phong"}', N'Tạo mới dự án tuyển kỹ sư tự động hóa', 'NV003', '2026-10-10 08:30:00'),
('du_an_ung_vien',     'DAUV019', 'UPDATE', N'{"trang_thai":1}', N'{"trang_thai":0}', N'Đóng dự án do đã tuyển đủ vị trí', 'NV004', '2026-10-11 13:25:00'),
('du_an_ung_vien',     'DAUV020', 'DELETE', N'{"da_xoa":0}', N'{"da_xoa":1}', N'Xóa mềm dự án ứng viên hết hiệu lực', 'NV003', '2026-10-12 17:00:00'),
('lao_dong_pho_thong', 'LDPT001', 'INSERT', NULL, N'{"ma_ho_so":"LDPT001","ho_ten":"Nguyễn Văn An","trang_thai":"Sẵn sàng đi làm","ma_du_an":"DACN001"}', N'Tiếp nhận hồ sơ lao động phổ thông mới', 'NV005', '2026-10-13 09:10:00'),
('lao_dong_pho_thong', 'LDPT001', 'UPDATE', N'{"trang_thai":"Sẵn sàng đi làm"}', N'{"trang_thai":"Đang làm việc"}', N'Ứng viên đã nhận việc tại Samsung Yên Phong', 'NV005', '2026-10-14 10:00:00'),
('lao_dong_pho_thong', 'LDPT008', 'UPDATE', N'{"trang_thai":"Sẵn sàng đi làm"}', N'{"trang_thai":"PV trượt"}', N'Cập nhật kết quả phỏng vấn trượt bài test thị lực', 'NV010', '2026-10-15 14:50:00'),
('lao_dong_pho_thong', 'LDPT020', 'DELETE', N'{"da_xoa":0}', N'{"da_xoa":1}', N'Xóa mềm hồ sơ trùng lặp theo yêu cầu ứng viên', 'NV007', '2026-10-16 16:30:00'),
('nhan_su_cap_cao',    'NSCC001', 'INSERT', NULL, N'{"ma_ho_so":"NSCC001","ho_ten":"Nguyễn Tuấn Anh","muc_luong_mong_muon":26000000,"trang_thai":"Sẵn sàng nhận việc"}', N'Thêm mới hồ sơ kỹ sư PLC', 'NV011', '2026-10-17 08:20:00'),
('nhan_su_cap_cao',    'NSCC001', 'UPDATE', N'{"trang_thai":"Sẵn sàng nhận việc"}', N'{"trang_thai":"Đang làm việc"}', N'Ứng viên đã ký hợp đồng chính thức', 'NV011', '2026-10-18 11:05:00'),
('nhan_su_cap_cao',    'NSCC010', 'UPDATE', N'{"trang_thai":"Đang làm việc","muc_luong_mong_muon":22000000}', N'{"trang_thai":"Tạm nghỉ","muc_luong_mong_muon":23000000}', N'Cập nhật trạng thái tạm nghỉ và mức lương mong muốn', 'NV011', '2026-10-19 15:15:00'),
('nhan_su_cap_cao',    'NSCC020', 'DELETE', N'{"da_xoa":0}', N'{"da_xoa":1}', N'Xóa mềm hồ sơ nhân sự cấp cao không còn nhu cầu tìm việc', 'NV011', '2026-10-20 16:45:00');
GO