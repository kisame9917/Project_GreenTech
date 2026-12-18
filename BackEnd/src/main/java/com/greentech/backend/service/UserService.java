package com.greentech.backend.service;

import com.greentech.backend.entity.User;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<User> getAll() {
        return userRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public List<User> getAllForAdmin() {
        return userRepository.findAll();
    }

    @Transactional(readOnly = true)
    public User getById(String maNhanVien) {
        return userRepository.findByMaNhanVienAndDaXoaFalse(maNhanVien)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhân viên với mã: " + maNhanVien));
    }

    @Transactional
    public User create(User user) {
        if (user.getTenDangNhap() == null || user.getTenDangNhap().isBlank()) {
            throw new IllegalArgumentException("Tên đăng nhập không được để trống");
        }
        if (userRepository.existsByTenDangNhap(user.getTenDangNhap())) {
            throw new IllegalArgumentException("Tên đăng nhập đã tồn tại: " + user.getTenDangNhap());
        }

        user.setMaNhanVien(generateMaNhanVien());
        if (user.getTrangThai() == null) {
            user.setTrangThai(true);
        }
        user.setDaXoa(false);
        return userRepository.save(user);
    }

    private String generateMaNhanVien() {
        long next = userRepository.count() + 1;
        String code = String.format("NV%04d", next);
        while (userRepository.existsById(code)) {
            next++;
            code = String.format("NV%04d", next);
        }
        return code;
    }

    @Transactional
    public User update(String maNhanVien, User updated) {
        User existing = getById(maNhanVien);

        if (updated.getTenDangNhap() != null && !updated.getTenDangNhap().isBlank()) {
            if (!existing.getTenDangNhap().equals(updated.getTenDangNhap())
                    && userRepository.existsByTenDangNhap(updated.getTenDangNhap())) {
                throw new IllegalArgumentException("Tên đăng nhập đã tồn tại: " + updated.getTenDangNhap());
            }
            existing.setTenDangNhap(updated.getTenDangNhap());
        }

        if (updated.getHoTen() != null) {
            existing.setHoTen(updated.getHoTen());
        }
        if (updated.getMatKhau() != null && !updated.getMatKhau().isBlank()) {
            existing.setMatKhau(updated.getMatKhau());
        }
        if (updated.getSoDienThoai() != null) {
            existing.setSoDienThoai(updated.getSoDienThoai());
        }
        if (updated.getMaVaiTro() != null && !updated.getMaVaiTro().isBlank()) {
            existing.setMaVaiTro(updated.getMaVaiTro());
        }
        if (updated.getTrangThai() != null) {
            existing.setTrangThai(updated.getTrangThai());
        }

        return userRepository.save(existing);
    }

    @Transactional
    public void delete(String maNhanVien) {
        User existing = getById(maNhanVien);
        existing.setDaXoa(true);
        userRepository.save(existing);
    }
}
