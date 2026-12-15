package com.greentech.backend.repository;

import com.greentech.backend.entity.DuAnCongNhan;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DuAnCongNhanRepository extends JpaRepository<DuAnCongNhan, String> {

    List<DuAnCongNhan> findByDaXoaFalse();

    Optional<DuAnCongNhan> findByMaDuAnAndDaXoaFalse(String maDuAn);

    List<DuAnCongNhan> findByNhaMay_MaNhaMayAndDaXoaFalse(String maNhaMay);

    boolean existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndDaXoaFalse(String tenDuAn, String maNhaMay);

    boolean existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndMaDuAnNotAndDaXoaFalse(String tenDuAn, String maNhaMay, String maDuAn);
}
