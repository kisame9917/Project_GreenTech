package com.greentech.backend.service;

import com.greentech.backend.dto.LoginRequest;
import com.greentech.backend.dto.LoginResponse;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
        if (request == null
                || request.getTenDangNhap() == null || request.getTenDangNhap().isBlank()
                || request.getMatKhau() == null || request.getMatKhau().isBlank()) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu");
        }

        User user = userRepository.findByTenDangNhapAndDaXoaFalse(request.getTenDangNhap().trim())
                .orElseThrow(() -> new SecurityException("Tên đăng nhập hoặc mật khẩu không đúng"));

        if (!Boolean.TRUE.equals(user.getTrangThai())) {
            throw new SecurityException("Tài khoản đã bị khóa");
        }

        String stored = user.getMatKhau();
        boolean matched;
        if (stored != null && (stored.startsWith("$2a$") || stored.startsWith("$2b$") || stored.startsWith("$2y$"))) {
            matched = passwordEncoder.matches(request.getMatKhau(), stored);
        } else {
            matched = request.getMatKhau().equals(stored);
        }

        if (!matched) {
            throw new SecurityException("Tên đăng nhập hoặc mật khẩu không đúng");
        }

        return LoginResponse.fromUser(user);
    }
}
