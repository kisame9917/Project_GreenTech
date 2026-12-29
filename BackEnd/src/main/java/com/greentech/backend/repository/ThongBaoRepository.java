package com.greentech.backend.repository;

import com.greentech.backend.entity.ThongBao;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ThongBaoRepository extends JpaRepository<ThongBao, Long> {

    List<ThongBao> findByNguoiNhanOrderByNgayTaoDesc(String nguoiNhan, Pageable pageable);

    long countByNguoiNhanAndDaDocFalse(String nguoiNhan);

    Optional<ThongBao> findByIdAndNguoiNhan(Long id, String nguoiNhan);

    @Modifying
    @Query("UPDATE ThongBao t SET t.daDoc = true WHERE t.nguoiNhan = :nguoiNhan AND t.daDoc = false")
    int markAllReadByNguoiNhan(@Param("nguoiNhan") String nguoiNhan);
}
