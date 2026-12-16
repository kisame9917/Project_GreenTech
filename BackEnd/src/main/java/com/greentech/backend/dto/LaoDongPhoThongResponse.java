package com.greentech.backend.dto;

import com.greentech.backend.entity.LaoDongPhoThong;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LaoDongPhoThongResponse {

    private String maHoSo;
    private String hoTen;
    private LocalDate ngaySinh;
    private Boolean gioiTinh;
    private String soCccd;
    private String soDienThoai;
    private String hocVan;
    private String diaChiCccd;
    private Boolean ktx;
    private LocalDateTime ngayTao;
    private String trangThai;
    private String maDuAn;
    private String tenDuAn;
    private String maNhanVien;
    private String tenNhanVien;

    public static LaoDongPhoThongResponse fromEntity(LaoDongPhoThong entity) {
        return LaoDongPhoThongResponse.builder()
                .maHoSo(entity.getMaHoSo())
                .hoTen(entity.getHoTen())
                .ngaySinh(entity.getNgaySinh())
                .gioiTinh(entity.getGioiTinh())
                .soCccd(entity.getSoCccd())
                .soDienThoai(entity.getSoDienThoai())
                .hocVan(entity.getHocVan())
                .diaChiCccd(entity.getDiaChiCccd())
                .ktx(entity.getKtx())
                .ngayTao(entity.getNgayTao())
                .trangThai(entity.getTrangThai())
                .maDuAn(entity.getDuAnCongNhan() != null ? entity.getDuAnCongNhan().getMaDuAn() : null)
                .tenDuAn(entity.getDuAnCongNhan() != null ? entity.getDuAnCongNhan().getTenDuAn() : null)
                .maNhanVien(entity.getNhanVien() != null ? entity.getNhanVien().getMaNhanVien() : null)
                .tenNhanVien(entity.getNhanVien() != null ? entity.getNhanVien().getHoTen() : null)
                .build();
    }
}
