package com.greentech.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Index;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(
    name = "lich_su_chinh_sua",
    indexes = {
        @Index(name = "IX_lich_su_chinh_sua_ban_ghi", columnList = "ten_bang, ma_ban_ghi, thoi_gian_sua DESC")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LichSuChinhSua {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_log")
    private Long idLog;

    @Column(name = "ten_bang", nullable = false, length = 100)
    private String tenBang;

    @Column(name = "ma_ban_ghi", nullable = false, length = 50)
    private String maBanGhi;

    @Column(name = "hanh_dong", nullable = false, length = 20)
    private String hanhDong;

    @Column(name = "du_lieu_cu", columnDefinition = "NVARCHAR(MAX)")
    private String duLieuCu;

    @Column(name = "du_lieu_moi", columnDefinition = "NVARCHAR(MAX)")
    private String duLieuMoi;

    @Column(name = "ghi_chu", length = 500, columnDefinition = "NVARCHAR(500)")
    private String ghiChu;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "nguoi_thuc_hien")
    private User nguoiThucHien;

    @Column(name = "thoi_gian_sua", nullable = false)
    private LocalDateTime thoiGianSua;

    @PrePersist
    protected void onCreate() {
        if (this.thoiGianSua == null) {
            this.thoiGianSua = LocalDateTime.now();
        }
    }
}
