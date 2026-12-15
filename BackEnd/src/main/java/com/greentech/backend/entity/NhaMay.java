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
@Table(name = "nha_may")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NhaMay {

    @Id
    @Column(name = "ma_nha_may", length = 20, nullable = false)
    private String maNhaMay;

    @Column(name = "ten_nha_may", nullable = false, length = 200, columnDefinition = "NVARCHAR(200)")
    private String tenNhaMay;

    @Column(name = "khu_cong_nghiep", length = 150, columnDefinition = "NVARCHAR(150)")
    private String khuCongNghiep;

    @Column(name = "tinh_thanh_pho", nullable = false, length = 100, columnDefinition = "NVARCHAR(100)")
    private String tinhThanhPho;

    @Column(name = "dia_chi_chi_tiet", length = 300, columnDefinition = "NVARCHAR(300)")
    private String diaChiChiTiet;

    @Column(name = "nganh_nghe_san_xuat", length = 150, columnDefinition = "NVARCHAR(150)")
    private String nganhNgheSanXuat;

    @Builder.Default
    @Column(name = "trang_thai_hop_tac", nullable = false)
    private Boolean trangThaiHopTac = true;

    @Builder.Default
    @Column(name = "da_xoa", nullable = false)
    private Boolean daXoa = false;
}
