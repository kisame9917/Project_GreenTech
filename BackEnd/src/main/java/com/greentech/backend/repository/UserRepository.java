package com.greentech.backend.repository;

import com.greentech.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, String> {

    List<User> findByDaXoaFalse();

    Optional<User> findByMaNhanVienAndDaXoaFalse(String maNhanVien);

    Optional<User> findByTenDangNhapAndDaXoaFalse(String tenDangNhap);

    boolean existsByTenDangNhap(String tenDangNhap);
}
