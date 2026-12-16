package com.greentech.backend.controller;

import com.greentech.backend.dto.LaoDongPhoThongResponse;
import com.greentech.backend.entity.LaoDongPhoThong;
import com.greentech.backend.service.LaoDongPhoThongService;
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
@RequestMapping("/api/cong-nhan")
@RequiredArgsConstructor
public class LaoDongPhoThongController {

    private final LaoDongPhoThongService laoDongPhoThongService;

    @GetMapping
    public ResponseEntity<List<LaoDongPhoThongResponse>> getAll(
            @RequestParam(required = false) String maDuAn,
            @RequestParam(required = false) String maNhanVien
    ) {
        List<LaoDongPhoThong> list;
        if (maDuAn != null && !maDuAn.isBlank()) {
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
        return ResponseEntity.ok(LaoDongPhoThongResponse.fromEntity(laoDongPhoThongService.getById(maHoSo)));
    }

    @PostMapping
    public ResponseEntity<LaoDongPhoThongResponse> create(@RequestBody LaoDongPhoThong request) {
        LaoDongPhoThong created = laoDongPhoThongService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(LaoDongPhoThongResponse.fromEntity(created));
    }

    @PutMapping("/{maHoSo}")
    public ResponseEntity<LaoDongPhoThongResponse> update(
            @PathVariable String maHoSo,
            @RequestBody LaoDongPhoThong request
    ) {
        LaoDongPhoThong updated = laoDongPhoThongService.update(maHoSo, request);
        return ResponseEntity.ok(LaoDongPhoThongResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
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
