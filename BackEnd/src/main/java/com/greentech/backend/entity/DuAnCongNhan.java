package com.greentech.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "du_an_cong_nhan")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DuAnCongNhan {

    @Id
    @Column(name = "ma_du_an", length = 20, nullable = false)
    private String maDuAn;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ma_nha_may", nullable = false)
    private NhaMay nhaMay;

    @Column(name = "ten_du_an", nullable = false, length = 200, columnDefinition = "NVARCHAR(200)")
    private String tenDuAn;

    @Builder.Default
    @Column(name = "hinh_thuc", nullable = false)
    private Boolean hinhThuc = true;

    @Column(name = "mo_ta", columnDefinition = "NVARCHAR(MAX)")
    private String moTa;

    @Column(name = "yeu_cau", columnDefinition = "NVARCHAR(MAX)")
    private String yeuCau;

    @Column(name = "dau_moi_lien_he", length = 200, columnDefinition = "NVARCHAR(200)")
    private String dauMoiLienHe;

    @Builder.Default
    @Column(name = "trang_thai", nullable = false)
    private Boolean trangThai = true;

    @Builder.Default
    @Column(name = "da_xoa", nullable = false)
    private Boolean daXoa = false;
}
