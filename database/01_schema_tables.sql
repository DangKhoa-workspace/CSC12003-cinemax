-- ============================================================================
-- ĐỒ ÁN THỰC HÀNH CSC12003 - HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU
-- HỆ THỐNG QUẢN LÝ BÁN VÉ VÀ DỊCH VỤ RẠP CHIẾU PHIM CINEMAX
-- File 01: Khởi tạo CSDL CineMaxDB & Lược đồ Quan hệ Chuẩn 3NF
-- Task 06 [T-DB-01]: Khởi tạo CSDL (tắt RCSI) & 7 bảng Hạ tầng Rạp - Lịch chiếu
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
    CONSTRAINT FK_CTSG_GHE FOREIGN KEY (MaGhe) REFERENCES dbo.GHE(MaGhe)
);
GO
