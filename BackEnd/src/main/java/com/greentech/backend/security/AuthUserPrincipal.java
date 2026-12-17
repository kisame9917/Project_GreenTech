package com.greentech.backend.security;

import java.io.Serializable;

public record AuthUserPrincipal(
        String maNhanVien,
        String tenDangNhap,
        String hoTen,
        String maVaiTro
) implements Serializable {

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(maVaiTro);
    }

    public boolean isLeader() {
        return "LEADER".equalsIgnoreCase(maVaiTro);
    }

    public boolean isHr() {
        return "HR".equalsIgnoreCase(maVaiTro);
    }
}
