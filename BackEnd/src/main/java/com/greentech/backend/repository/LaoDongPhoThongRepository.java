package com.greentech.backend.repository;

import com.greentech.backend.entity.LaoDongPhoThong;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LaoDongPhoThongRepository extends JpaRepository<LaoDongPhoThong, String> {

    @EntityGraph(attributePaths = {"duAnCongNhan", "nhanVien"})
    List<LaoDongPhoThong> findByDaXoaFalse();

    @EntityGraph(attributePaths = {"duAnCongNhan", "nhanVien"})
    Optional<LaoDongPhoThong> findByMaHoSoAndDaXoaFalse(String maHoSo);

    Optional<LaoDongPhoThong> findBySoCccdAndDaXoaFalse(String soCccd);

    boolean existsBySoCccd(String soCccd);

    boolean existsBySoDienThoai(String soDienThoai);

    @EntityGraph(attributePaths = {"duAnCongNhan", "nhanVien"})
    List<LaoDongPhoThong> findByDuAnCongNhan_MaDuAnAndDaXoaFalse(String maDuAn);

    @EntityGraph(attributePaths = {"duAnCongNhan", "nhanVien"})
    List<LaoDongPhoThong> findByNhanVien_MaNhanVienAndDaXoaFalse(String maNhanVien);
}
