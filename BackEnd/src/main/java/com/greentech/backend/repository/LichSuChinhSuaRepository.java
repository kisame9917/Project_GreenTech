package com.greentech.backend.repository;

import com.greentech.backend.entity.LichSuChinhSua;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LichSuChinhSuaRepository extends JpaRepository<LichSuChinhSua, Long> {

    List<LichSuChinhSua> findByTenBangAndMaBanGhiOrderByThoiGianSuaDesc(String tenBang, String maBanGhi);

    List<LichSuChinhSua> findByNguoiThucHien_MaNhanVienOrderByThoiGianSuaDesc(String maNhanVien);
}
