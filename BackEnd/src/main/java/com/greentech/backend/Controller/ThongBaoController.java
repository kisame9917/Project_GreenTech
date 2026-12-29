package com.greentech.backend.controller;

import com.greentech.backend.entity.ThongBao;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.ThongBaoService;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/thong-bao")
@RequiredArgsConstructor
public class ThongBaoController {

    private final ThongBaoService thongBaoService;
    private final CurrentUserHelper currentUserHelper;

    public record ThongBaoItem(
            Long id,
            String loai,
            String tieuDe,
            String noiDung,
            String duongDan,
            Boolean daDoc,
            LocalDateTime ngayTao
    ) {
        public static ThongBaoItem from(ThongBao tb) {
            return new ThongBaoItem(
                    tb.getId(),
                    tb.getLoai(),
                    tb.getTieuDe(),
                    tb.getNoiDung(),
                    tb.getDuongDan(),
                    tb.getDaDoc(),
                    tb.getNgayTao()
            );
        }
    }

    public record ThongBaoListResponse(
            long unreadCount,
            List<ThongBaoItem> items
    ) {}

    @GetMapping
    public ThongBaoListResponse list(@RequestParam(defaultValue = "15") int limit) {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        String userId = current.maNhanVien();
        long unread = thongBaoService.countUnread(userId);
        List<ThongBaoItem> items = thongBaoService.getForUser(userId, limit)
                .stream()
                .map(ThongBaoItem::from)
                .toList();
        return new ThongBaoListResponse(unread, items);
    }

    @PatchMapping("/{id}/read")
    public ThongBaoItem markRead(@PathVariable Long id) {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        return ThongBaoItem.from(thongBaoService.markRead(id, current.maNhanVien()));
    }

    @PatchMapping("/read-all")
    public Map<String, Object> markAllRead() {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        int updated = thongBaoService.markAllRead(current.maNhanVien());
        return Map.of("updated", updated);
    }

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<Map<String, String>> notFound(EntityNotFoundException e) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
    }
}
