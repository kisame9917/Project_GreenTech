package com.greentech.backend.controller;

import com.greentech.backend.dto.LaoDongPhoThongResponse;
import com.greentech.backend.entity.LaoDongPhoThong;
import com.greentech.backend.entity.User;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.LaoDongPhoThongService;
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
        request.setNhanVien(currentUserHelper.resolveOwnerForCreate(request.getNhanVien()));
        LaoDongPhoThong created = laoDongPhoThongService.create(request);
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

        if (user.isHr()) {
            User owner = new User();
            owner.setMaNhanVien(user.maNhanVien());
            request.setNhanVien(owner);
        } else if (request.getNhanVien() == null || request.getNhanVien().getMaNhanVien() == null) {
            request.setNhanVien(existing.getNhanVien());
        }
        LaoDongPhoThong updated = laoDongPhoThongService.update(maHoSo, request);
        return ResponseEntity.ok(LaoDongPhoThongResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
        currentUserHelper.requireAdmin();
        laoDongPhoThongService.delete(maHoSo);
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
