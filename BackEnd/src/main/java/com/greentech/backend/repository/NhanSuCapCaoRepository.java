package com.greentech.backend.repository;

import com.greentech.backend.entity.NhanSuCapCao;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface NhanSuCapCaoRepository extends JpaRepository<NhanSuCapCao, String> {

    @EntityGraph(attributePaths = {"duAnUngVien", "nhanVien"})
    List<NhanSuCapCao> findByDaXoaFalse();

    @EntityGraph(attributePaths = {"duAnUngVien", "nhanVien"})
    Optional<NhanSuCapCao> findByMaHoSoAndDaXoaFalse(String maHoSo);

    Optional<NhanSuCapCao> findBySoCccdAndDaXoaFalse(String soCccd);

    boolean existsBySoCccd(String soCccd);

    boolean existsBySoDienThoai(String soDienThoai);

    @EntityGraph(attributePaths = {"duAnUngVien", "nhanVien"})
    List<NhanSuCapCao> findByDuAnUngVien_MaDuAnAndDaXoaFalse(String maDuAn);

    @EntityGraph(attributePaths = {"duAnUngVien", "nhanVien"})
    List<NhanSuCapCao> findByNhanVien_MaNhanVienAndDaXoaFalse(String maNhanVien);
}
