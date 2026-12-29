package com.greentech.backend.controller;

import com.greentech.backend.entity.NhaMay;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.NhaMayService;
import com.greentech.backend.service.ThongBaoService;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/nha-may")
public class NhaMayController {

    private final NhaMayService nhaMayService;
    private final CurrentUserHelper currentUserHelper;
    private final ThongBaoService thongBaoService;

    public NhaMayController(NhaMayService nhaMayService, CurrentUserHelper currentUserHelper, ThongBaoService thongBaoService) {
        this.nhaMayService = nhaMayService;
        this.currentUserHelper = currentUserHelper;
        this.thongBaoService = thongBaoService;
    }

    @GetMapping
    public List<NhaMay> listFactories() {
        boolean isHr = currentUserHelper.requireCurrentUser().isHr();
        return nhaMayService.getAll().stream()
                .filter(nm -> !isHr || Boolean.TRUE.equals(nm.getTrangThaiHopTac()))
                .toList();
    }

    @GetMapping("/{id}")
    public NhaMay getFactory(@PathVariable("id") String maNhaMay) {
        return nhaMayService.getById(maNhaMay);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public NhaMay createFactory(@RequestBody NhaMay payload) {
        currentUserHelper.requireAdminOrLeader();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        NhaMay created = nhaMayService.create(payload);
        thongBaoService.notifyByRoles(
                List.of("ADMIN", "LEADER"),
                actor.maNhanVien(),
                "SYSTEM",
                "Nhà máy đối tác mới",
                actor.hoTen() + " vừa thêm nhà máy \"" + created.getTenNhaMay() + "\" (#" + created.getMaNhaMay() + ").",
                "/factories"
        );
        return created;
    }

    @PutMapping("/{id}")
    public NhaMay updateFactory(@PathVariable("id") String maNhaMay, @RequestBody NhaMay payload) {
        currentUserHelper.requireAdminOrLeader();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        Boolean oldStatus = nhaMayService.getById(maNhaMay).getTrangThaiHopTac();
        NhaMay updated = nhaMayService.update(maNhaMay, payload);
        if (updated.getTrangThaiHopTac() != null && !updated.getTrangThaiHopTac().equals(oldStatus)) {
            String label = Boolean.TRUE.equals(updated.getTrangThaiHopTac()) ? "Hoạt động" : "Ngừng hợp tác";
            thongBaoService.notifyByRoles(
                    List.of("ADMIN", "LEADER"),
                    actor.maNhanVien(),
                    "SYSTEM",
                    "Trạng thái hợp tác nhà máy thay đổi",
                    actor.hoTen() + " đã chuyển nhà máy \"" + updated.getTenNhaMay() + "\" sang \"" + label + "\".",
                    "/factories"
            );
        }
        return updated;
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteFactory(@PathVariable("id") String maNhaMay) {
        currentUserHelper.requireAdmin();
        nhaMayService.delete(maNhaMay);
    }

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<Map<String, String>> notFound(EntityNotFoundException e) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> badRequest(IllegalArgumentException e) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", e.getMessage()));
    }
}
