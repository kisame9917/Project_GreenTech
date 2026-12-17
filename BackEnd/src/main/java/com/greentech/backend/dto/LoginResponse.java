package com.greentech.backend.dto;

import com.greentech.backend.entity.User;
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
public class LoginResponse {

    private String maNhanVien;
    private String hoTen;
    private String tenDangNhap;
    private String soDienThoai;
    private String maVaiTro;
    private Boolean trangThai;

    public static LoginResponse fromUser(User user) {
        return LoginResponse.builder()
                .maNhanVien(user.getMaNhanVien())
                .hoTen(user.getHoTen())
                .tenDangNhap(user.getTenDangNhap())
                .soDienThoai(user.getSoDienThoai())
                .maVaiTro(user.getMaVaiTro())
                .trangThai(user.getTrangThai())
                .build();
    }
}
