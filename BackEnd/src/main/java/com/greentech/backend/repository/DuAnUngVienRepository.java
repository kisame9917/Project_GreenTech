package com.greentech.backend.repository;

import com.greentech.backend.entity.DuAnUngVien;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DuAnUngVienRepository extends JpaRepository<DuAnUngVien, String> {

    List<DuAnUngVien> findByDaXoaFalse();

    Optional<DuAnUngVien> findByMaDuAnAndDaXoaFalse(String maDuAn);

    List<DuAnUngVien> findByNhaMay_MaNhaMayAndDaXoaFalse(String maNhaMay);

    boolean existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndDaXoaFalse(String tenDuAn, String maNhaMay);

    boolean existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndMaDuAnNotAndDaXoaFalse(String tenDuAn, String maNhaMay, String maDuAn);
}
