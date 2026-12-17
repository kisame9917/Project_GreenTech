package com.greentech.backend.service;

import com.greentech.backend.entity.DuAnCongNhan;
import com.greentech.backend.entity.LaoDongPhoThong;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.DuAnCongNhanRepository;
import com.greentech.backend.repository.LaoDongPhoThongRepository;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class LaoDongPhoThongService {

    private static final Set<String> VALID_TRANG_THAI = Set.of(
            "Sẵn sàng đi làm",
            "Đang làm việc",
            "PV trượt",
            "Tạm nghỉ",
            "Đã nghỉ việc"
    );

    private final LaoDongPhoThongRepository laoDongPhoThongRepository;
    private final DuAnCongNhanRepository duAnCongNhanRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<LaoDongPhoThong> getAll() {
        return laoDongPhoThongRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public LaoDongPhoThong getById(String maHoSo) {
        return laoDongPhoThongRepository.findByMaHoSoAndDaXoaFalse(maHoSo)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy hồ sơ lao động phổ thông với mã: " + maHoSo));
    }

    @Transactional(readOnly = true)
    public List<LaoDongPhoThong> getByDuAn(String maDuAn) {
        return laoDongPhoThongRepository.findByDuAnCongNhan_MaDuAnAndDaXoaFalse(maDuAn);
    }

    @Transactional(readOnly = true)
    public List<LaoDongPhoThong> getByNhanVien(String maNhanVien) {
        return laoDongPhoThongRepository.findByNhanVien_MaNhanVienAndDaXoaFalse(maNhanVien);
    }

    @Transactional
    public LaoDongPhoThong create(LaoDongPhoThong entity) {
        if (entity.getSoCccd() == null || entity.getSoCccd().isBlank()) {
            throw new IllegalArgumentException("Số CCCD không được để trống");
        }
        if (laoDongPhoThongRepository.existsBySoCccd(entity.getSoCccd().trim())) {
            throw new IllegalArgumentException("Số CCCD đã tồn tại: " + entity.getSoCccd());
        }
        if (entity.getSoDienThoai() == null || entity.getSoDienThoai().isBlank()) {
            throw new IllegalArgumentException("Số điện thoại không được để trống");
        }
        if (laoDongPhoThongRepository.existsBySoDienThoai(entity.getSoDienThoai().trim())) {
            throw new IllegalArgumentException("Số điện thoại đã tồn tại: " + entity.getSoDienThoai());
        }

        validateAndAttachRelations(entity, entity);

        if (entity.getTrangThai() == null || entity.getTrangThai().isBlank()) {
            entity.setTrangThai("Sẵn sàng đi làm");
        } else {
            validateTrangThai(entity.getTrangThai());
        }

        entity.setMaHoSo(generateMaHoSo());
        if (entity.getGioiTinh() == null) {
            entity.setGioiTinh(true);
        }
        if (entity.getKtx() == null) {
            entity.setKtx(true);
        }
        entity.setDaXoa(false);

        return laoDongPhoThongRepository.save(entity);
    }

    private String generateMaHoSo() {
        long next = laoDongPhoThongRepository.count() + 1;
        String code = String.format("LDPT%04d", next);
        while (laoDongPhoThongRepository.existsById(code)) {
            next++;
            code = String.format("LDPT%04d", next);
        }
        return code;
    }

    @Transactional
    public LaoDongPhoThong update(String maHoSo, LaoDongPhoThong updated) {
        LaoDongPhoThong existing = getById(maHoSo);

        if (updated.getSoCccd() != null && !updated.getSoCccd().isBlank()) {
            if (!existing.getSoCccd().equals(updated.getSoCccd())
                    && laoDongPhoThongRepository.existsBySoCccd(updated.getSoCccd())) {
                throw new IllegalArgumentException("Số CCCD đã tồn tại: " + updated.getSoCccd());
            }
            existing.setSoCccd(updated.getSoCccd());
        }

        if (updated.getHoTen() != null) {
            existing.setHoTen(updated.getHoTen());
        }
        if (updated.getNgaySinh() != null) {
            existing.setNgaySinh(updated.getNgaySinh());
        }
        if (updated.getGioiTinh() != null) {
            existing.setGioiTinh(updated.getGioiTinh());
        }
        if (updated.getSoDienThoai() != null && !updated.getSoDienThoai().isBlank()) {
            if (!existing.getSoDienThoai().equals(updated.getSoDienThoai())
                    && laoDongPhoThongRepository.existsBySoDienThoai(updated.getSoDienThoai().trim())) {
                throw new IllegalArgumentException("Số điện thoại đã tồn tại: " + updated.getSoDienThoai());
            }
            existing.setSoDienThoai(updated.getSoDienThoai());
        }
        existing.setHocVan(updated.getHocVan());
        existing.setDiaChiCccd(updated.getDiaChiCccd());
        if (updated.getKtx() != null) {
            existing.setKtx(updated.getKtx());
        }
        if (updated.getTrangThai() != null && !updated.getTrangThai().isBlank()) {
            validateTrangThai(updated.getTrangThai());
            existing.setTrangThai(updated.getTrangThai());
        }

        validateAndAttachRelations(existing, updated);

        return laoDongPhoThongRepository.save(existing);
    }

    @Transactional
    public void delete(String maHoSo) {
        LaoDongPhoThong existing = getById(maHoSo);
        existing.setDaXoa(true);
        laoDongPhoThongRepository.save(existing);
    }

    private void validateAndAttachRelations(LaoDongPhoThong target, LaoDongPhoThong source) {
        if (source.getDuAnCongNhan() != null && source.getDuAnCongNhan().getMaDuAn() != null) {
            String maDuAn = source.getDuAnCongNhan().getMaDuAn();
            DuAnCongNhan duAn = duAnCongNhanRepository.findByMaDuAnAndDaXoaFalse(maDuAn)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy dự án công nhân với mã: " + maDuAn));
            target.setDuAnCongNhan(duAn);
        } else {
            target.setDuAnCongNhan(null);
        }

        if (source.getNhanVien() != null && source.getNhanVien().getMaNhanVien() != null) {
            String maNhanVien = source.getNhanVien().getMaNhanVien();
            User user = userRepository.findByMaNhanVienAndDaXoaFalse(maNhanVien)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhân viên với mã: " + maNhanVien));
            target.setNhanVien(user);
        } else {
            target.setNhanVien(null);
        }
    }

    private void validateTrangThai(String trangThai) {
        if (!VALID_TRANG_THAI.contains(trangThai)) {
            throw new IllegalArgumentException("Trạng thái không hợp lệ: " + trangThai);
        }
    }
}
