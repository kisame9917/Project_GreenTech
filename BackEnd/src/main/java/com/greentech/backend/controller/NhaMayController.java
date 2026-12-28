package com.greentech.backend.controller;

import com.greentech.backend.entity.NhaMay;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.NhaMayService;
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

    public NhaMayController(NhaMayService nhaMayService, CurrentUserHelper currentUserHelper) {
        this.nhaMayService = nhaMayService;
        this.currentUserHelper = currentUserHelper;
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
        return nhaMayService.create(payload);
    }

    @PutMapping("/{id}")
    public NhaMay updateFactory(@PathVariable("id") String maNhaMay, @RequestBody NhaMay payload) {
        currentUserHelper.requireAdminOrLeader();
        return nhaMayService.update(maNhaMay, payload);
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
