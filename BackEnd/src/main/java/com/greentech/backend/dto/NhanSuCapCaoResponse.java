package com.greentech.backend.dto;

import com.greentech.backend.entity.NhanSuCapCao;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NhanSuCapCaoResponse {

    private String maHoSo;
    private String hoTen;
    private LocalDate ngaySinh;
    private Boolean gioiTinh;
    private String soCccd;
    private String soDienThoai;
    private String hocVan;
    private String diaChiCccd;
    private Boolean ktx;
    private String ngoaiNguTrinhDo;
    private String chungChiChuyenMon;
    private BigDecimal mucLuongMongMuon;
    private String cvFileName;
    private LocalDateTime ngayTao;
    private String trangThai;
    private String maDuAn;
    private String tenDuAn;
    private String maNhanVien;
    private String tenNhanVien;

    public static NhanSuCapCaoResponse fromEntity(NhanSuCapCao entity) {
        return NhanSuCapCaoResponse.builder()
                .maHoSo(entity.getMaHoSo())
                .hoTen(entity.getHoTen())
                .ngaySinh(entity.getNgaySinh())
                .gioiTinh(entity.getGioiTinh())
                .soCccd(entity.getSoCccd())
                .soDienThoai(entity.getSoDienThoai())
                .hocVan(entity.getHocVan())
                .diaChiCccd(entity.getDiaChiCccd())
                .ktx(entity.getKtx())
                .ngoaiNguTrinhDo(entity.getNgoaiNguTrinhDo())
                .chungChiChuyenMon(entity.getChungChiChuyenMon())
                .mucLuongMongMuon(entity.getMucLuongMongMuon())
                .cvFileName(entity.getCvFileName())
                .ngayTao(entity.getNgayTao())
                .trangThai(entity.getTrangThai())
                .maDuAn(entity.getDuAnUngVien() != null ? entity.getDuAnUngVien().getMaDuAn() : null)
                .tenDuAn(entity.getDuAnUngVien() != null ? entity.getDuAnUngVien().getTenDuAn() : null)
                .maNhanVien(entity.getNhanVien() != null ? entity.getNhanVien().getMaNhanVien() : null)
                .tenNhanVien(entity.getNhanVien() != null ? entity.getNhanVien().getHoTen() : null)
                .build();
    }
}
