package com.greentech.backend.repository;

import com.greentech.backend.entity.NhanSuCapCao;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface NhanSuCapCaoRepository extends JpaRepository<NhanSuCapCao, String> {

    List<NhanSuCapCao> findByDaXoaFalse();

    Optional<NhanSuCapCao> findByMaHoSoAndDaXoaFalse(String maHoSo);

    Optional<NhanSuCapCao> findBySoCccdAndDaXoaFalse(String soCccd);

    boolean existsBySoCccd(String soCccd);

    List<NhanSuCapCao> findByDuAnUngVien_MaDuAnAndDaXoaFalse(String maDuAn);

    List<NhanSuCapCao> findByNhanVien_MaNhanVienAndDaXoaFalse(String maNhanVien);
}
