package com.greentech.backend.dto;

import com.greentech.backend.entity.DuAnCongNhan;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DuAnCongNhanResponse {

    private String maDuAn;
    private String tenDuAn;
    private Boolean hinhThuc;
    private String moTa;
    private String yeuCau;
    private String dauMoiLienHe;
    private Boolean trangThai;
    private String maNhaMay;
    private String tenNhaMay;
    private String khuCongNghiep;
    private String tinhThanhPho;
    private String nganhNgheSanXuat;

    public static DuAnCongNhanResponse fromEntity(DuAnCongNhan entity) {
        return DuAnCongNhanResponse.builder()
                .maDuAn(entity.getMaDuAn())
                .tenDuAn(entity.getTenDuAn())
                .hinhThuc(entity.getHinhThuc())
                .moTa(entity.getMoTa())
                .yeuCau(entity.getYeuCau())
                .dauMoiLienHe(entity.getDauMoiLienHe())
                .trangThai(entity.getTrangThai())
                .maNhaMay(entity.getNhaMay() != null ? entity.getNhaMay().getMaNhaMay() : null)
                .tenNhaMay(entity.getNhaMay() != null ? entity.getNhaMay().getTenNhaMay() : null)
                .khuCongNghiep(entity.getNhaMay() != null ? entity.getNhaMay().getKhuCongNghiep() : null)
                .tinhThanhPho(entity.getNhaMay() != null ? entity.getNhaMay().getTinhThanhPho() : null)
                .nganhNgheSanXuat(entity.getNhaMay() != null ? entity.getNhaMay().getNganhNgheSanXuat() : null)
                .build();
    }
}
