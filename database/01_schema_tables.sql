-- ============================================================================
-- ĐỒ ÁN THỰC HÀNH CSC12003 - HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU
-- HỆ THỐNG QUẢN LÝ BÁN VÉ VÀ DỊCH VỤ RẠP CHIẾU PHIM CINEMAX
-- File 01: Khởi tạo CSDL CineMaxDB & Lược đồ Quan hệ Chuẩn 3NF
--   - Task 06 [T-DB-01] (Hoàng Lê Đăng Khoa - 24120343): CSDL (RCSI OFF) & 7 bảng Hạ tầng - Lịch chiếu
--   - Task 07 [T-DB-02] (Hoàng Lê Đăng Khoa - 24120343): 7 bảng Nhân sự - Khách hàng - Tài khoản - Vận hành
--   - Task 08 [T-DB-03] (Đỗ Bá Danh Lộc - 24122041): 6 bảng Hóa đơn - Vé - Dịch vụ - Combo - Tồn kho
-- ============================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE master;
GO

IF DB_ID(N'CineMaxDB') IS NOT NULL
BEGIN
    ALTER DATABASE CineMaxDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE CineMaxDB;
END
GO

CREATE DATABASE CineMaxDB;
GO

-- Tắt READ_COMMITTED_SNAPSHOT & ALLOW_SNAPSHOT_ISOLATION để SQL Server sử dụng
-- cơ chế Pessimistic Locking (S-Lock, U-Lock, X-Lock, Key-Range Lock) đúng chuẩn lý thuyết
ALTER DATABASE CineMaxDB SET READ_COMMITTED_SNAPSHOT OFF WITH ROLLBACK IMMEDIATE;
ALTER DATABASE CineMaxDB SET ALLOW_SNAPSHOT_ISOLATION OFF;
GO

USE CineMaxDB;
GO

-- 1. CUM_RAP (Cụm rạp CineMax)
CREATE TABLE dbo.CUM_RAP (
    MaCumRap    VARCHAR(10)     NOT NULL,
    TenCumRap   NVARCHAR(100)   NOT NULL,
    DiaChi      NVARCHAR(255)   NOT NULL,
    ThanhPho    NVARCHAR(50)    NOT NULL,
    CONSTRAINT PK_CUM_RAP PRIMARY KEY (MaCumRap)
);
GO

-- 2. PHONG_CHIEU (Phòng chiếu phim)
CREATE TABLE dbo.PHONG_CHIEU (
    MaPhong     VARCHAR(10)     NOT NULL,
    MaCumRap    VARCHAR(10)     NOT NULL,
    TenPhong    NVARCHAR(50)    NOT NULL,
    LoaiPhong   NVARCHAR(20)    NOT NULL,
    TongSoGhe   INT             NOT NULL,
    TrangThai   NVARCHAR(30)    NOT NULL,
    CONSTRAINT PK_PHONG_CHIEU PRIMARY KEY (MaPhong),
    CONSTRAINT FK_PHONG_CUMRAP FOREIGN KEY (MaCumRap) REFERENCES dbo.CUM_RAP(MaCumRap)
);
GO

-- 3. GHE (Ghế vật lý trong phòng chiếu)
CREATE TABLE dbo.GHE (
    MaGhe           VARCHAR(15)     NOT NULL,
    MaPhong         VARCHAR(10)     NOT NULL,
    HangGhe         CHAR(2)         NOT NULL,
    SoThuTu         INT             NOT NULL,
    LoaiGhe         NVARCHAR(20)    NOT NULL,
    TrangThaiGhe    NVARCHAR(30)    NOT NULL,
    CONSTRAINT PK_GHE PRIMARY KEY (MaGhe),
    CONSTRAINT FK_GHE_PHONG FOREIGN KEY (MaPhong) REFERENCES dbo.PHONG_CHIEU(MaPhong)
);
GO

-- 4. PHIM (Danh mục phim điện ảnh)
CREATE TABLE dbo.PHIM (
    MaPhim          VARCHAR(10)     NOT NULL,
    TenPhim         NVARCHAR(200)   NOT NULL,
    TheLoai         NVARCHAR(100)   NOT NULL,
    ThoiLuong       INT             NOT NULL,
    DaoDien         NVARCHAR(100)   NULL,
    NgayKhoiChieu   DATE            NOT NULL,
    GioiHanTuoi     VARCHAR(10)     NOT NULL,
    CONSTRAINT PK_PHIM PRIMARY KEY (MaPhim)
);
GO

-- 5. BANG_GIA_CHUAN (Bảng giá vé quy chuẩn)
CREATE TABLE dbo.BANG_GIA_CHUAN (
    MaGia       VARCHAR(10)     NOT NULL,
    LoaiPhong   NVARCHAR(20)    NOT NULL,
    KhungGio    NVARCHAR(20)    NOT NULL,
    LoaiNgay    NVARCHAR(20)    NOT NULL,
    LoaiGhe     NVARCHAR(20)    NOT NULL,
    GiaVe       DECIMAL(10, 2)  NOT NULL,
    CONSTRAINT PK_BANG_GIA_CHUAN PRIMARY KEY (MaGia)
);
GO

-- 8. KHACH_HANG (Khách hàng và hội viên - đặt trước TAI_KHOAN để thỏa FK)
CREATE TABLE dbo.KHACH_HANG (
    MaKH            VARCHAR(10)     NOT NULL,
    HoTen           NVARCHAR(100)   NOT NULL,
    SoDienThoai     VARCHAR(15)     NOT NULL,
    Email           VARCHAR(100)    NULL,
    LoaiThe         NVARCHAR(30)    NOT NULL,
    DiemTichLuy     INT             NOT NULL CONSTRAINT DF_KH_DIEM DEFAULT (0),
    CONSTRAINT PK_KHACH_HANG PRIMARY KEY (MaKH)
);
GO

-- 9. NHAN_VIEN (Nhân viên hệ thống CineMax - đặt trước TAI_KHOAN để thỏa FK)
CREATE TABLE dbo.NHAN_VIEN (
    MaNV            VARCHAR(10)     NOT NULL,
    MaCumRap        VARCHAR(10)     NOT NULL,
    HoTen           NVARCHAR(100)   NOT NULL,
    NgaySinh        DATE            NOT NULL,
    GioiTinh        NVARCHAR(10)    NOT NULL,
    CCCD            VARCHAR(15)     NOT NULL,
    DiaChi          NVARCHAR(255)   NOT NULL,
    SoDienThoai     VARCHAR(15)     NOT NULL,
    ChucVu          NVARCHAR(30)    NOT NULL,
    LuongCoBan      DECIMAL(12, 2)  NOT NULL,
    CONSTRAINT PK_NHAN_VIEN PRIMARY KEY (MaNV),
    CONSTRAINT FK_NV_CUMRAP FOREIGN KEY (MaCumRap) REFERENCES dbo.CUM_RAP(MaCumRap)
);
GO

-- 10. TAI_KHOAN (Tài khoản đăng nhập & phân quyền - đặt trước CHI_TIET_SUAT_GHE để thỏa FK MaTK_GiuCho)
CREATE TABLE dbo.TAI_KHOAN (
    MaTK            VARCHAR(10)     NOT NULL,
    TenDangNhap     VARCHAR(50)     NOT NULL,
    MatKhau         VARCHAR(255)    NOT NULL,
    VaiTro          NVARCHAR(30)    NOT NULL,
    MaNV            VARCHAR(10)     NULL,
    MaKH            VARCHAR(10)     NULL,
    TrangThai       NVARCHAR(20)    NOT NULL,
    CONSTRAINT PK_TAI_KHOAN PRIMARY KEY (MaTK),
    CONSTRAINT FK_TK_NHANVIEN FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_VIEN(MaNV),
    CONSTRAINT FK_TK_KHACHHANG FOREIGN KEY (MaKH) REFERENCES dbo.KHACH_HANG(MaKH)
);
GO

-- 6. SUAT_CHIEU (Lịch suất chiếu phim)
CREATE TABLE dbo.SUAT_CHIEU (
    MaSuat                  VARCHAR(10)     NOT NULL,
    MaPhim                  VARCHAR(10)     NOT NULL,
    MaPhong                 VARCHAR(10)     NOT NULL,
    NgayChieu               DATE            NOT NULL,
    GioBatDau               TIME(0)         NOT NULL,
    GioKetThuc              TIME(0)         NOT NULL,
    KhungGio                NVARCHAR(20)    NOT NULL,
    LoaiNgay                NVARCHAR(20)    NOT NULL,
    TrangThaiSuatChieu      NVARCHAR(30)    NOT NULL,
    GhiChuSuCo              NVARCHAR(255)   NULL,
    CONSTRAINT PK_SUAT_CHIEU PRIMARY KEY (MaSuat),
    CONSTRAINT FK_SUAT_PHIM FOREIGN KEY (MaPhim) REFERENCES dbo.PHIM(MaPhim),
    CONSTRAINT FK_SUAT_PHONG FOREIGN KEY (MaPhong) REFERENCES dbo.PHONG_CHIEU(MaPhong)
);
GO

-- 7. CHI_TIET_SUAT_GHE (Trạng thái ghế theo suất chiếu Real-time)
CREATE TABLE dbo.CHI_TIET_SUAT_GHE (
    MaSuat          VARCHAR(10)     NOT NULL,
    MaGhe           VARCHAR(15)     NOT NULL,
    TrangThai       NVARCHAR(30)    NOT NULL,
    ThoiDiemGiuCho  DATETIME        NULL,
    HanGiuCho       DATETIME        NULL,
    MaTK_GiuCho     VARCHAR(10)     NULL,
    GiaVe           DECIMAL(10, 2)  NOT NULL,
    CONSTRAINT PK_CHI_TIET_SUAT_GHE PRIMARY KEY (MaSuat, MaGhe),
    CONSTRAINT FK_CTSG_SUAT FOREIGN KEY (MaSuat) REFERENCES dbo.SUAT_CHIEU(MaSuat),
    CONSTRAINT FK_CTSG_GHE FOREIGN KEY (MaGhe) REFERENCES dbo.GHE(MaGhe),
    CONSTRAINT FK_CTSG_TAIKHOAN FOREIGN KEY (MaTK_GiuCho) REFERENCES dbo.TAI_KHOAN(MaTK)
);
GO

-- 11. PHAN_CA (Lịch phân ca làm việc nhân viên)
CREATE TABLE dbo.PHAN_CA (
    MaPhanCa        VARCHAR(12)     NOT NULL,
    MaNV            VARCHAR(10)     NOT NULL,
    MaNV_QuanLy     VARCHAR(10)     NOT NULL,
    NgayLamViec     DATE            NOT NULL,
    CaLamViec       NVARCHAR(30)    NOT NULL,
    TrangThai       NVARCHAR(30)    NOT NULL,
    CONSTRAINT PK_PHAN_CA PRIMARY KEY (MaPhanCa),
    CONSTRAINT FK_PC_NV FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_VIEN(MaNV),
    CONSTRAINT FK_PC_QL FOREIGN KEY (MaNV_QuanLy) REFERENCES dbo.NHAN_VIEN(MaNV)
);
GO

-- 12. DON_NGHI_PHEP (Đơn xin nghỉ phép của nhân viên)
CREATE TABLE dbo.DON_NGHI_PHEP (
    MaDon           VARCHAR(12)     NOT NULL,
    MaNV_XinNghi    VARCHAR(10)     NOT NULL,
    NgayBatDau      DATE            NOT NULL,
    NgayKetThuc     DATE            NOT NULL,
    LyDo            NVARCHAR(255)   NOT NULL,
    TrangThaiDuyet  NVARCHAR(30)    NOT NULL,
    MaNV_Duyet      VARCHAR(10)     NULL,
    NgayDuyet       DATETIME        NULL,
    CONSTRAINT PK_DON_NGHI_PHEP PRIMARY KEY (MaDon),
    CONSTRAINT FK_DNP_NVXIN FOREIGN KEY (MaNV_XinNghi) REFERENCES dbo.NHAN_VIEN(MaNV),
    CONSTRAINT FK_DNP_NVDUYET FOREIGN KEY (MaNV_Duyet) REFERENCES dbo.NHAN_VIEN(MaNV)
);
GO

-- 19. LICH_SU_BAO_TRI_PHONG (Nhật ký kỹ thuật phòng chiếu & ghế)
CREATE TABLE dbo.LICH_SU_BAO_TRI_PHONG (
    MaBaoTri            VARCHAR(12)     NOT NULL,
    MaPhong             VARCHAR(10)     NOT NULL,
    MaGhe               VARCHAR(15)     NULL,
    MaNV_KyThuat        VARCHAR(10)     NOT NULL,
    ThoiDiemKiemTra     DATETIME        NOT NULL CONSTRAINT DF_LSBT_THOIDIEM DEFAULT (GETDATE()),
    LoaiHangMuc         NVARCHAR(50)    NOT NULL,
    TinhTrang           NVARCHAR(100)   NOT NULL,
    BienPhapXuLy        NVARCHAR(255)   NULL,
    CONSTRAINT PK_LICH_SU_BAO_TRI_PHONG PRIMARY KEY (MaBaoTri),
    CONSTRAINT FK_LSBT_PHONG FOREIGN KEY (MaPhong) REFERENCES dbo.PHONG_CHIEU(MaPhong),
    CONSTRAINT FK_LSBT_GHE FOREIGN KEY (MaGhe) REFERENCES dbo.GHE(MaGhe),
    CONSTRAINT FK_LSBT_NVKT FOREIGN KEY (MaNV_KyThuat) REFERENCES dbo.NHAN_VIEN(MaNV)
);
GO

-- 20. THAM_SO_HE_THONG (Cấu hình tham số vận hành)
CREATE TABLE dbo.THAM_SO_HE_THONG (
    TenThamSo   VARCHAR(50)     NOT NULL,
    GiaTri      NVARCHAR(100)   NOT NULL,
    DonVi       NVARCHAR(30)    NOT NULL,
    MoTa        NVARCHAR(255)   NOT NULL,
    CONSTRAINT PK_THAM_SO_HE_THONG PRIMARY KEY (TenThamSo)
);
GO

-- 13. HOA_DON (Hóa đơn giao dịch tổng)
CREATE TABLE dbo.HOA_DON (
    MaHD                VARCHAR(12)     NOT NULL,
    MaKH                VARCHAR(10)     NULL,
    MaNV_Lap            VARCHAR(10)     NULL,
    MaNV_ThuNgan        VARCHAR(10)     NULL,
    NgayGioLap          DATETIME        NOT NULL,
    KenhBan             NVARCHAR(20)    NOT NULL,
    HinhThucThanhToan   NVARCHAR(30)    NOT NULL,
    TongTienVe          DECIMAL(12, 2)  NOT NULL CONSTRAINT DF_HD_TIENVE DEFAULT (0),
    TongTienDichVu      DECIMAL(12, 2)  NOT NULL CONSTRAINT DF_HD_TIENDV DEFAULT (0),
    PhanTramGiamGia     DECIMAL(5, 2)   NOT NULL CONSTRAINT DF_HD_GIAM DEFAULT (0),
    TongThanhToan       DECIMAL(12, 2)  NOT NULL CONSTRAINT DF_HD_TONG DEFAULT (0),
    TrangThai           NVARCHAR(30)    NOT NULL,
    CONSTRAINT PK_HOA_DON PRIMARY KEY (MaHD),
    CONSTRAINT FK_HD_KH FOREIGN KEY (MaKH) REFERENCES dbo.KHACH_HANG(MaKH),
    CONSTRAINT FK_HD_NVLAP FOREIGN KEY (MaNV_Lap) REFERENCES dbo.NHAN_VIEN(MaNV),
    CONSTRAINT FK_HD_NVTHUNGAN FOREIGN KEY (MaNV_ThuNgan) REFERENCES dbo.NHAN_VIEN(MaNV)
);
GO

-- 14. VE_XEM_PHIM (Vé xem phim điện tử / vé in)
CREATE TABLE dbo.VE_XEM_PHIM (
    MaVe            VARCHAR(12)     NOT NULL,
    MaHD            VARCHAR(12)     NOT NULL,
    MaSuat          VARCHAR(10)     NOT NULL,
    MaGhe           VARCHAR(15)     NOT NULL,
    GiaVeGoc        DECIMAL(10, 2)  NOT NULL,
    TrangThaiVe     NVARCHAR(30)    NOT NULL,
    TienHoanTra     DECIMAL(10, 2)  NOT NULL CONSTRAINT DF_VE_HOAN DEFAULT (0),
    NgayGioInVe     DATETIME        NULL,
    CONSTRAINT PK_VE_XEM_PHIM PRIMARY KEY (MaVe),
    CONSTRAINT FK_VE_HOADON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON(MaHD),
    CONSTRAINT FK_VE_SUATGHE FOREIGN KEY (MaSuat, MaGhe) REFERENCES dbo.CHI_TIET_SUAT_GHE(MaSuat, MaGhe)
);
GO

-- 15. DICH_VU (Danh mục bắp nước, Combo & Souvenir)
CREATE TABLE dbo.DICH_VU (
    MaDV        VARCHAR(10)     NOT NULL,
    TenDV       NVARCHAR(100)   NOT NULL,
    LoaiDV      NVARCHAR(30)    NOT NULL,
    DonViTinh   NVARCHAR(20)    NOT NULL,
    DonGia      DECIMAL(10, 2)  NOT NULL,
    MoTa        NVARCHAR(255)   NULL,
    TrangThai   NVARCHAR(20)    NOT NULL,
    CONSTRAINT PK_DICH_VU PRIMARY KEY (MaDV)
);
GO

-- 16. CHI_TIET_COMBO (Định lượng thành phần Combo)
CREATE TABLE dbo.CHI_TIET_COMBO (
    MaCombo             VARCHAR(10)     NOT NULL,
    MaDV_ThanhPhan      VARCHAR(10)     NOT NULL,
    SoLuong             INT             NOT NULL,
    CONSTRAINT PK_CHI_TIET_COMBO PRIMARY KEY (MaCombo, MaDV_ThanhPhan),
    CONSTRAINT FK_CTC_COMBO FOREIGN KEY (MaCombo) REFERENCES dbo.DICH_VU(MaDV),
    CONSTRAINT FK_CTC_THANHPHAN FOREIGN KEY (MaDV_ThanhPhan) REFERENCES dbo.DICH_VU(MaDV)
);
GO

-- 17. TON_KHO_CUM_RAP (Tồn kho sản phẩm theo cụm rạp)
CREATE TABLE dbo.TON_KHO_CUM_RAP (
    MaCumRap        VARCHAR(10)     NOT NULL,
    MaDV            VARCHAR(10)     NOT NULL,
    TonKhoDauKy     INT             NOT NULL,
    SoLuongTon      INT             NOT NULL,
    NguongToiThieu  INT             NOT NULL,
    NgayCapNhat     DATETIME        NOT NULL CONSTRAINT DF_TKCR_NGAY DEFAULT (GETDATE()),
    CONSTRAINT PK_TON_KHO_CUM_RAP PRIMARY KEY (MaCumRap, MaDV),
    CONSTRAINT FK_TKCR_CUMRAP FOREIGN KEY (MaCumRap) REFERENCES dbo.CUM_RAP(MaCumRap),
    CONSTRAINT FK_TKCR_DICHVU FOREIGN KEY (MaDV) REFERENCES dbo.DICH_VU(MaDV)
);
GO

-- 18. CHI_TIET_HOA_DON_DV (Chi tiết dịch vụ bán kèm)
CREATE TABLE dbo.CHI_TIET_HOA_DON_DV (
    MaHD            VARCHAR(12)     NOT NULL,
    MaDV            VARCHAR(10)     NOT NULL,
    MaNV_PhucVu     VARCHAR(10)     NULL,
    SoLuong         INT             NOT NULL,
    DonGia          DECIMAL(10, 2)  NOT NULL,
    ThanhTien       DECIMAL(12, 2)  NOT NULL,
    CONSTRAINT PK_CHI_TIET_HOA_DON_DV PRIMARY KEY (MaHD, MaDV),
    CONSTRAINT FK_CTHDDV_HD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON(MaHD),
    CONSTRAINT FK_CTHDDV_DV FOREIGN KEY (MaDV) REFERENCES dbo.DICH_VU(MaDV),
    CONSTRAINT FK_CTHDDV_NV FOREIGN KEY (MaNV_PhucVu) REFERENCES dbo.NHAN_VIEN(MaNV)
);
GO
