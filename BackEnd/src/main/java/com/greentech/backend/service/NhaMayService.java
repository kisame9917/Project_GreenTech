package com.greentech.backend.service;

import com.greentech.backend.entity.NhaMay;
import com.greentech.backend.repository.NhaMayRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class NhaMayService {

    private final NhaMayRepository nhaMayRepository;

    @Transactional(readOnly = true)
    public List<NhaMay> getAll() {
        return nhaMayRepository.findByDaXoaFalse();
    }

    @Transactional(readOnly = true)
    public NhaMay getById(String maNhaMay) {
        return nhaMayRepository.findByMaNhaMayAndDaXoaFalse(maNhaMay)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy nhà máy với mã: " + maNhaMay));
    }

    @Transactional
    public NhaMay create(NhaMay nhaMay) {
        if (nhaMay.getTenNhaMay() == null || nhaMay.getTenNhaMay().isBlank()) {
            throw new IllegalArgumentException("Tên nhà máy không được để trống");
        }
        if (nhaMayRepository.existsByTenNhaMayIgnoreCaseAndDaXoaFalse(nhaMay.getTenNhaMay())) {
            throw new IllegalArgumentException("Tên nhà máy đã tồn tại: " + nhaMay.getTenNhaMay());
        }

        nhaMay.setMaNhaMay(generateMaNhaMay());
        if (nhaMay.getTrangThaiHopTac() == null) {
            nhaMay.setTrangThaiHopTac(true);
        }
        nhaMay.setDaXoa(false);
        return nhaMayRepository.save(nhaMay);
    }

    private String generateMaNhaMay() {
        long next = nhaMayRepository.count() + 1;
        String code = String.format("NM%04d", next);
        while (nhaMayRepository.existsById(code)) {
            next++;
            code = String.format("NM%04d", next);
        }
        return code;
    }

    @Transactional
    public NhaMay update(String maNhaMay, NhaMay updated) {
        NhaMay existing = getById(maNhaMay);

        if (updated.getTenNhaMay() != null && !updated.getTenNhaMay().isBlank()) {
            if (nhaMayRepository.existsByTenNhaMayIgnoreCaseAndMaNhaMayNotAndDaXoaFalse(
                    updated.getTenNhaMay(), maNhaMay)) {
                throw new IllegalArgumentException("Tên nhà máy đã tồn tại: " + updated.getTenNhaMay());
            }
            existing.setTenNhaMay(updated.getTenNhaMay());
        }

        existing.setKhuCongNghiep(updated.getKhuCongNghiep());
        if (updated.getTinhThanhPho() != null) {
            existing.setTinhThanhPho(updated.getTinhThanhPho());
        }
        existing.setDiaChiChiTiet(updated.getDiaChiChiTiet());
        existing.setNganhNgheSanXuat(updated.getNganhNgheSanXuat());
        if (updated.getTrangThaiHopTac() != null) {
            existing.setTrangThaiHopTac(updated.getTrangThaiHopTac());
        }

        return nhaMayRepository.save(existing);
    }

    @Transactional
    public void delete(String maNhaMay) {
        NhaMay existing = getById(maNhaMay);
        existing.setDaXoa(true);
        nhaMayRepository.save(existing);
    }
}
