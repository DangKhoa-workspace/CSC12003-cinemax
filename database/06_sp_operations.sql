-- ============================================================================
-- ĐỒ ÁN THỰC HÀNH CSC12003 - HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU
-- File 06: Bộ Stored Procedures Nghiệp vụ Chuẩn cho Toàn bộ 25 Chức năng
-- Phân vùng phụ trách:
--   - Hoàng Lê Đăng Khoa (24120343): ALL01-03 (T-SP-01), AD01-03 (T-SP-02), KT01-02 (T-SP-06), KH01-04 (T-SP-07)
--   - Đỗ Bá Danh Lộc (24122041): QL01-04 (T-SP-03), QL05-06 (T-SP-04), QL07-09 (T-SP-05), BV01/TN01/DV01-02/SYS01-02 (T-SP-08)
-- ============================================================================

USE CineMaxDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- 1. PHÂN HỆ DÙNG CHUNG (ALL01, ALL02, ALL03)
-- ============================================================================

-- ALL01: Đăng nhập hệ thống & trả về thông tin phân hệ
CREATE OR ALTER PROCEDURE dbo.sp_ALL01_DangNhap
    @TenDangNhap VARCHAR(50),
    @MatKhau     VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE TenDangNhap = @TenDangNhap AND MatKhau = @MatKhau)
    BEGIN
        RAISERROR(N'Tên đăng nhập hoặc mật khẩu không chính xác.', 16, 1);
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE TenDangNhap = @TenDangNhap AND TrangThai = N'Khóa')
    BEGIN
        RAISERROR(N'Tài khoản này đang bị khóa bởi Quản trị hệ thống.', 16, 1);
        RETURN;
    END

    SELECT
        tk.MaTK,
        tk.TenDangNhap,
        tk.VaiTro,
        tk.MaNV,
        tk.MaKH,
        tk.TrangThai,
        COALESCE(nv.HoTen, kh.HoTen) AS HoTen,
        COALESCE(nv.SoDienThoai, kh.SoDienThoai) AS SoDienThoai,
        nv.MaCumRap,
        cr.TenCumRap,
        cr.ThanhPho,
        nv.ChucVu,
        kh.Email,
        kh.LoaiThe,
        ISNULL(kh.DiemTichLuy, 0) AS DiemTichLuy
    FROM dbo.TAI_KHOAN tk
    LEFT JOIN dbo.NHAN_VIEN nv ON tk.MaNV = nv.MaNV
    LEFT JOIN dbo.CUM_RAP cr ON nv.MaCumRap = cr.MaCumRap
    LEFT JOIN dbo.KHACH_HANG kh ON tk.MaKH = kh.MaKH
    WHERE tk.TenDangNhap = @TenDangNhap;
END;
GO

-- ALL02: Xem hồ sơ cá nhân, cập nhật thông tin liên hệ & đổi mật khẩu
CREATE OR ALTER PROCEDURE dbo.sp_ALL02_QuanLyHoSoCaNhan
    @MaTK           VARCHAR(10),
    @HanhDong       VARCHAR(20) = 'GET', -- GET | UPDATE_INFO | CHANGE_PASS
    @HoTen          NVARCHAR(100) = NULL,
    @SoDienThoai    VARCHAR(15) = NULL,
    @EmailHoacDiaChi NVARCHAR(255) = NULL,
    @MatKhauCu      VARCHAR(255) = NULL,
    @MatKhauMoi     VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MaNV VARCHAR(10), @MaKH VARCHAR(10);
    SELECT @MaNV = MaNV, @MaKH = MaKH FROM dbo.TAI_KHOAN WHERE MaTK = @MaTK;

    IF @MaNV IS NULL AND @MaKH IS NULL
    BEGIN
        RAISERROR(N'Không tìm thấy tài khoản.', 16, 1);
        RETURN;
    END

    IF @HanhDong = 'UPDATE_INFO'
    BEGIN
        BEGIN TRAN;
        IF @MaNV IS NOT NULL
        BEGIN
            UPDATE dbo.NHAN_VIEN
            SET HoTen = ISNULL(@HoTen, HoTen),
                SoDienThoai = ISNULL(@SoDienThoai, SoDienThoai),
                DiaChi = ISNULL(@EmailHoacDiaChi, DiaChi)
            WHERE MaNV = @MaNV;
        END
        ELSE
        BEGIN
            UPDATE dbo.KHACH_HANG
            SET HoTen = ISNULL(@HoTen, HoTen),
                SoDienThoai = ISNULL(@SoDienThoai, SoDienThoai),
                Email = ISNULL(CAST(@EmailHoacDiaChi AS VARCHAR(100)), Email)
            WHERE MaKH = @MaKH;
        END
        COMMIT TRAN;
    END
    ELSE IF @HanhDong = 'CHANGE_PASS'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE MaTK = @MaTK AND MatKhau = @MatKhauCu)
        BEGIN
            RAISERROR(N'Mật khẩu hiện tại không đúng.', 16, 1);
            RETURN;
        END
        IF LEN(ISNULL(@MatKhauMoi, '')) < 4
        BEGIN
            RAISERROR(N'Mật khẩu mới phải có ít nhất 4 ký tự.', 16, 1);
            RETURN;
        END
        UPDATE dbo.TAI_KHOAN SET MatKhau = @MatKhauMoi WHERE MaTK = @MaTK;
    END

    SELECT
        tk.MaTK, tk.TenDangNhap, tk.VaiTro, tk.TrangThai,
        tk.MaNV, tk.MaKH,
        COALESCE(nv.HoTen, kh.HoTen) AS HoTen,
        COALESCE(nv.SoDienThoai, kh.SoDienThoai) AS SoDienThoai,
        nv.NgaySinh, nv.GioiTinh, nv.CCCD, nv.DiaChi, nv.ChucVu, nv.LuongCoBan,
        nv.MaCumRap, cr.TenCumRap,
        kh.Email, kh.LoaiThe, kh.DiemTichLuy
    FROM dbo.TAI_KHOAN tk
    LEFT JOIN dbo.NHAN_VIEN nv ON tk.MaNV = nv.MaNV
    LEFT JOIN dbo.CUM_RAP cr ON nv.MaCumRap = cr.MaCumRap
    LEFT JOIN dbo.KHACH_HANG kh ON tk.MaKH = kh.MaKH
    WHERE tk.MaTK = @MaTK;
END;
GO

-- ALL03a: Tra cứu phim, cụm rạp & lịch suất chiếu kèm số ghế trống Real-time
CREATE OR ALTER PROCEDURE dbo.sp_ALL03_TraCuuLichChieu
    @MaCumRap   VARCHAR(10) = NULL,
    @MaPhim     VARCHAR(10) = NULL,
    @NgayChieu  DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        sc.MaSuat,
        sc.MaPhim,
        p.TenPhim,
        p.TheLoai,
        p.ThoiLuong,
        p.GioiHanTuoi,
        p.DaoDien,
        sc.MaPhong,
        pc.TenPhong,
        pc.LoaiPhong,
        pc.TrangThai AS TrangThaiPhong,
        pc.MaCumRap,
        cr.TenCumRap,
        cr.ThanhPho,
        sc.NgayChieu,
        CONVERT(VARCHAR(5), sc.GioBatDau, 108) AS GioBatDau,
        CONVERT(VARCHAR(5), sc.GioKetThuc, 108) AS GioKetThuc,
        sc.KhungGio,
        sc.LoaiNgay,
        sc.TrangThaiSuatChieu,
        sc.GhiChuSuCo,
        pc.TongSoGhe,
        SUM(CASE WHEN ctsg.TrangThai = N'Trống' THEN 1 ELSE 0 END) AS SoGheTrong,
        SUM(CASE WHEN ctsg.TrangThai = N'Đang giữ chỗ' THEN 1 ELSE 0 END) AS SoGheGiuCho,
        SUM(CASE WHEN ctsg.TrangThai = N'Đã bán' THEN 1 ELSE 0 END) AS SoGheDaBan,
        SUM(CASE WHEN ctsg.TrangThai = N'Bảo trì' THEN 1 ELSE 0 END) AS SoGheBaoTri,
        MIN(ctsg.GiaVe) AS GiaVeThapNhat,
        MAX(ctsg.GiaVe) AS GiaVeCaoNhat
    FROM dbo.SUAT_CHIEU sc
    INNER JOIN dbo.PHIM p ON sc.MaPhim = p.MaPhim
    INNER JOIN dbo.PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
    INNER JOIN dbo.CUM_RAP cr ON pc.MaCumRap = cr.MaCumRap
    LEFT JOIN dbo.CHI_TIET_SUAT_GHE ctsg ON sc.MaSuat = ctsg.MaSuat
    WHERE (@MaCumRap IS NULL OR pc.MaCumRap = @MaCumRap)
      AND (@MaPhim IS NULL OR sc.MaPhim = @MaPhim)
      AND (@NgayChieu IS NULL OR sc.NgayChieu = @NgayChieu)
    GROUP BY
        sc.MaSuat, sc.MaPhim, p.TenPhim, p.TheLoai, p.ThoiLuong, p.GioiHanTuoi, p.DaoDien,
        sc.MaPhong, pc.TenPhong, pc.LoaiPhong, pc.TrangThai, pc.MaCumRap, cr.TenCumRap, cr.ThanhPho,
        sc.NgayChieu, sc.GioBatDau, sc.GioKetThuc, sc.KhungGio, sc.LoaiNgay,
        sc.TrangThaiSuatChieu, sc.GhiChuSuCo, pc.TongSoGhe
    ORDER BY sc.NgayChieu ASC, sc.GioBatDau ASC;
END;
GO

-- ALL03b: Xem chi tiết sơ đồ ghế Real-time của một suất chiếu
CREATE OR ALTER PROCEDURE dbo.sp_ALL03_XemSoDoGheRealTime
    @MaSuat VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ctsg.MaSuat,
        ctsg.MaGhe,
        RTRIM(g.HangGhe) AS HangGhe,
        g.SoThuTu,
        g.LoaiGhe,
        g.TrangThaiGhe AS TrangThaiGheVatLy,
        ctsg.TrangThai,
        ctsg.GiaVe,
        ctsg.ThoiDiemGiuCho,
        ctsg.HanGiuCho,
        ctsg.MaTK_GiuCho,
        CASE
            WHEN ctsg.TrangThai = N'Đang giữ chỗ' AND ctsg.HanGiuCho > GETDATE()
            THEN DATEDIFF(SECOND, GETDATE(), ctsg.HanGiuCho)
            ELSE 0
        END AS SoGiayConLai
    FROM dbo.CHI_TIET_SUAT_GHE ctsg
    INNER JOIN dbo.GHE g ON ctsg.MaGhe = g.MaGhe
    WHERE ctsg.MaSuat = @MaSuat
    ORDER BY RTRIM(g.HangGhe) ASC, g.SoThuTu ASC;
END;
GO

-- ============================================================================
-- 2. PHÂN HỆ QUẢN TRỊ HỆ THỐNG - ADMIN (AD01, AD02, AD03)
-- [PENDING - Task 14 / T-SP-02 - Hoàng Lê Đăng Khoa]
-- ============================================================================

-- ============================================================================
-- 3. PHÂN HỆ NHÂN VIÊN QUẢN LÝ (QL01 - QL09)
-- [VÙNG PHỤ TRÁCH CỦA ĐỖ BÁ DANH LỘC (24122041): Tasks 15, 16, 17 / T-SP-03..05]
-- (sp_QL01_QuanLyNhanVien .. sp_QL09_ThongKeDoanhThuHoaHong)
-- ============================================================================

-- ============================================================================
-- 4. PHÂN HỆ NHÂN VIÊN KỸ THUẬT (KT01, KT02)
-- [PENDING - Task 18 / T-SP-06 - Hoàng Lê Đăng Khoa]
-- ============================================================================

-- ============================================================================
-- 5. PHÂN HỆ KHÁCH HÀNG ONLINE (KH01, KH02, KH03, KH04)
-- [PENDING - Task 19 / T-SP-07 - Hoàng Lê Đăng Khoa]
-- ============================================================================

-- ============================================================================
-- 6. PHÂN HỆ BÁN VÉ, THU NGÂN TẠI QUẦY, DỊCH VỤ & SCHEDULER (BV01, TN01, DV01-02, SYS01-02)
-- [VÙNG PHỤ TRÁCH CỦA ĐỖ BÁ DANH LỘC (24122041): Task 20 / T-SP-08]
-- (sp_BV01_LapPhieuBanVeTaiQuay, sp_TN01_ThuNganXacNhanThanhToan, sp_DV01_DV02_BanDichVuTaiQuay, sp_SYS01_SYS02_ThuHoiGheQuaHan)
-- ============================================================================
