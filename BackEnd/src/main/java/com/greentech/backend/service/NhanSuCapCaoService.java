package com.greentech.backend.service;

import com.greentech.backend.entity.DuAnUngVien;
import com.greentech.backend.entity.NhanSuCapCao;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.DuAnUngVienRepository;
import com.greentech.backend.repository.NhanSuCapCaoRepository;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class NhanSuCapCaoService {

    private static final Set<String> VALID_TRANG_THAI = Set.of(
            "Sẵn sàng nhận việc",
            "Đang làm việc",
            "Tạm nghỉ",
            "PV trượt",
            "Đã nghỉ việc"
    );

    private final NhanSuCapCaoRepository nhanSuCapCaoRepository;
    private final DuAnUngVienRepository duAnUngVienRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<NhanSuCapCao> getAll() {
        return nhanSuCapCaoRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public NhanSuCapCao getById(String maHoSo) {
        return nhanSuCapCaoRepository.findByMaHoSoAndDaXoaFalse(maHoSo)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy hồ sơ nhân sự cấp cao với mã: " + maHoSo));
    }

    @Transactional(readOnly = true)
    public List<NhanSuCapCao> getByDuAn(String maDuAn) {
        return nhanSuCapCaoRepository.findByDuAnUngVien_MaDuAnAndDaXoaFalse(maDuAn);
    }

    @Transactional(readOnly = true)
    public List<NhanSuCapCao> getByNhanVien(String maNhanVien) {
        return nhanSuCapCaoRepository.findByNhanVien_MaNhanVienAndDaXoaFalse(maNhanVien);
    }

    @Transactional
    public NhanSuCapCao create(NhanSuCapCao entity) {
        if (entity.getSoCccd() == null || entity.getSoCccd().isBlank()) {
            throw new IllegalArgumentException("Số CCCD không được để trống");
        }
        if (nhanSuCapCaoRepository.existsBySoCccd(entity.getSoCccd().trim())) {
            throw new IllegalArgumentException("Số CCCD đã tồn tại: " + entity.getSoCccd());
        }
        if (entity.getSoDienThoai() == null || entity.getSoDienThoai().isBlank()) {
            throw new IllegalArgumentException("Số điện thoại không được để trống");
        }
        if (nhanSuCapCaoRepository.existsBySoDienThoai(entity.getSoDienThoai().trim())) {
            throw new IllegalArgumentException("Số điện thoại đã tồn tại: " + entity.getSoDienThoai());
        }

        validateAndAttachRelations(entity, entity);

        if (entity.getTrangThai() == null || entity.getTrangThai().isBlank()) {
            entity.setTrangThai("Sẵn sàng nhận việc");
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

        return nhanSuCapCaoRepository.save(entity);
    }

    private String generateMaHoSo() {
        long next = nhanSuCapCaoRepository.count() + 1;
        String code = String.format("NSCC%04d", next);
        while (nhanSuCapCaoRepository.existsById(code)) {
            next++;
            code = String.format("NSCC%04d", next);
        }
        return code;
    }

    @Transactional
    public NhanSuCapCao update(String maHoSo, NhanSuCapCao updated) {
        NhanSuCapCao existing = getById(maHoSo);

        if (updated.getSoCccd() != null && !updated.getSoCccd().isBlank()) {
            if (!existing.getSoCccd().equals(updated.getSoCccd())
                    && nhanSuCapCaoRepository.existsBySoCccd(updated.getSoCccd())) {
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
                    && nhanSuCapCaoRepository.existsBySoDienThoai(updated.getSoDienThoai().trim())) {
                throw new IllegalArgumentException("Số điện thoại đã tồn tại: " + updated.getSoDienThoai());
            }
            existing.setSoDienThoai(updated.getSoDienThoai());
        }
        existing.setHocVan(updated.getHocVan());
        existing.setDiaChiCccd(updated.getDiaChiCccd());
        if (updated.getKtx() != null) {
            existing.setKtx(updated.getKtx());
        }
        existing.setNgoaiNguTrinhDo(updated.getNgoaiNguTrinhDo());
        existing.setChungChiChuyenMon(updated.getChungChiChuyenMon());
        existing.setMucLuongMongMuon(updated.getMucLuongMongMuon());

        if (updated.getTrangThai() != null && !updated.getTrangThai().isBlank()) {
            validateTrangThai(updated.getTrangThai());
            existing.setTrangThai(updated.getTrangThai());
        }

        validateAndAttachRelations(existing, updated);

        return nhanSuCapCaoRepository.save(existing);
    }

    @Transactional
    public void delete(String maHoSo) {
        NhanSuCapCao existing = getById(maHoSo);
        existing.setDaXoa(true);
        nhanSuCapCaoRepository.save(existing);
    }

    private void validateAndAttachRelations(NhanSuCapCao target, NhanSuCapCao source) {
        if (source.getDuAnUngVien() != null && source.getDuAnUngVien().getMaDuAn() != null) {
            String maDuAn = source.getDuAnUngVien().getMaDuAn();
            DuAnUngVien duAn = duAnUngVienRepository.findByMaDuAnAndDaXoaFalse(maDuAn)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy dự án ứng viên với mã: " + maDuAn));
            target.setDuAnUngVien(duAn);
        } else {
            target.setDuAnUngVien(null);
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
