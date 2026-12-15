package com.greentech.backend.repository;

import com.greentech.backend.entity.NhaMay;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface NhaMayRepository extends JpaRepository<NhaMay, String> {

    List<NhaMay> findByDaXoaFalse();

    Optional<NhaMay> findByMaNhaMayAndDaXoaFalse(String maNhaMay);

    boolean existsByTenNhaMayIgnoreCaseAndDaXoaFalse(String tenNhaMay);

    boolean existsByTenNhaMayIgnoreCaseAndMaNhaMayNotAndDaXoaFalse(String tenNhaMay, String maNhaMay);
}
