package com.greentech.backend.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "thong_bao")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ThongBao {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "nguoi_nhan", nullable = false, length = 20)
    private String nguoiNhan;

    @Column(name = "loai", nullable = false, length = 30)
    private String loai;

    @Column(name = "tieu_de", nullable = false, length = 200)
    private String tieuDe;

    @Column(name = "noi_dung", nullable = false, length = 500)
    private String noiDung;

    @Column(name = "duong_dan", length = 200)
    private String duongDan;

    @Column(name = "da_doc", nullable = false)
    private Boolean daDoc;

    @Column(name = "ngay_tao", nullable = false, updatable = false)
    private LocalDateTime ngayTao;

    @PrePersist
    protected void onCreate() {
        if (this.loai == null || this.loai.isBlank()) {
            this.loai = "SYSTEM";
        }
        if (this.daDoc == null) {
            this.daDoc = false;
        }
        if (this.ngayTao == null) {
            this.ngayTao = LocalDateTime.now();
        }
    }
}
