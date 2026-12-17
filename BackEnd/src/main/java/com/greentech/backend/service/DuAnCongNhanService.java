package com.greentech.backend.service;

import com.greentech.backend.entity.DuAnCongNhan;
import com.greentech.backend.entity.NhaMay;
import com.greentech.backend.repository.DuAnCongNhanRepository;
import com.greentech.backend.repository.NhaMayRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class DuAnCongNhanService {

    private final DuAnCongNhanRepository duAnCongNhanRepository;
    private final NhaMayRepository nhaMayRepository;

    @Transactional(readOnly = true)
    public List<DuAnCongNhan> getAll() {
        return duAnCongNhanRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public DuAnCongNhan getById(String maDuAn) {
        return duAnCongNhanRepository.findByMaDuAnAndDaXoaFalse(maDuAn)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy dự án công nhân với mã: " + maDuAn));
    }

    @Transactional(readOnly = true)
    public List<DuAnCongNhan> getByNhaMay(String maNhaMay) {
        return duAnCongNhanRepository.findByNhaMay_MaNhaMayAndDaXoaFalse(maNhaMay);
    }

    @Transactional
    public DuAnCongNhan create(DuAnCongNhan duAn) {
        if (duAn.getNhaMay() == null || duAn.getNhaMay().getMaNhaMay() == null) {
            throw new IllegalArgumentException("Mã nhà máy không được để trống");
        }

        String maNhaMay = duAn.getNhaMay().getMaNhaMay();
        NhaMay nhaMay = nhaMayRepository.findByMaNhaMayAndDaXoaFalse(maNhaMay)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhà máy với mã: " + maNhaMay));

        if (duAn.getTenDuAn() == null || duAn.getTenDuAn().isBlank()) {
            throw new IllegalArgumentException("Tên dự án không được để trống");
        }
        if (duAnCongNhanRepository.existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndDaXoaFalse(
                duAn.getTenDuAn(), maNhaMay)) {
            throw new IllegalArgumentException("Tên dự án đã tồn tại trong nhà máy " + maNhaMay + ": " + duAn.getTenDuAn());
        }

        duAn.setMaDuAn(generateMaDuAn());
        duAn.setNhaMay(nhaMay);
        if (duAn.getHinhThuc() == null) {
            duAn.setHinhThuc(true);
        }
        if (duAn.getTrangThai() == null) {
            duAn.setTrangThai(true);
        }
        duAn.setDaXoa(false);
        return duAnCongNhanRepository.save(duAn);
    }

    private String generateMaDuAn() {
        long next = duAnCongNhanRepository.count() + 1;
        String code = String.format("DACN%04d", next);
        while (duAnCongNhanRepository.existsById(code)) {
            next++;
            code = String.format("DACN%04d", next);
        }
        return code;
    }

    @Transactional
    public DuAnCongNhan update(String maDuAn, DuAnCongNhan updated) {
        DuAnCongNhan existing = getById(maDuAn);

        NhaMay targetNhaMay = existing.getNhaMay();
        if (updated.getNhaMay() != null && updated.getNhaMay().getMaNhaMay() != null) {
            String maNhaMay = updated.getNhaMay().getMaNhaMay();
            targetNhaMay = nhaMayRepository.findByMaNhaMayAndDaXoaFalse(maNhaMay)
                    .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhà máy với mã: " + maNhaMay));
        }

        String targetTenDuAn = (updated.getTenDuAn() != null && !updated.getTenDuAn().isBlank())
                ? updated.getTenDuAn()
                : existing.getTenDuAn();

        if (duAnCongNhanRepository.existsByTenDuAnIgnoreCaseAndNhaMay_MaNhaMayAndMaDuAnNotAndDaXoaFalse(
                targetTenDuAn, targetNhaMay.getMaNhaMay(), maDuAn)) {
            throw new IllegalArgumentException(
                    "Tên dự án đã tồn tại trong nhà máy " + targetNhaMay.getMaNhaMay() + ": " + targetTenDuAn);
        }

        existing.setNhaMay(targetNhaMay);
        existing.setTenDuAn(targetTenDuAn);
        if (updated.getHinhThuc() != null) {
            existing.setHinhThuc(updated.getHinhThuc());
        }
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

        return duAnCongNhanRepository.save(existing);
    }

    @Transactional
    public void delete(String maDuAn) {
        DuAnCongNhan existing = getById(maDuAn);
        existing.setDaXoa(true);
        duAnCongNhanRepository.save(existing);
    }
}
