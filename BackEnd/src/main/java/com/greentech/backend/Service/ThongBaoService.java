package com.greentech.backend.service;

import com.greentech.backend.entity.ThongBao;
import com.greentech.backend.entity.User;
import com.greentech.backend.repository.ThongBaoRepository;
import com.greentech.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ThongBaoService {

    private final ThongBaoRepository thongBaoRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<ThongBao> getForUser(String maNhanVien, int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 50));
        return thongBaoRepository.findByNguoiNhanOrderByNgayTaoDesc(maNhanVien, PageRequest.of(0, safeLimit));
    }

    @Transactional(readOnly = true)
    public long countUnread(String maNhanVien) {
        return thongBaoRepository.countByNguoiNhanAndDaDocFalse(maNhanVien);
    }

    @Transactional
    public ThongBao markRead(Long id, String maNhanVien) {
        ThongBao tb = thongBaoRepository.findByIdAndNguoiNhan(id, maNhanVien)
                .orElseThrow(() -> new EntityNotFoundException("Không tìm thấy thông báo"));
        if (!Boolean.TRUE.equals(tb.getDaDoc())) {
            tb.setDaDoc(true);
            return thongBaoRepository.save(tb);
        }
        return tb;
    }

    @Transactional
    public int markAllRead(String maNhanVien) {
        return thongBaoRepository.markAllReadByNguoiNhan(maNhanVien);
    }

    @Transactional
    public void notifyUser(String recipientId, String actorId, String loai, String tieuDe, String noiDung, String duongDan) {
        if (recipientId == null || recipientId.isBlank()) return;
        if (actorId != null && actorId.equals(recipientId)) return;

        ThongBao tb = ThongBao.builder()
                .nguoiNhan(recipientId)
                .loai(loai)
                .tieuDe(tieuDe)
                .noiDung(noiDung)
                .duongDan(duongDan)
                .daDoc(false)
                .build();
        thongBaoRepository.save(tb);
    }

    @Transactional
    public void notifyByRoles(Collection<String> roles, String actorId, String loai, String tieuDe, String noiDung, String duongDan) {
        if (roles == null || roles.isEmpty()) return;
        Set<String> targetRoles = roles.stream()
                .map(r -> r.trim().toUpperCase())
                .collect(Collectors.toSet());

        List<User> recipients = userRepository.findByDaXoaFalse().stream()
                .filter(u -> Boolean.TRUE.equals(u.getTrangThai()))
                .filter(u -> u.getMaVaiTro() != null && targetRoles.contains(u.getMaVaiTro().trim().toUpperCase()))
                .filter(u -> actorId == null || !actorId.equals(u.getMaNhanVien()))
                .toList();

        if (recipients.isEmpty()) return;

        List<ThongBao> batch = recipients.stream()
                .map(u -> ThongBao.builder()
                        .nguoiNhan(u.getMaNhanVien())
                        .loai(loai)
                        .tieuDe(tieuDe)
                        .noiDung(noiDung)
                        .duongDan(duongDan)
                        .daDoc(false)
                        .build())
                .toList();
        thongBaoRepository.saveAll(batch);
    }
}
