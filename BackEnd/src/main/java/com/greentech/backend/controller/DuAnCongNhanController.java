package com.greentech.backend.controller;

import com.greentech.backend.dto.DuAnCongNhanResponse;
import com.greentech.backend.entity.DuAnCongNhan;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.DuAnCongNhanService;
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
@RequestMapping("/api/du-an-cong-nhan")
@RequiredArgsConstructor
public class DuAnCongNhanController {

    private final DuAnCongNhanService duAnCongNhanService;
    private final CurrentUserHelper currentUserHelper;

    @GetMapping
    public ResponseEntity<List<DuAnCongNhanResponse>> getAll(
            @RequestParam(required = false) String maNhaMay
    ) {
        boolean isHr = currentUserHelper.requireCurrentUser().isHr();
        List<DuAnCongNhan> list = (maNhaMay != null && !maNhaMay.isBlank())
                ? duAnCongNhanService.getByNhaMay(maNhaMay)
                : duAnCongNhanService.getAll();

        List<DuAnCongNhanResponse> result = list.stream()
                .filter(d -> !isHr || Boolean.TRUE.equals(d.getTrangThai()))
                .map(DuAnCongNhanResponse::fromEntity)
                .toList();
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{maDuAn}")
    public ResponseEntity<DuAnCongNhanResponse> getById(@PathVariable String maDuAn) {
        return ResponseEntity.ok(DuAnCongNhanResponse.fromEntity(duAnCongNhanService.getById(maDuAn)));
    }

    @PostMapping
    public ResponseEntity<DuAnCongNhanResponse> create(@RequestBody DuAnCongNhan request) {
        currentUserHelper.requireAdminOrLeader();
        DuAnCongNhan created = duAnCongNhanService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(DuAnCongNhanResponse.fromEntity(created));
    }

    @PutMapping("/{maDuAn}")
    public ResponseEntity<DuAnCongNhanResponse> update(
            @PathVariable String maDuAn,
            @RequestBody DuAnCongNhan request
    ) {
        currentUserHelper.requireAdminOrLeader();
        DuAnCongNhan updated = duAnCongNhanService.update(maDuAn, request);
        return ResponseEntity.ok(DuAnCongNhanResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maDuAn}")
    public ResponseEntity<Void> delete(@PathVariable String maDuAn) {
        currentUserHelper.requireAdmin();
        duAnCongNhanService.delete(maDuAn);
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
