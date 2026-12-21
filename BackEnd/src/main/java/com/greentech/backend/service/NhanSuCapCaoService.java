package com.greentech.backend.service;

import com.greentech.backend.entity.DuAnUngVien;
import com.greentech.backend.entity.NhanSuCapCao;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.DuAnUngVienRepository;
import com.greentech.backend.repository.NhanSuCapCaoRepository;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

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

    private static final Set<String> ALLOWED_CV_EXTENSIONS = Set.of(
            ".pdf", ".doc", ".docx", ".png", ".jpg", ".jpeg"
    );

    private static final long MAX_CV_SIZE_BYTES = 10L * 1024L * 1024L;

    public record CvFileData(Resource resource, String fileName, String contentType) {}

    private final NhanSuCapCaoRepository nhanSuCapCaoRepository;
    private final DuAnUngVienRepository duAnUngVienRepository;
    private final UserRepository userRepository;

    @Value("${app.upload.cv-dir:uploads/cv}")
    private String cvUploadDir;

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

    @Transactional
    public NhanSuCapCao uploadCv(String maHoSo, MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn file CV để tải lên");
        }
        if (file.getSize() > MAX_CV_SIZE_BYTES) {
            throw new IllegalArgumentException("File CV vượt quá dung lượng tối đa 10MB");
        }

        String originalName = file.getOriginalFilename();
        String cleanName = (originalName != null && !originalName.isBlank())
                ? Paths.get(originalName).getFileName().toString()
                : "cv.pdf";
        int dotIdx = cleanName.lastIndexOf('.');
        String ext = dotIdx >= 0 ? cleanName.substring(dotIdx).toLowerCase(Locale.ROOT) : "";
        if (!ALLOWED_CV_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Định dạng file CV không được hỗ trợ. Chỉ chấp nhận PDF, DOC, DOCX, PNG, JPG.");
        }

        NhanSuCapCao existing = getById(maHoSo);
        Path dirPath = Paths.get(cvUploadDir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(dirPath);
            String storedFileName = maHoSo + "_" + UUID.randomUUID() + ext;
            Path targetPath = dirPath.resolve(storedFileName).normalize();
            if (!targetPath.startsWith(dirPath)) {
                throw new IllegalArgumentException("Tên file CV không hợp lệ");
            }
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            deletePhysicalCvQuietly(existing.getCvFilePath());

            existing.setCvFileName(cleanName);
            existing.setCvFilePath(storedFileName);
            return nhanSuCapCaoRepository.save(existing);
        } catch (IOException ex) {
            throw new RuntimeException("Không thể lưu file CV: " + ex.getMessage(), ex);
        }
    }

    @Transactional(readOnly = true)
    public CvFileData getCvFile(String maHoSo) {
        NhanSuCapCao existing = getById(maHoSo);
        if (existing.getCvFilePath() == null || existing.getCvFilePath().isBlank()) {
            throw new EntityNotFoundException("Ứng viên chưa có file CV đính kèm");
        }

        Path dirPath = Paths.get(cvUploadDir).toAbsolutePath().normalize();
        Path filePath = dirPath.resolve(existing.getCvFilePath()).normalize();
        if (!filePath.startsWith(dirPath) || !Files.exists(filePath)) {
            throw new EntityNotFoundException("Không tìm thấy file CV trên hệ thống");
        }

        try {
            Resource resource = new UrlResource(filePath.toUri());
            String contentType = Files.probeContentType(filePath);
            if (contentType == null || contentType.isBlank()) {
                contentType = "application/octet-stream";
            }
            String fileName = (existing.getCvFileName() != null && !existing.getCvFileName().isBlank())
                    ? existing.getCvFileName()
                    : existing.getCvFilePath();
            return new CvFileData(resource, fileName, contentType);
        } catch (MalformedURLException ex) {
            throw new RuntimeException("Không thể đọc file CV", ex);
        } catch (IOException ex) {
            throw new RuntimeException("Không thể xác định định dạng file CV", ex);
        }
    }

    @Transactional
    public NhanSuCapCao deleteCv(String maHoSo) {
        NhanSuCapCao existing = getById(maHoSo);
        deletePhysicalCvQuietly(existing.getCvFilePath());
        existing.setCvFileName(null);
        existing.setCvFilePath(null);
        return nhanSuCapCaoRepository.save(existing);
    }

    private void deletePhysicalCvQuietly(String storedFileName) {
        if (storedFileName == null || storedFileName.isBlank()) {
            return;
        }
        try {
            Path dirPath = Paths.get(cvUploadDir).toAbsolutePath().normalize();
            Path filePath = dirPath.resolve(storedFileName).normalize();
            if (filePath.startsWith(dirPath)) {
                Files.deleteIfExists(filePath);
            }
        } catch (IOException ignored) {
            // ignore cleanup errors
        }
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
