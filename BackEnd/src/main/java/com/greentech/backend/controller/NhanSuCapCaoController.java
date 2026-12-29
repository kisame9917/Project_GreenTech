package com.greentech.backend.controller;

import com.greentech.backend.entity.NhanSuCapCao;
import com.greentech.backend.entity.User;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.NhanSuCapCaoService;
import com.greentech.backend.service.ThongBaoService;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.Resource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/ung-vien")
@RequiredArgsConstructor
public class NhanSuCapCaoController {

    private final NhanSuCapCaoService service;
    private final CurrentUserHelper currentUserHelper;
    private final ThongBaoService thongBaoService;

    public record UngVienResponse(
            String maHoSo,
            String hoTen,
            LocalDate ngaySinh,
            Boolean gioiTinh,
            String soCccd,
            String soDienThoai,
            String hocVan,
            String diaChiCccd,
            Boolean ktx,
            String ngoaiNguTrinhDo,
            String chungChiChuyenMon,
            BigDecimal mucLuongMongMuon,
            String cvFileName,
            LocalDateTime ngayTao,
            String trangThai,
            String maDuAn,
            String tenDuAn,
            String maNhanVien,
            String tenNhanVien
    ) {
        public static UngVienResponse from(NhanSuCapCao e) {
            return new UngVienResponse(
                    e.getMaHoSo(),
                    e.getHoTen(),
                    e.getNgaySinh(),
                    e.getGioiTinh(),
                    e.getSoCccd(),
                    e.getSoDienThoai(),
                    e.getHocVan(),
                    e.getDiaChiCccd(),
                    e.getKtx(),
                    e.getNgoaiNguTrinhDo(),
                    e.getChungChiChuyenMon(),
                    e.getMucLuongMongMuon(),
                    e.getCvFileName(),
                    e.getNgayTao(),
                    e.getTrangThai(),
                    e.getDuAnUngVien() != null ? e.getDuAnUngVien().getMaDuAn() : null,
                    e.getDuAnUngVien() != null ? e.getDuAnUngVien().getTenDuAn() : null,
                    e.getNhanVien() != null ? e.getNhanVien().getMaNhanVien() : null,
                    e.getNhanVien() != null ? e.getNhanVien().getHoTen() : null
            );
        }
    }

    @GetMapping
    public List<UngVienResponse> getAll() {
        AuthUserPrincipal user = currentUserHelper.requireCurrentUser();
        List<NhanSuCapCao> list = user.isHr()
                ? service.getByNhanVien(user.maNhanVien())
                : service.getAll();
        return list.stream().map(UngVienResponse::from).toList();
    }

    @GetMapping("/{maHoSo}")
    public UngVienResponse getById(@PathVariable String maHoSo) {
        NhanSuCapCao entity = service.getById(maHoSo);
        String ownerId = entity.getNhanVien() != null ? entity.getNhanVien().getMaNhanVien() : null;
        currentUserHelper.requireCanViewRecord(ownerId);
        return UngVienResponse.from(entity);
    }

    @PostMapping
    public ResponseEntity<UngVienResponse> create(@RequestBody NhanSuCapCao body) {
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        body.setNhanVien(currentUserHelper.resolveOwnerForCreate(body.getNhanVien()));
        NhanSuCapCao created = service.create(body);

        String ownerId = created.getNhanVien() != null ? created.getNhanVien().getMaNhanVien() : null;
        if (actor.isHr()) {
            thongBaoService.notifyByRoles(
                    List.of("ADMIN", "LEADER"),
                    actor.maNhanVien(),
                    "CREATE",
                    "Ứng viên mới được đăng ký",
                    actor.hoTen() + " vừa thêm ứng viên " + created.getHoTen() + " (#" + created.getMaHoSo() + ").",
                    "/candidates"
            );
        } else if (ownerId != null && !ownerId.equals(actor.maNhanVien())) {
            thongBaoService.notifyUser(
                    ownerId,
                    actor.maNhanVien(),
                    "ASSIGN",
                    "Bạn được gán ứng viên mới",
                    actor.hoTen() + " đã gán ứng viên " + created.getHoTen() + " (#" + created.getMaHoSo() + ") cho bạn phụ trách.",
                    "/candidates"
            );
        }

        return ResponseEntity.status(HttpStatus.CREATED).body(UngVienResponse.from(created));
    }

    @PutMapping("/{maHoSo}")
    public UngVienResponse update(@PathVariable String maHoSo, @RequestBody NhanSuCapCao body) {
        AuthUserPrincipal user = currentUserHelper.requireCurrentUser();
        NhanSuCapCao existing = service.getById(maHoSo);
        currentUserHelper.requireCanEditPerson(existing.getNhanVien());

        String oldStatus = existing.getTrangThai();
        String oldOwnerId = existing.getNhanVien() != null ? existing.getNhanVien().getMaNhanVien() : null;

        if (user.isHr()) {
            User owner = new User();
            owner.setMaNhanVien(user.maNhanVien());
            body.setNhanVien(owner);
        } else if (body.getNhanVien() == null || body.getNhanVien().getMaNhanVien() == null) {
            body.setNhanVien(existing.getNhanVien());
        }
        NhanSuCapCao updated = service.update(maHoSo, body);

        String newStatus = updated.getTrangThai();
        String newOwnerId = updated.getNhanVien() != null ? updated.getNhanVien().getMaNhanVien() : null;

        if (newOwnerId != null && !newOwnerId.equals(oldOwnerId)) {
            thongBaoService.notifyUser(
                    newOwnerId,
                    user.maNhanVien(),
                    "ASSIGN",
                    "Bạn được gán phụ trách ứng viên",
                    user.hoTen() + " đã chuyển ứng viên " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") cho bạn phụ trách.",
                    "/candidates"
            );
        }

        if (newStatus != null && !newStatus.equals(oldStatus)) {
            if (user.isHr()) {
                thongBaoService.notifyByRoles(
                        List.of("ADMIN", "LEADER"),
                        user.maNhanVien(),
                        "STATUS",
                        "Cập nhật trạng thái ứng viên",
                        user.hoTen() + " đã chuyển ứng viên " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") sang \"" + newStatus + "\".",
                        "/candidates"
                );
            } else if (newOwnerId != null) {
                thongBaoService.notifyUser(
                        newOwnerId,
                        user.maNhanVien(),
                        "STATUS",
                        "Trạng thái ứng viên thay đổi",
                        user.hoTen() + " đã chuyển ứng viên " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") sang \"" + newStatus + "\".",
                        "/candidates"
                );
            }
        }

        return UngVienResponse.from(updated);
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
        currentUserHelper.requireAdmin();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        NhanSuCapCao existing = service.getById(maHoSo);
        String ownerId = existing.getNhanVien() != null ? existing.getNhanVien().getMaNhanVien() : null;
        service.delete(maHoSo);
        if (ownerId != null) {
            thongBaoService.notifyUser(
                    ownerId,
                    actor.maNhanVien(),
                    "SYSTEM",
                    "Hồ sơ ứng viên đã bị xóa",
                    actor.hoTen() + " đã xóa hồ sơ ứng viên " + existing.getHoTen() + " (#" + maHoSo + ").",
                    "/candidates"
            );
        }
        return ResponseEntity.noContent().build();
    }

    @PostMapping(value = "/{maHoSo}/cv", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public UngVienResponse uploadCv(@PathVariable String maHoSo, @RequestParam("file") MultipartFile file) {
        NhanSuCapCao existing = service.getById(maHoSo);
        currentUserHelper.requireCanEditPerson(existing.getNhanVien());
        return UngVienResponse.from(service.uploadCv(maHoSo, file));
    }

    @GetMapping("/{maHoSo}/cv")
    public ResponseEntity<Resource> downloadCv(@PathVariable String maHoSo) {
        NhanSuCapCao existing = service.getById(maHoSo);
        String ownerId = existing.getNhanVien() != null ? existing.getNhanVien().getMaNhanVien() : null;
        currentUserHelper.requireCanViewRecord(ownerId);

        NhanSuCapCaoService.CvFileData cvData = service.getCvFile(maHoSo);
        ContentDisposition disposition = ContentDisposition.inline()
                .filename(cvData.fileName(), StandardCharsets.UTF_8)
                .build();

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(cvData.contentType()))
                .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                .body(cvData.resource());
    }

    @DeleteMapping("/{maHoSo}/cv")
    public UngVienResponse deleteCv(@PathVariable String maHoSo) {
        NhanSuCapCao existing = service.getById(maHoSo);
        currentUserHelper.requireCanEditPerson(existing.getNhanVien());
        return UngVienResponse.from(service.deleteCv(maHoSo));
    }
}
