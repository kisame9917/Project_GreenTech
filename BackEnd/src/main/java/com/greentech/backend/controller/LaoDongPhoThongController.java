package com.greentech.backend.controller;

import com.greentech.backend.dto.LaoDongPhoThongResponse;
import com.greentech.backend.entity.LaoDongPhoThong;
import com.greentech.backend.entity.User;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.LaoDongPhoThongService;
import com.greentech.backend.service.ThongBaoService;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/cong-nhan")
@RequiredArgsConstructor
public class LaoDongPhoThongController {

    private final LaoDongPhoThongService laoDongPhoThongService;
    private final CurrentUserHelper currentUserHelper;
    private final ThongBaoService thongBaoService;

    @GetMapping
    public ResponseEntity<List<LaoDongPhoThongResponse>> getAll(
            @RequestParam(required = false) String maDuAn,
            @RequestParam(required = false) String maNhanVien
    ) {
        AuthUserPrincipal user = currentUserHelper.requireCurrentUser();
        List<LaoDongPhoThong> list;
        if (user.isHr()) {
            list = laoDongPhoThongService.getByNhanVien(user.maNhanVien());
            if (maDuAn != null && !maDuAn.isBlank()) {
                list = list.stream()
                        .filter(item -> item.getDuAnCongNhan() != null && maDuAn.equals(item.getDuAnCongNhan().getMaDuAn()))
                        .toList();
            }
        } else if (maDuAn != null && !maDuAn.isBlank()) {
            list = laoDongPhoThongService.getByDuAn(maDuAn);
        } else if (maNhanVien != null && !maNhanVien.isBlank()) {
            list = laoDongPhoThongService.getByNhanVien(maNhanVien);
        } else {
            list = laoDongPhoThongService.getAll();
        }

        List<LaoDongPhoThongResponse> result = list.stream()
                .map(LaoDongPhoThongResponse::fromEntity)
                .toList();
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{maHoSo}")
    public ResponseEntity<LaoDongPhoThongResponse> getById(@PathVariable String maHoSo) {
        LaoDongPhoThong entity = laoDongPhoThongService.getById(maHoSo);
        String ownerId = entity.getNhanVien() != null ? entity.getNhanVien().getMaNhanVien() : null;
        currentUserHelper.requireCanViewRecord(ownerId);
        return ResponseEntity.ok(LaoDongPhoThongResponse.fromEntity(entity));
    }

    @PostMapping
    public ResponseEntity<LaoDongPhoThongResponse> create(@RequestBody LaoDongPhoThong request) {
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        request.setNhanVien(currentUserHelper.resolveOwnerForCreate(request.getNhanVien()));
        LaoDongPhoThong created = laoDongPhoThongService.create(request);

        String ownerId = created.getNhanVien() != null ? created.getNhanVien().getMaNhanVien() : null;
        if (actor.isHr()) {
            thongBaoService.notifyByRoles(
                    List.of("ADMIN", "LEADER"),
                    actor.maNhanVien(),
                    "CREATE",
                    "Công nhân mới được đăng ký",
                    actor.hoTen() + " vừa thêm công nhân " + created.getHoTen() + " (#" + created.getMaHoSo() + ").",
                    "/workers"
            );
        } else if (ownerId != null && !ownerId.equals(actor.maNhanVien())) {
            thongBaoService.notifyUser(
                    ownerId,
                    actor.maNhanVien(),
                    "ASSIGN",
                    "Bạn được gán công nhân mới",
                    actor.hoTen() + " đã gán công nhân " + created.getHoTen() + " (#" + created.getMaHoSo() + ") cho bạn phụ trách.",
                    "/workers"
            );
        }

        return ResponseEntity.status(HttpStatus.CREATED).body(LaoDongPhoThongResponse.fromEntity(created));
    }

    @PutMapping("/{maHoSo}")
    public ResponseEntity<LaoDongPhoThongResponse> update(
            @PathVariable String maHoSo,
            @RequestBody LaoDongPhoThong request
    ) {
        AuthUserPrincipal user = currentUserHelper.requireCurrentUser();
        LaoDongPhoThong existing = laoDongPhoThongService.getById(maHoSo);
        currentUserHelper.requireCanEditPerson(existing.getNhanVien());

        String oldStatus = existing.getTrangThai();
        String oldOwnerId = existing.getNhanVien() != null ? existing.getNhanVien().getMaNhanVien() : null;

        if (user.isHr()) {
            User owner = new User();
            owner.setMaNhanVien(user.maNhanVien());
            request.setNhanVien(owner);
        } else if (request.getNhanVien() == null || request.getNhanVien().getMaNhanVien() == null) {
            request.setNhanVien(existing.getNhanVien());
        }
        LaoDongPhoThong updated = laoDongPhoThongService.update(maHoSo, request);

        String newStatus = updated.getTrangThai();
        String newOwnerId = updated.getNhanVien() != null ? updated.getNhanVien().getMaNhanVien() : null;

        if (newOwnerId != null && !newOwnerId.equals(oldOwnerId)) {
            thongBaoService.notifyUser(
                    newOwnerId,
                    user.maNhanVien(),
                    "ASSIGN",
                    "Bạn được gán phụ trách công nhân",
                    user.hoTen() + " đã chuyển công nhân " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") cho bạn phụ trách.",
                    "/workers"
            );
        }

        if (newStatus != null && !newStatus.equals(oldStatus)) {
            if (user.isHr()) {
                thongBaoService.notifyByRoles(
                        List.of("ADMIN", "LEADER"),
                        user.maNhanVien(),
                        "STATUS",
                        "Cập nhật trạng thái công nhân",
                        user.hoTen() + " đã chuyển công nhân " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") sang \"" + newStatus + "\".",
                        "/workers"
                );
            } else if (newOwnerId != null) {
                thongBaoService.notifyUser(
                        newOwnerId,
                        user.maNhanVien(),
                        "STATUS",
                        "Trạng thái công nhân thay đổi",
                        user.hoTen() + " đã chuyển công nhân " + updated.getHoTen() + " (#" + updated.getMaHoSo() + ") sang \"" + newStatus + "\".",
                        "/workers"
                );
            }
        }

        return ResponseEntity.ok(LaoDongPhoThongResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
        currentUserHelper.requireAdmin();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        LaoDongPhoThong existing = laoDongPhoThongService.getById(maHoSo);
        String ownerId = existing.getNhanVien() != null ? existing.getNhanVien().getMaNhanVien() : null;
        laoDongPhoThongService.delete(maHoSo);
        if (ownerId != null) {
            thongBaoService.notifyUser(
                    ownerId,
                    actor.maNhanVien(),
                    "SYSTEM",
                    "Hồ sơ công nhân đã bị xóa",
                    actor.hoTen() + " đã xóa hồ sơ công nhân " + existing.getHoTen() + " (#" + maHoSo + ").",
                    "/workers"
            );
        }
        return ResponseEntity.noContent().build();
    }

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<Map<String, String>> handleNotFound(EntityNotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", ex.getMessage()));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleBadRequest(IllegalArgumentException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", ex.getMessage()));
    }
}
