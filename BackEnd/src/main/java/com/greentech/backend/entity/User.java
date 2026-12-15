package com.greentech.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "users")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User {

    @Id
    @Column(name = "ma_nhan_vien", length = 20, nullable = false)
    private String maNhanVien;

    @Column(name = "ho_ten", nullable = false, length = 100, columnDefinition = "NVARCHAR(100)")
    private String hoTen;

    @Column(name = "ten_dang_nhap", nullable = false, unique = true, length = 50)
    private String tenDangNhap;

    @Column(name = "mat_khau", nullable = false, length = 255)
    private String matKhau;

    @Column(name = "so_dien_thoai", length = 20)
    private String soDienThoai;

    @Column(name = "ma_vai_tro", length = 20)
    private String maVaiTro;

    @Builder.Default
    @Column(name = "trang_thai", nullable = false)
    private Boolean trangThai = true;

    @Builder.Default
    @Column(name = "da_xoa", nullable = false)
    private Boolean daXoa = false;
}
