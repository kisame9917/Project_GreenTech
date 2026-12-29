package com.greentech.backend.controller;

import com.greentech.backend.dto.DuAnUngVienResponse;
import com.greentech.backend.entity.DuAnUngVien;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.DuAnUngVienService;
import com.greentech.backend.service.ThongBaoService;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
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
@RequestMapping("/api/du-an-ung-vien")
@RequiredArgsConstructor
public class DuAnUngVienController {

    private final DuAnUngVienService duAnUngVienService;
    private final CurrentUserHelper currentUserHelper;
    private final ThongBaoService thongBaoService;

    @GetMapping
    public ResponseEntity<List<DuAnUngVienResponse>> getAll(
            @RequestParam(required = false) String maNhaMay
    ) {
        boolean isHr = currentUserHelper.requireCurrentUser().isHr();
        List<DuAnUngVien> list = (maNhaMay != null && !maNhaMay.isBlank())
                ? duAnUngVienService.getByNhaMay(maNhaMay)
                : duAnUngVienService.getAll();

        List<DuAnUngVienResponse> result = list.stream()
                .filter(d -> !isHr || Boolean.TRUE.equals(d.getTrangThai()))
                .map(DuAnUngVienResponse::fromEntity)
                .toList();
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{maDuAn}")
    public ResponseEntity<DuAnUngVienResponse> getById(@PathVariable String maDuAn) {
        return ResponseEntity.ok(DuAnUngVienResponse.fromEntity(duAnUngVienService.getById(maDuAn)));
    }

    @PostMapping
    public ResponseEntity<DuAnUngVienResponse> create(@RequestBody DuAnUngVien request) {
        currentUserHelper.requireAdminOrLeader();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        DuAnUngVien created = duAnUngVienService.create(request);
        thongBaoService.notifyByRoles(
                List.of("ADMIN", "LEADER", "HR"),
                actor.maNhanVien(),
                "PROJECT",
                "Dự án ứng viên mới",
                actor.hoTen() + " vừa tạo dự án ứng viên \"" + created.getTenDuAn() + "\" (#" + created.getMaDuAn() + ").",
                "/candidate-projects"
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(DuAnUngVienResponse.fromEntity(created));
    }

    @PutMapping("/{maDuAn}")
    public ResponseEntity<DuAnUngVienResponse> update(
            @PathVariable String maDuAn,
            @RequestBody DuAnUngVien request
    ) {
        currentUserHelper.requireAdminOrLeader();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        Boolean oldStatus = duAnUngVienService.getById(maDuAn).getTrangThai();
        DuAnUngVien updated = duAnUngVienService.update(maDuAn, request);
        if (updated.getTrangThai() != null && !updated.getTrangThai().equals(oldStatus)) {
            String statusLabel = Boolean.TRUE.equals(updated.getTrangThai()) ? "Đang chạy" : "Đã đóng";
            thongBaoService.notifyByRoles(
                    List.of("ADMIN", "LEADER", "HR"),
                    actor.maNhanVien(),
                    "PROJECT",
                    "Trạng thái dự án ứng viên thay đổi",
                    actor.hoTen() + " đã chuyển dự án \"" + updated.getTenDuAn() + "\" (#" + updated.getMaDuAn() + ") sang \"" + statusLabel + "\".",
                    "/candidate-projects"
            );
        }
        return ResponseEntity.ok(DuAnUngVienResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maDuAn}")
    public ResponseEntity<Void> delete(@PathVariable String maDuAn) {
        currentUserHelper.requireAdmin();
        duAnUngVienService.delete(maDuAn);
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
