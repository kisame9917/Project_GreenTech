package com.greentech.backend.repository;

import com.greentech.backend.entity.LaoDongPhoThong;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LaoDongPhoThongRepository extends JpaRepository<LaoDongPhoThong, String> {

    List<LaoDongPhoThong> findByDaXoaFalse();

    Optional<LaoDongPhoThong> findByMaHoSoAndDaXoaFalse(String maHoSo);

    Optional<LaoDongPhoThong> findBySoCccdAndDaXoaFalse(String soCccd);

    boolean existsBySoCccd(String soCccd);

    List<LaoDongPhoThong> findByDuAnCongNhan_MaDuAnAndDaXoaFalse(String maDuAn);

    List<LaoDongPhoThong> findByNhanVien_MaNhanVienAndDaXoaFalse(String maNhanVien);
}
