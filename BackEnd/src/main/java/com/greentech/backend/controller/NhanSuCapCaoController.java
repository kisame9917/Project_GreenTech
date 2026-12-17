package com.greentech.backend.controller;

import com.greentech.backend.entity.NhanSuCapCao;
import com.greentech.backend.entity.User;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.NhanSuCapCaoService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/ung-vien")
@RequiredArgsConstructor
public class NhanSuCapCaoController {

    private final NhanSuCapCaoService service;
    private final CurrentUserHelper currentUserHelper;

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
        body.setNhanVien(currentUserHelper.resolveOwnerForCreate(body.getNhanVien()));
        NhanSuCapCao created = service.create(body);
        return ResponseEntity.status(HttpStatus.CREATED).body(UngVienResponse.from(created));
    }

    @PutMapping("/{maHoSo}")
    public UngVienResponse update(@PathVariable String maHoSo, @RequestBody NhanSuCapCao body) {
        AuthUserPrincipal user = currentUserHelper.requireCurrentUser();
        NhanSuCapCao existing = service.getById(maHoSo);
        currentUserHelper.requireCanEditPerson(existing.getNhanVien());

        if (user.isHr()) {
            User owner = new User();
            owner.setMaNhanVien(user.maNhanVien());
            body.setNhanVien(owner);
        } else if (body.getNhanVien() == null || body.getNhanVien().getMaNhanVien() == null) {
            body.setNhanVien(existing.getNhanVien());
        }
        return UngVienResponse.from(service.update(maHoSo, body));
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
        currentUserHelper.requireAdmin();
        service.delete(maHoSo);
        return ResponseEntity.noContent().build();
    }
}
