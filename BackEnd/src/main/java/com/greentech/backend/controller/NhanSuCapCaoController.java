package com.greentech.backend.controller;

import com.greentech.backend.dto.NhanSuCapCaoResponse;
import com.greentech.backend.entity.NhanSuCapCao;
import com.greentech.backend.service.NhanSuCapCaoService;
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
@RequestMapping("/api/ung-vien")
@RequiredArgsConstructor
public class NhanSuCapCaoController {

    private final NhanSuCapCaoService nhanSuCapCaoService;

    @GetMapping
    public ResponseEntity<List<NhanSuCapCaoResponse>> getAll(
            @RequestParam(required = false) String maDuAn,
            @RequestParam(required = false) String maNhanVien
    ) {
        List<NhanSuCapCao> list;
        if (maDuAn != null && !maDuAn.isBlank()) {
            list = nhanSuCapCaoService.getByDuAn(maDuAn);
        } else if (maNhanVien != null && !maNhanVien.isBlank()) {
            list = nhanSuCapCaoService.getByNhanVien(maNhanVien);
        } else {
            list = nhanSuCapCaoService.getAll();
        }

        List<NhanSuCapCaoResponse> result = list.stream()
                .map(NhanSuCapCaoResponse::fromEntity)
                .toList();
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{maHoSo}")
    public ResponseEntity<NhanSuCapCaoResponse> getById(@PathVariable String maHoSo) {
        return ResponseEntity.ok(NhanSuCapCaoResponse.fromEntity(nhanSuCapCaoService.getById(maHoSo)));
    }

    @PostMapping
    public ResponseEntity<NhanSuCapCaoResponse> create(@RequestBody NhanSuCapCao request) {
        NhanSuCapCao created = nhanSuCapCaoService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(NhanSuCapCaoResponse.fromEntity(created));
    }

    @PutMapping("/{maHoSo}")
    public ResponseEntity<NhanSuCapCaoResponse> update(
            @PathVariable String maHoSo,
            @RequestBody NhanSuCapCao request
    ) {
        NhanSuCapCao updated = nhanSuCapCaoService.update(maHoSo, request);
        return ResponseEntity.ok(NhanSuCapCaoResponse.fromEntity(updated));
    }

    @DeleteMapping("/{maHoSo}")
    public ResponseEntity<Void> delete(@PathVariable String maHoSo) {
        nhanSuCapCaoService.delete(maHoSo);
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
