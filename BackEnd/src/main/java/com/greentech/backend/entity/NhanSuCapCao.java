package com.greentech.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "nhan_su_cap_cao")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NhanSuCapCao {

    @Id
    @Column(name = "ma_ho_so", length = 20, nullable = false)
    private String maHoSo;

    @Column(name = "ho_ten", nullable = false, length = 120, columnDefinition = "NVARCHAR(120)")
    private String hoTen;

    @Column(name = "ngay_sinh", nullable = false)
    private LocalDate ngaySinh;

    @Builder.Default
    @Column(name = "gioi_tinh", nullable = false)
    private Boolean gioiTinh = true;

    @Column(name = "so_cccd", nullable = false, unique = true, length = 30)
    private String soCccd;

    @Column(name = "so_dien_thoai", nullable = false, length = 20)
    private String soDienThoai;

    @Column(name = "hoc_van", length = 50, columnDefinition = "NVARCHAR(50)")
    private String hocVan;

    @Column(name = "dia_chi_cccd", length = 300, columnDefinition = "NVARCHAR(300)")
    private String diaChiCccd;

    @Builder.Default
    @Column(name = "ktx", nullable = false)
    private Boolean ktx = true;

    @Column(name = "ngoai_ngu_trinh_do", length = 200, columnDefinition = "NVARCHAR(200)")
    private String ngoaiNguTrinhDo;

    @Column(name = "chung_chi_chuyen_mon", length = 200, columnDefinition = "NVARCHAR(200)")
    private String chungChiChuyenMon;

    @Column(name = "muc_luong_mong_muon", precision = 18, scale = 2)
    private BigDecimal mucLuongMongMuon;

    @Column(name = "cv_file_name", length = 255, columnDefinition = "NVARCHAR(255)")
    private String cvFileName;

    @Column(name = "cv_file_path", length = 500, columnDefinition = "NVARCHAR(500)")
    private String cvFilePath;

    @Column(name = "ngay_tao", nullable = false)
    private LocalDateTime ngayTao;

    @Builder.Default
    @Column(name = "trang_thai", nullable = false, length = 30, columnDefinition = "NVARCHAR(30)")
    private String trangThai = "Sẵn sàng nhận việc";

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ma_du_an")
    private DuAnUngVien duAnUngVien;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ma_nhan_vien")
    private User nhanVien;

    @Builder.Default
    @Column(name = "da_xoa", nullable = false)
    private Boolean daXoa = false;

    @PrePersist
    protected void onCreate() {
        if (this.ngayTao == null) {
            this.ngayTao = LocalDateTime.now();
        }
        if (this.trangThai == null) {
            this.trangThai = "Sẵn sàng nhận việc";
        }
        if (this.daXoa == null) {
            this.daXoa = false;
        }
    }
}
