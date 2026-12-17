package com.greentech.backend.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class LoginRequest {
    private String tenDangNhap;
    private String matKhau;
}
