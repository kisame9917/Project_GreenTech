package com.greentech.backend.service;

import com.greentech.backend.entity.DuAnUngVien;
import com.greentech.backend.entity.NhaMay;
import com.greentech.backend.repository.DuAnUngVienRepository;
import com.greentech.backend.repository.NhaMayRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class DuAnUngVienService {

    private final DuAnUngVienRepository duAnUngVienRepository;
    private final NhaMayRepository nhaMayRepository;

    @Transactional(readOnly = true)
    public List<DuAnUngVien> getAll() {
        return duAnUngVienRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public DuAnUngVien getById(String maDuAn) {
        return duAnUngVienRepository.findByMaDuAnAndDaXoaFalse(maDuAn)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy dự án ứng viên với mã: " + maDuAn));
    }

    @Transactional(readOnly = true)
    public List<DuAnUngVien> getByNhaMay(String maNhaMay) {
        return duAnUngVienRepository.findByNhaMay_MaNhaMayAndDaXoaFalse(maNhaMay);
    }

    @Transactional
    public DuAnUngVien create(DuAnUngVien duAn) {
        if (duAn.getNhaMay() == null || duAn.getNhaMay().getMaNhaMay() == null) {
            throw new IllegalArgumentException("Mã nhà máy không được để trống");
        }

        String maNhaMay = duAn.getNhaMay().getMaNhaMay();
        NhaMay nhaMay = nhaMayRepository.findByMaNhaMayAndDaXoaFalse(maNhaMay)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhà máy với mã: " + maNhaMay));

        if (duAn.getTenDuAn() == null || duAn.getTenDuAn().isBlank()) {
            throw new IllegalArgumentException("Tên dự án không được để trống");
        }
        if (duAnUngVienRepository.existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndDaXoaFalse(
                duAn.getTenDuAn(), maNhaMay)) {
            throw new IllegalArgumentException("Tên dự án đã tồn tại trong nhà máy " + maNhaMay + ": " + duAn.getTenDuAn());
        }

        duAn.setMaDuAn(generateMaDuAn());
        duAn.setNhaMay(nhaMay);
        if (duAn.getTrangThai() == null) {
            duAn.setTrangThai(true);
        }
        duAn.setDaXoa(false);
        return duAnUngVienRepository.save(duAn);
    }

    private String generateMaDuAn() {
        long next = duAnUngVienRepository.count() + 1;
        String code = String.format("DAUV%04d", next);
        while (duAnUngVienRepository.existsById(code)) {
            next++;
            code = String.format("DAUV%04d", next);
        }
        return code;
    }

    @Transactional
    public DuAnUngVien update(String maDuAn, DuAnUngVien updated) {
        DuAnUngVien existing = getById(maDuAn);

        NhaMay targetNhaMay = existing.getNhaMay();
        if (updated.getNhaMay() != null && updated.getNhaMay().getMaNhaMay() != null) {
            String maNhaMay = updated.getNhaMay().getMaNhaMay();
            targetNhaMay = nhaMayRepository.findByMaNhaMayAndDaXoaFalse(maNhaMay)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhà máy với mã: " + maNhaMay));
        }

        String targetTenDuAn = (updated.getTenDuAn() != null && !updated.getTenDuAn().isBlank())
                ? updated.getTenDuAn()
                : existing.getTenDuAn();

        if (duAnUngVienRepository.existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndMaDuAnNotAndDaXoaFalse(
                targetTenDuAn, targetNhaMay.getMaNhaMay(), maDuAn)) {
            throw new IllegalArgumentException(
                    "Tên dự án đã tồn tại trong nhà máy " + targetNhaMay.getMaNhaMay() + ": " + targetTenDuAn);
        }

        existing.setNhaMay(targetNhaMay);
        existing.setTenDuAn(targetTenDuAn);
        if (updated.getMoTa() != null) {
            existing.setMoTa(updated.getMoTa());
        }
        if (updated.getYeuCau() != null) {
            existing.setYeuCau(updated.getYeuCau());
        }
        if (updated.getDauMoiLienHe() != null) {
            existing.setDauMoiLienHe(updated.getDauMoiLienHe());
        }
        if (updated.getTrangThai() != null) {
            existing.setTrangThai(updated.getTrangThai());
        }

        return duAnUngVienRepository.save(existing);
    }

    @Transactional
    public void delete(String maDuAn) {
        DuAnUngVien existing = getById(maDuAn);
        existing.setDaXoa(true);
        duAnUngVienRepository.save(existing);
    }
}
