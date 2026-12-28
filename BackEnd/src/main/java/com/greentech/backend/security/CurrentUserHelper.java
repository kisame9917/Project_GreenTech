package com.greentech.backend.security;

import com.greentech.backend.entity.User;
import com.greentech.backend.repository.UserRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

@Component
public class CurrentUserHelper {

    private final UserRepository userRepository;

    public CurrentUserHelper(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public AuthUserPrincipal requireCurrentUser() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !(auth.getPrincipal() instanceof AuthUserPrincipal principal)) {
            throw new SecurityException("Vui lòng đăng nhập để tiếp tục");
        }
        return principal;
    }

    public void requireAdmin() {
        AuthUserPrincipal user = requireCurrentUser();
        if (!user.isAdmin()) {
            throw new AccessDeniedException("Chỉ ADMIN mới có quyền thực hiện thao tác này");
        }
    }

    public void requireAdminOrLeader() {
        AuthUserPrincipal user = requireCurrentUser();
        if (!user.isAdmin() && !user.isLeader()) {
            throw new AccessDeniedException("Chỉ ADMIN hoặc LEADER mới có quyền thực hiện thao tác này");
        }
    }

    public void requireOwnerOrAdmin(String ownerMaNhanVien) {
        AuthUserPrincipal user = requireCurrentUser();
        if (user.isAdmin()) {
            return;
        }
        if (ownerMaNhanVien == null || !ownerMaNhanVien.equals(user.maNhanVien())) {
            throw new AccessDeniedException("Bạn chỉ có quyền thao tác trên dữ liệu của chính mình");
        }
    }

    public void requireCanEditPerson(User existingOwner) {
        AuthUserPrincipal user = requireCurrentUser();
        if (user.isAdmin()) {
            return;
        }
        String ownerId = existingOwner != null ? existingOwner.getMaNhanVien() : null;
        if (ownerId != null && ownerId.equals(user.maNhanVien())) {
            return;
        }
        if (user.isLeader() && existingOwner != null && "HR".equalsIgnoreCase(existingOwner.getMaVaiTro())) {
            return;
        }
        throw new AccessDeniedException("Bạn không có quyền chỉnh sửa hồ sơ này");
    }

    public void requireCanViewRecord(String ownerMaNhanVien) {
        AuthUserPrincipal user = requireCurrentUser();
        if (user.isAdmin() || user.isLeader()) {
            return;
        }
        if (ownerMaNhanVien == null || !ownerMaNhanVien.equals(user.maNhanVien())) {
            throw new AccessDeniedException("Bạn chỉ có quyền xem dữ liệu của chính mình");
        }
    }

    public User resolveOwnerForCreate(User requestedNhanVien) {
        AuthUserPrincipal current = requireCurrentUser();
        String requestedId = (requestedNhanVien != null && requestedNhanVien.getMaNhanVien() != null)
                ? requestedNhanVien.getMaNhanVien().trim()
                : "";

        if (current.isHr() || requestedId.isEmpty() || requestedId.equals(current.maNhanVien())) {
            User self = new User();
            self.setMaNhanVien(current.maNhanVien());
            return self;
        }

        // ADMIN hoặc LEADER chọn gán cho nhân viên khác: chỉ cho phép chọn HR đang còn làm việc
        User target = userRepository.findByMaNhanVienAndDaXoaFalse(requestedId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy nhân viên với mã: " + requestedId));

        if (!Boolean.TRUE.equals(target.getTrangThai()) || !"HR".equalsIgnoreCase(target.getMaVaiTro())) {
            throw new IllegalArgumentException("Chỉ được phép gán cho nhân viên HR đang còn làm việc");
        }

        User owner = new User();
        owner.setMaNhanVien(target.getMaNhanVien());
        return owner;
    }
}
