package com.greentech.backend.controller;

import com.greentech.backend.dto.LoginResponse;
import com.greentech.backend.entity.User;
import com.greentech.backend.security.AuthUserPrincipal;
import com.greentech.backend.security.CurrentUserHelper;
import com.greentech.backend.service.ThongBaoService;
import com.greentech.backend.service.UserService;
import jakarta.persistence.EntityNotFoundException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;
    private final CurrentUserHelper currentUserHelper;
    private final ThongBaoService thongBaoService;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public UserController(UserService userService, CurrentUserHelper currentUserHelper, ThongBaoService thongBaoService) {
        this.userService = userService;
        this.currentUserHelper = currentUserHelper;
        this.thongBaoService = thongBaoService;
    }

    @GetMapping
    public List<LoginResponse> listUsers() {
        currentUserHelper.requireAdmin();
        return userService.getAllForAdmin().stream()
                .filter(u -> u.getMaVaiTro() == null || !"ADMIN".equalsIgnoreCase(u.getMaVaiTro().trim()))
                .map(LoginResponse::fromUser)
                .toList();
    }

    @GetMapping("/active-hr")
    public List<LoginResponse> listActiveHr() {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        if (!current.isAdmin() && !current.isLeader()) {
            throw new AccessDeniedException("Chỉ ADMIN và LEADER mới có quyền xem danh sách HR");
        }
        return userService.getAll().stream()
                .filter(u -> "HR".equalsIgnoreCase(u.getMaVaiTro()) && Boolean.TRUE.equals(u.getTrangThai()))
                .map(LoginResponse::fromUser)
                .toList();
    }

    @GetMapping("/me")
    public LoginResponse getMyProfile() {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        User user = userService.getById(current.maNhanVien());
        return LoginResponse.fromUser(user);
    }

    @PutMapping("/me")
    public LoginResponse updateMyProfile(@RequestBody User payload, HttpServletRequest httpRequest) {
        AuthUserPrincipal current = currentUserHelper.requireCurrentUser();
        User safeUpdate = new User();
        safeUpdate.setHoTen(payload.getHoTen());
        safeUpdate.setTenDangNhap(payload.getTenDangNhap());
        safeUpdate.setSoDienThoai(payload.getSoDienThoai());
        safeUpdate.setMatKhau(payload.getMatKhau());
        encodePasswordIfPresent(safeUpdate);

        User saved = userService.update(current.maNhanVien(), safeUpdate);

        // Refresh Spring Security principal in session
        String role = saved.getMaVaiTro() != null ? saved.getMaVaiTro().toUpperCase() : "HR";
        AuthUserPrincipal updatedPrincipal = new AuthUserPrincipal(
                saved.getMaNhanVien(),
                saved.getTenDangNhap(),
                saved.getHoTen(),
                saved.getMaVaiTro()
        );
        UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                updatedPrincipal,
                null,
                List.of(new SimpleGrantedAuthority("ROLE_" + role))
        );
        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(auth);
        SecurityContextHolder.setContext(context);
        HttpSession session = httpRequest.getSession(false);
        if (session != null) {
            session.setAttribute(HttpSessionSecurityContextRepository.SPRING_SECURITY_CONTEXT_KEY, context);
        }

        return LoginResponse.fromUser(saved);
    }

    @GetMapping("/{id}")
    public LoginResponse getUser(@PathVariable("id") String maNhanVien) {
        currentUserHelper.requireAdmin();
        User target = userService.getById(maNhanVien);
        if ("ADMIN".equalsIgnoreCase(target.getMaVaiTro())) {
            throw new AccessDeniedException("Không được phép truy cập tài khoản ADMIN");
        }
        return LoginResponse.fromUser(target);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public LoginResponse createUser(@RequestBody User payload) {
        currentUserHelper.requireAdmin();
        if ("ADMIN".equalsIgnoreCase(payload.getMaVaiTro())) {
            throw new IllegalArgumentException("Chỉ được phép có 1 tài khoản ADMIN trong hệ thống");
        }
        encodePasswordIfPresent(payload);
        return LoginResponse.fromUser(userService.create(payload));
    }

    @PutMapping("/{id}")
    public LoginResponse updateUser(@PathVariable("id") String maNhanVien, @RequestBody User payload) {
        currentUserHelper.requireAdmin();
        AuthUserPrincipal actor = currentUserHelper.requireCurrentUser();
        User existing = userService.getById(maNhanVien);
        if ("ADMIN".equalsIgnoreCase(existing.getMaVaiTro())) {
            throw new AccessDeniedException("Không ai được phép chỉnh sửa tài khoản ADMIN");
        }
        if ("ADMIN".equalsIgnoreCase(payload.getMaVaiTro())) {
            throw new IllegalArgumentException("Không được phép cấp quyền ADMIN cho tài khoản khác");
        }
        String oldRole = existing.getMaVaiTro();
        encodePasswordIfPresent(payload);
        User saved = userService.update(maNhanVien, payload);
        if (saved.getMaVaiTro() != null && !saved.getMaVaiTro().equalsIgnoreCase(oldRole)) {
            thongBaoService.notifyUser(
                    saved.getMaNhanVien(),
                    actor.maNhanVien(),
                    "SYSTEM",
                    "Vai trò tài khoản đã được cập nhật",
                    actor.hoTen() + " đã thay đổi vai trò của bạn sang " + saved.getMaVaiTro() + ".",
                    "/dashboard"
            );
        }
        return LoginResponse.fromUser(saved);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteUser(@PathVariable("id") String maNhanVien) {
        currentUserHelper.requireAdmin();
        User existing = userService.getById(maNhanVien);
        if ("ADMIN".equalsIgnoreCase(existing.getMaVaiTro())) {
            throw new AccessDeniedException("Không được phép xóa tài khoản ADMIN");
        }
        userService.delete(maNhanVien);
    }

    private void encodePasswordIfPresent(User user) {
        String raw = user.getMatKhau();
        if (raw != null && !raw.isBlank()
                && !raw.startsWith("$2a$") && !raw.startsWith("$2b$") && !raw.startsWith("$2y$")) {
            user.setMatKhau(passwordEncoder.encode(raw));
        }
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
