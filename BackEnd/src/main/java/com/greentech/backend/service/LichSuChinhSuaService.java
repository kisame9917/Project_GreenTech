package com.greentech.backend.service;

import com.greentech.backend.entity.LichSuChinhSua;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.LichSuChinhSuaRepository;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class LichSuChinhSuaService {

    private static final Set<String> VALID_HANH_DONG = Set.of("INSERT", "UPDATE", "DELETE");

    private final LichSuChinhSuaRepository lichSuChinhSuaRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<LichSuChinhSua> getAll() {
        return lichSuChinhSuaRepository.findAll();
    }

    @Transactional(readOnly = true)
    public LichSuChinhSua getById(Long idLog) {
        return lichSuChinhSuaRepository.findById(idLog)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy lịch sử chỉnh sửa với id: " + idLog));
    }

    @Transactional(readOnly = true)
    public List<LichSuChinhSua> getByBanGhi(String tenBang, String maBanGhi) {
        return lichSuChinhSuaRepository.findByTenBangAndMaBanGhiOrderByThoiGianSuaDesc(tenBang, maBanGhi);
    }

    @Transactional(readOnly = true)
    public List<LichSuChinhSua> getByNguoiThucHien(String maNhanVien) {
        return lichSuChinhSuaRepository.findByNguoiThucHien_MaNhanVienOrderByThoiGianSuaDesc(maNhanVien);
    }

    @Transactional
    public LichSuChinhSua create(LichSuChinhSua log) {
        if (log.getTenBang() == null || log.getTenBang().isBlank()) {
            throw new IllegalArgumentException("Tên bảng không được để trống");
        }
        if (log.getMaBanGhi() == null || log.getMaBanGhi().isBlank()) {
            throw new IllegalArgumentException("Mã bản ghi không được để trống");
        }
        validateHanhDong(log.getHanhDong());
        attachNguoiThucHien(log, log);

        log.setIdLog(null);
        return lichSuChinhSuaRepository.save(log);
    }

    @Transactional
    public LichSuChinhSua update(Long idLog, LichSuChinhSua updated) {
        LichSuChinhSua existing = getById(idLog);

        if (updated.getTenBang() != null && !updated.getTenBang().isBlank()) {
            existing.setTenBang(updated.getTenBang());
        }
        if (updated.getMaBanGhi() != null && !updated.getMaBanGhi().isBlank()) {
            existing.setMaBanGhi(updated.getMaBanGhi());
        }
        if (updated.getHanhDong() != null && !updated.getHanhDong().isBlank()) {
            validateHanhDong(updated.getHanhDong());
            existing.setHanhDong(updated.getHanhDong());
        }
        existing.setDuLieuCu(updated.getDuLieuCu());
        existing.setDuLieuMoi(updated.getDuLieuMoi());
        existing.setGhiChu(updated.getGhiChu());
        attachNguoiThucHien(existing, updated);

        return lichSuChinhSuaRepository.save(existing);
    }

    @Transactional
    public void delete(Long idLog) {
        LichSuChinhSua existing = getById(idLog);
        lichSuChinhSuaRepository.delete(existing);
    }

    private void attachNguoiThucHien(LichSuChinhSua target, LichSuChinhSua source) {
        if (source.getNguoiThucHien() != null && source.getNguoiThucHien().getMaNhanVien() != null) {
            String maNhanVien = source.getNguoiThucHien().getMaNhanVien();
            User user = userRepository.findByMaNhanVienAndDaXoaFalse(maNhanVien)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhân viên với mã: " + maNhanVien));
            target.setNguoiThucHien(user);
        } else {
            target.setNguoiThucHien(null);
        }
    }

    private void validateHanhDong(String hanhDong) {
        if (hanhDong == null || !VALID_HANH_DONG.contains(hanhDong)) {
            throw new IllegalArgumentException("Hành động không hợp lệ (chỉ chấp nhận INSERT, UPDATE, DELETE): " + hanhDong);
        }
    }
}
