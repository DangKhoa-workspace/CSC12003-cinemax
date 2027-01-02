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
-- ============================================================================

-- AD01: Quản lý tài khoản đăng nhập & Phân quyền RBAC
CREATE OR ALTER PROCEDURE dbo.sp_AD01_QuanLyTaiKhoan
    @HanhDong       VARCHAR(20) = 'LIST', -- LIST | CREATE | UPDATE_ROLE | TOGGLE_STATUS
    @MaTK           VARCHAR(10) = NULL,
    @TenDangNhap    VARCHAR(50) = NULL,
    @MatKhau        VARCHAR(255) = NULL,
    @VaiTro         NVARCHAR(30) = NULL,
    @MaNV           VARCHAR(10) = NULL,
    @TrangThai      NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'CREATE'
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE TenDangNhap = @TenDangNhap)
        BEGIN
            RAISERROR(N'Tên đăng nhập đã tồn tại.', 16, 1);
            RETURN;
        END
        IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE MaNV = @MaNV AND @MaNV IS NOT NULL)
        BEGIN
            RAISERROR(N'Nhân viên này đã được cấp tài khoản đăng nhập.', 16, 1);
            RETURN;
        END

        DECLARE @NextNum INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaTK, 3, 8) AS INT)) FROM dbo.TAI_KHOAN WHERE MaTK LIKE 'TK%'), 0) + 1;
        DECLARE @NewMaTK VARCHAR(10) = 'TK' + RIGHT('00' + CAST(@NextNum AS VARCHAR(5)), CASE WHEN @NextNum >= 100 THEN 3 ELSE 2 END);

        INSERT INTO dbo.TAI_KHOAN (MaTK, TenDangNhap, MatKhau, VaiTro, MaNV, MaKH, TrangThai)
        VALUES (@NewMaTK, @TenDangNhap, ISNULL(@MatKhau, '123456'), @VaiTro, @MaNV, NULL, N'Hoạt động');
    END
    ELSE IF @HanhDong = 'UPDATE_ROLE'
    BEGIN
        UPDATE dbo.TAI_KHOAN
        SET VaiTro = ISNULL(@VaiTro, VaiTro),
            MatKhau = CASE WHEN ISNULL(@MatKhau, '') <> '' THEN @MatKhau ELSE MatKhau END
        WHERE MaTK = @MaTK;
    END
    ELSE IF @HanhDong = 'TOGGLE_STATUS'
    BEGIN
        UPDATE dbo.TAI_KHOAN
        SET TrangThai = ISNULL(@TrangThai, CASE WHEN TrangThai = N'Hoạt động' THEN N'Khóa' ELSE N'Hoạt động' END)
        WHERE MaTK = @MaTK;
    END

    SELECT
        tk.MaTK, tk.TenDangNhap, tk.VaiTro, tk.TrangThai,
        tk.MaNV, tk.MaKH,
        COALESCE(nv.HoTen, kh.HoTen) AS HoTenChuSoHuu,
        nv.ChucVu, nv.MaCumRap, cr.TenCumRap,
        kh.LoaiThe
    FROM dbo.TAI_KHOAN tk
    LEFT JOIN dbo.NHAN_VIEN nv ON tk.MaNV = nv.MaNV
    LEFT JOIN dbo.CUM_RAP cr ON nv.MaCumRap = cr.MaCumRap
    LEFT JOIN dbo.KHACH_HANG kh ON tk.MaKH = kh.MaKH
    ORDER BY tk.MaTK ASC;
END;
GO

-- AD02: Thiết lập tham số vận hành chung
CREATE OR ALTER PROCEDURE dbo.sp_AD02_QuanLyThamSoHeThong
    @HanhDong   VARCHAR(20) = 'LIST', -- LIST | UPDATE
    @TenThamSo  VARCHAR(50) = NULL,
    @GiaTri     NVARCHAR(100) = NULL,
    @MoTa       NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @HanhDong = 'UPDATE'
    BEGIN
        IF TRY_CAST(@GiaTri AS DECIMAL(12,2)) IS NULL OR TRY_CAST(@GiaTri AS DECIMAL(12,2)) < 0
        BEGIN
            RAISERROR(N'Giá trị tham số vận hành phải là số không âm hợp lệ.', 16, 1);
            RETURN;
        END
        UPDATE dbo.THAM_SO_HE_THONG
        SET GiaTri = @GiaTri,
            MoTa = ISNULL(@MoTa, MoTa)
        WHERE TenThamSo = @TenThamSo;
    END

    SELECT TenThamSo, GiaTri, DonVi, MoTa
    FROM dbo.THAM_SO_HE_THONG
    ORDER BY TenThamSo;
END;
GO

-- AD03: Thiết lập bảng giá vé quy chuẩn
CREATE OR ALTER PROCEDURE dbo.sp_AD03_QuanLyBangGiaChuan
    @HanhDong   VARCHAR(20) = 'LIST', -- LIST | UPSERT
    @MaGia      VARCHAR(10) = NULL,
    @LoaiPhong  NVARCHAR(20) = NULL,
    @KhungGio   NVARCHAR(20) = NULL,
    @LoaiNgay   NVARCHAR(20) = NULL,
    @LoaiGhe    NVARCHAR(20) = NULL,
    @GiaVe      DECIMAL(10, 2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'UPSERT'
    BEGIN
        IF @GiaVe IS NULL OR @GiaVe <= 0
        BEGIN
            RAISERROR(N'Đơn giá vé chuẩn phải lớn hơn 0.', 16, 1);
            RETURN;
        END

        IF @MaGia IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.BANG_GIA_CHUAN WHERE MaGia = @MaGia)
        BEGIN
            UPDATE dbo.BANG_GIA_CHUAN SET GiaVe = @GiaVe WHERE MaGia = @MaGia;
        END
        ELSE IF EXISTS (
            SELECT 1 FROM dbo.BANG_GIA_CHUAN
            WHERE LoaiPhong = @LoaiPhong AND KhungGio = @KhungGio AND LoaiNgay = @LoaiNgay AND LoaiGhe = @LoaiGhe
        )
        BEGIN
            UPDATE dbo.BANG_GIA_CHUAN
            SET GiaVe = @GiaVe
            WHERE LoaiPhong = @LoaiPhong AND KhungGio = @KhungGio AND LoaiNgay = @LoaiNgay AND LoaiGhe = @LoaiGhe;
        END
        ELSE
        BEGIN
            DECLARE @NextBG INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaGia, 3, 8) AS INT)) FROM dbo.BANG_GIA_CHUAN WHERE MaGia LIKE 'BG%'), 0) + 1;
            DECLARE @NewMaGia VARCHAR(10) = 'BG' + RIGHT('00' + CAST(@NextBG AS VARCHAR(5)), CASE WHEN @NextBG >= 100 THEN 3 ELSE 2 END);
            INSERT INTO dbo.BANG_GIA_CHUAN (MaGia, LoaiPhong, KhungGio, LoaiNgay, LoaiGhe, GiaVe)
            VALUES (@NewMaGia, @LoaiPhong, @KhungGio, @LoaiNgay, @LoaiGhe, @GiaVe);
        END
    END

    SELECT MaGia, LoaiPhong, KhungGio, LoaiNgay, LoaiGhe, GiaVe
    FROM dbo.BANG_GIA_CHUAN
    ORDER BY LoaiPhong, KhungGio, LoaiNgay, LoaiGhe;
END;
GO

-- ============================================================================
-- 3. PHÂN HỆ NHÂN VIÊN QUẢN LÝ (QL01 - QL09)
-- [VÙNG PHỤ TRÁCH CỦA ĐỖ BÁ DANH LỘC (24122041): Tasks 15, 16, 17 / T-SP-03..05]
-- (sp_QL01_QuanLyNhanVien .. sp_QL09_ThongKeDoanhThuHoaHong)
-- ============================================================================

-- QL01: Quản lý hồ sơ nhân viên (tài khoản đăng nhập được quản lý riêng ở AD01)
CREATE OR ALTER PROCEDURE dbo.sp_QL01_QuanLyNhanVien
    @HanhDong       VARCHAR(20) = 'LIST', -- LIST | CREATE | UPDATE | DELETE
    @MaNV           VARCHAR(10) = NULL,
    @MaCumRap       VARCHAR(10) = NULL,
    @HoTen          NVARCHAR(100) = NULL,
    @NgaySinh       DATE = NULL,
    @GioiTinh       NVARCHAR(10) = NULL,
    @CCCD           VARCHAR(15) = NULL,
    @DiaChi         NVARCHAR(255) = NULL,
    @SoDienThoai    VARCHAR(15) = NULL,
    @ChucVu         NVARCHAR(30) = NULL,
    @LuongCoBan     DECIMAL(12,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST'
    BEGIN
        SELECT nv.MaNV, nv.MaCumRap, cr.TenCumRap, nv.HoTen, nv.NgaySinh, nv.GioiTinh,
               nv.CCCD, nv.DiaChi, nv.SoDienThoai, nv.ChucVu, nv.LuongCoBan
        FROM dbo.NHAN_VIEN nv
        INNER JOIN dbo.CUM_RAP cr ON cr.MaCumRap = nv.MaCumRap
        WHERE @MaNV IS NULL OR nv.MaNV = @MaNV
        ORDER BY nv.MaNV;
        RETURN;
    END

    IF @HanhDong IS NULL OR @HanhDong NOT IN ('CREATE', 'UPDATE', 'DELETE')
    BEGIN
        THROW 51001, 'HanhDong must be LIST, CREATE, UPDATE, or DELETE.', 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'CREATE'
        BEGIN
            IF @MaCumRap IS NULL OR @HoTen IS NULL OR @NgaySinh IS NULL OR @GioiTinh IS NULL
               OR @CCCD IS NULL OR @DiaChi IS NULL OR @SoDienThoai IS NULL OR @ChucVu IS NULL
               OR @LuongCoBan IS NULL OR @LuongCoBan <= 0
                THROW 51002, 'Employee fields are required and salary must be positive.', 1;

            IF @MaNV IS NULL
            BEGIN
                DECLARE @NextNV INT;
                SELECT @NextNV = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaNV, 3, 8))), 0) + 1
                FROM dbo.NHAN_VIEN WITH (UPDLOCK, HOLDLOCK)
                WHERE MaNV LIKE 'NV%';
                SET @MaNV = 'NV' + RIGHT('00' + CONVERT(VARCHAR(8), @NextNV), CASE WHEN @NextNV >= 100 THEN 3 ELSE 2 END);
            END

            INSERT INTO dbo.NHAN_VIEN (MaNV, MaCumRap, HoTen, NgaySinh, GioiTinh, CCCD, DiaChi, SoDienThoai, ChucVu, LuongCoBan)
            VALUES (@MaNV, @MaCumRap, @HoTen, @NgaySinh, @GioiTinh, @CCCD, @DiaChi, @SoDienThoai, @ChucVu, @LuongCoBan);
        END
        ELSE IF @HanhDong = 'UPDATE'
        BEGIN
            IF @MaNV IS NULL
                THROW 51003, 'MaNV is required to update an employee.', 1;

            UPDATE dbo.NHAN_VIEN
            SET MaCumRap = ISNULL(@MaCumRap, MaCumRap),
                HoTen = ISNULL(@HoTen, HoTen),
                NgaySinh = ISNULL(@NgaySinh, NgaySinh),
                GioiTinh = ISNULL(@GioiTinh, GioiTinh),
                CCCD = ISNULL(@CCCD, CCCD),
                DiaChi = ISNULL(@DiaChi, DiaChi),
                SoDienThoai = ISNULL(@SoDienThoai, SoDienThoai),
                ChucVu = ISNULL(@ChucVu, ChucVu),
                LuongCoBan = ISNULL(@LuongCoBan, LuongCoBan)
            WHERE MaNV = @MaNV;

            IF @@ROWCOUNT = 0
                THROW 51004, 'Employee was not found.', 1;
        END
        ELSE
        BEGIN
            IF @MaNV IS NULL
                THROW 51005, 'MaNV is required to delete an employee.', 1;

            DELETE FROM dbo.NHAN_VIEN WHERE MaNV = @MaNV;
            IF @@ROWCOUNT = 0
                THROW 51006, 'Employee was not found.', 1;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT nv.MaNV, nv.MaCumRap, cr.TenCumRap, nv.HoTen, nv.NgaySinh, nv.GioiTinh,
           nv.CCCD, nv.DiaChi, nv.SoDienThoai, nv.ChucVu, nv.LuongCoBan
    FROM dbo.NHAN_VIEN nv
    INNER JOIN dbo.CUM_RAP cr ON cr.MaCumRap = nv.MaCumRap
    WHERE @MaNV IS NULL OR nv.MaNV = @MaNV
    ORDER BY nv.MaNV;
END;
GO

-- QL02: Phân ca; trigger RB_12 từ chối ca trùng ngày nghỉ đã duyệt
CREATE OR ALTER PROCEDURE dbo.sp_QL02_QuanLyPhanCa
    @HanhDong       VARCHAR(20) = 'LIST', -- LIST | UPSERT | DELETE
    @MaPhanCa       VARCHAR(12) = NULL,
    @MaNV           VARCHAR(10) = NULL,
    @MaNV_QuanLy    VARCHAR(10) = NULL,
    @NgayLamViec    DATE = NULL,
    @CaLamViec      NVARCHAR(30) = NULL,
    @TrangThai      NVARCHAR(30) = N'Đã phân công',
    @NgayTu         DATE = NULL,
    @NgayDen        DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST'
    BEGIN
        SELECT pc.MaPhanCa, pc.MaNV, nv.HoTen, pc.MaNV_QuanLy, ql.HoTen AS TenQuanLy,
               pc.NgayLamViec, pc.CaLamViec, pc.TrangThai
        FROM dbo.PHAN_CA pc
        INNER JOIN dbo.NHAN_VIEN nv ON nv.MaNV = pc.MaNV
        INNER JOIN dbo.NHAN_VIEN ql ON ql.MaNV = pc.MaNV_QuanLy
        WHERE (@MaNV IS NULL OR pc.MaNV = @MaNV)
          AND (@NgayTu IS NULL OR pc.NgayLamViec >= @NgayTu)
          AND (@NgayDen IS NULL OR pc.NgayLamViec <= @NgayDen)
        ORDER BY pc.NgayLamViec, pc.CaLamViec, pc.MaNV;
        RETURN;
    END

    IF @HanhDong IS NULL OR @HanhDong NOT IN ('UPSERT', 'DELETE')
        THROW 51011, 'HanhDong must be LIST, UPSERT, or DELETE.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'UPSERT'
        BEGIN
            IF @MaNV IS NULL OR @MaNV_QuanLy IS NULL OR @NgayLamViec IS NULL OR @CaLamViec IS NULL
                THROW 51012, 'Employee, manager, work date, and shift are required.', 1;

            IF @MaPhanCa IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.PHAN_CA WHERE MaPhanCa = @MaPhanCa)
            BEGIN
                UPDATE dbo.PHAN_CA
                SET MaNV = @MaNV,
                    MaNV_QuanLy = @MaNV_QuanLy,
                    NgayLamViec = @NgayLamViec,
                    CaLamViec = @CaLamViec,
                    TrangThai = @TrangThai
                WHERE MaPhanCa = @MaPhanCa;
            END
            ELSE
            BEGIN
                IF @MaPhanCa IS NULL
                BEGIN
                    DECLARE @NextPC INT;
                    SELECT @NextPC = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaPhanCa, 3, 10))), 0) + 1
                    FROM dbo.PHAN_CA WITH (UPDLOCK, HOLDLOCK)
                    WHERE MaPhanCa LIKE 'PC%';
                    SET @MaPhanCa = 'PC' + RIGHT('000' + CONVERT(VARCHAR(8), @NextPC), 3);
                END

                INSERT INTO dbo.PHAN_CA (MaPhanCa, MaNV, MaNV_QuanLy, NgayLamViec, CaLamViec, TrangThai)
                VALUES (@MaPhanCa, @MaNV, @MaNV_QuanLy, @NgayLamViec, @CaLamViec, @TrangThai);
            END
        END
        ELSE
        BEGIN
            IF @MaPhanCa IS NULL
                THROW 51013, 'MaPhanCa is required to delete a shift.', 1;

            DELETE FROM dbo.PHAN_CA WHERE MaPhanCa = @MaPhanCa;
            IF @@ROWCOUNT = 0
                THROW 51014, 'Shift was not found.', 1;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT pc.MaPhanCa, pc.MaNV, nv.HoTen, pc.MaNV_QuanLy, ql.HoTen AS TenQuanLy,
           pc.NgayLamViec, pc.CaLamViec, pc.TrangThai
    FROM dbo.PHAN_CA pc
    INNER JOIN dbo.NHAN_VIEN nv ON nv.MaNV = pc.MaNV
    INNER JOIN dbo.NHAN_VIEN ql ON ql.MaNV = pc.MaNV_QuanLy
    WHERE (@HanhDong = 'DELETE'
           AND (@MaNV IS NULL OR pc.MaNV = @MaNV)
           AND (@NgayTu IS NULL OR pc.NgayLamViec >= @NgayTu)
           AND (@NgayDen IS NULL OR pc.NgayLamViec <= @NgayDen))
       OR (@HanhDong = 'UPSERT' AND pc.MaPhanCa = @MaPhanCa)
    ORDER BY pc.NgayLamViec, pc.CaLamViec, pc.MaNV;
END;
GO

-- QL03: Quản lý đơn nghỉ; duyệt đơn sẽ chuyển các ca đang phân công trong khoảng nghỉ
CREATE OR ALTER PROCEDURE dbo.sp_QL03_QuanLyDonNghiPhep
    @HanhDong       VARCHAR(20) = 'LIST', -- LIST | CREATE | REVIEW
    @MaDon          VARCHAR(12) = NULL,
    @MaNV_XinNghi   VARCHAR(10) = NULL,
    @NgayBatDau     DATE = NULL,
    @NgayKetThuc    DATE = NULL,
    @LyDo           NVARCHAR(255) = NULL,
    @TrangThaiDuyet NVARCHAR(30) = NULL, -- Đã duyệt | Từ chối
    @MaNV_Duyet     VARCHAR(10) = NULL,
    @TrangThaiFilter NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST'
    BEGIN
        SELECT d.MaDon, d.MaNV_XinNghi, nv.HoTen AS TenNhanVien, d.NgayBatDau, d.NgayKetThuc,
               d.LyDo, d.TrangThaiDuyet, d.MaNV_Duyet, ql.HoTen AS TenNguoiDuyet, d.NgayDuyet
        FROM dbo.DON_NGHI_PHEP d
        INNER JOIN dbo.NHAN_VIEN nv ON nv.MaNV = d.MaNV_XinNghi
        LEFT JOIN dbo.NHAN_VIEN ql ON ql.MaNV = d.MaNV_Duyet
        WHERE (@MaNV_XinNghi IS NULL OR d.MaNV_XinNghi = @MaNV_XinNghi)
          AND (@TrangThaiFilter IS NULL OR d.TrangThaiDuyet = @TrangThaiFilter)
        ORDER BY d.NgayBatDau DESC, d.MaDon;
        RETURN;
    END

    IF @HanhDong IS NULL OR @HanhDong NOT IN ('CREATE', 'REVIEW')
        THROW 51021, 'HanhDong must be LIST, CREATE, or REVIEW.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'CREATE'
        BEGIN
            IF @MaNV_XinNghi IS NULL OR @NgayBatDau IS NULL OR @NgayKetThuc IS NULL OR @LyDo IS NULL
                THROW 51022, 'Employee, leave dates, and reason are required.', 1;
            IF @NgayKetThuc < @NgayBatDau
                THROW 51023, 'Leave end date cannot be earlier than start date.', 1;

            IF @MaDon IS NULL
            BEGIN
                DECLARE @NextNP INT;
                SELECT @NextNP = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaDon, 3, 10))), 0) + 1
                FROM dbo.DON_NGHI_PHEP WITH (UPDLOCK, HOLDLOCK)
                WHERE MaDon LIKE 'NP%';
                SET @MaDon = 'NP' + RIGHT('000' + CONVERT(VARCHAR(8), @NextNP), 3);
            END

            INSERT INTO dbo.DON_NGHI_PHEP
                (MaDon, MaNV_XinNghi, NgayBatDau, NgayKetThuc, LyDo, TrangThaiDuyet, MaNV_Duyet, NgayDuyet)
            VALUES
                (@MaDon, @MaNV_XinNghi, @NgayBatDau, @NgayKetThuc, @LyDo, N'Chờ duyệt', NULL, NULL);
        END
        ELSE
        BEGIN
            IF @MaDon IS NULL OR @MaNV_Duyet IS NULL OR @TrangThaiDuyet IS NULL
               OR @TrangThaiDuyet NOT IN (N'Đã duyệt', N'Từ chối')
                THROW 51024, 'A pending leave request, reviewer, and valid review status are required.', 1;

            UPDATE dbo.DON_NGHI_PHEP
            SET TrangThaiDuyet = @TrangThaiDuyet,
                MaNV_Duyet = @MaNV_Duyet,
                NgayDuyet = GETDATE()
            WHERE MaDon = @MaDon
              AND TrangThaiDuyet = N'Chờ duyệt';

            IF @@ROWCOUNT = 0
                THROW 51025, 'Pending leave request was not found or was already reviewed.', 1;

            IF @TrangThaiDuyet = N'Đã duyệt'
            BEGIN
                UPDATE pc
                SET TrangThai = N'Nghỉ phép'
                FROM dbo.PHAN_CA pc
                INNER JOIN dbo.DON_NGHI_PHEP d ON d.MaNV_XinNghi = pc.MaNV
                WHERE d.MaDon = @MaDon
                  AND pc.NgayLamViec BETWEEN d.NgayBatDau AND d.NgayKetThuc
                  AND pc.TrangThai = N'Đã phân công';
            END
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT d.MaDon, d.MaNV_XinNghi, nv.HoTen AS TenNhanVien, d.NgayBatDau, d.NgayKetThuc,
           d.LyDo, d.TrangThaiDuyet, d.MaNV_Duyet, ql.HoTen AS TenNguoiDuyet, d.NgayDuyet
    FROM dbo.DON_NGHI_PHEP d
    INNER JOIN dbo.NHAN_VIEN nv ON nv.MaNV = d.MaNV_XinNghi
    LEFT JOIN dbo.NHAN_VIEN ql ON ql.MaNV = d.MaNV_Duyet
    WHERE @MaDon IS NULL OR d.MaDon = @MaDon
    ORDER BY d.NgayBatDau DESC, d.MaDon;
END;
GO

-- QL04: Quản lý phim/phòng; tạo phòng mới sinh sơ đồ ghế chuẩn 5 hàng x 8 ghế
CREATE OR ALTER PROCEDURE dbo.sp_QL04_QuanLyPhimVaPhong
    @HanhDong       VARCHAR(20) = 'LIST_PHIM',
    @MaPhim         VARCHAR(10) = NULL,
    @TenPhim        NVARCHAR(200) = NULL,
    @TheLoai        NVARCHAR(100) = NULL,
    @ThoiLuong      INT = NULL,
    @DaoDien        NVARCHAR(100) = NULL,
    @NgayKhoiChieu  DATE = NULL,
    @GioiHanTuoi    VARCHAR(10) = NULL,
    @MaPhong        VARCHAR(10) = NULL,
    @MaCumRap       VARCHAR(10) = NULL,
    @TenPhong       NVARCHAR(50) = NULL,
    @LoaiPhong      NVARCHAR(20) = NULL,
    @TrangThaiPhong NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST_PHIM'
    BEGIN
        SELECT MaPhim, TenPhim, TheLoai, ThoiLuong, DaoDien, NgayKhoiChieu, GioiHanTuoi
        FROM dbo.PHIM
        WHERE @MaPhim IS NULL OR MaPhim = @MaPhim
        ORDER BY TenPhim, MaPhim;
        RETURN;
    END

    IF @HanhDong = 'LIST_PHONG'
    BEGIN
        SELECT pc.MaPhong, pc.MaCumRap, cr.TenCumRap, pc.TenPhong, pc.LoaiPhong, pc.TongSoGhe, pc.TrangThai,
               COUNT(g.MaGhe) AS SoGheThucTe
        FROM dbo.PHONG_CHIEU pc
        INNER JOIN dbo.CUM_RAP cr ON cr.MaCumRap = pc.MaCumRap
        LEFT JOIN dbo.GHE g ON g.MaPhong = pc.MaPhong
        WHERE @MaPhong IS NULL OR pc.MaPhong = @MaPhong
        GROUP BY pc.MaPhong, pc.MaCumRap, cr.TenCumRap, pc.TenPhong, pc.LoaiPhong, pc.TongSoGhe, pc.TrangThai
        ORDER BY pc.MaCumRap, pc.MaPhong;
        RETURN;
    END

    IF @HanhDong IS NULL OR @HanhDong NOT IN ('CREATE_PHIM', 'UPDATE_PHIM', 'DELETE_PHIM',
                                              'CREATE_PHONG', 'UPDATE_PHONG', 'DELETE_PHONG')
        THROW 51031, 'Unsupported film/room action.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'CREATE_PHIM'
        BEGIN
            IF @TenPhim IS NULL OR @TheLoai IS NULL OR @ThoiLuong IS NULL
               OR @NgayKhoiChieu IS NULL OR @GioiHanTuoi IS NULL
                THROW 51032, 'Film title, genre, duration, release date, and age rating are required.', 1;

            IF @MaPhim IS NULL
            BEGIN
                DECLARE @NextMV INT;
                SELECT @NextMV = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaPhim, 3, 8))), 0) + 1
                FROM dbo.PHIM WITH (UPDLOCK, HOLDLOCK)
                WHERE MaPhim LIKE 'MV%';
                SET @MaPhim = 'MV' + RIGHT('00' + CONVERT(VARCHAR(8), @NextMV), 2);
            END

            INSERT INTO dbo.PHIM (MaPhim, TenPhim, TheLoai, ThoiLuong, DaoDien, NgayKhoiChieu, GioiHanTuoi)
            VALUES (@MaPhim, @TenPhim, @TheLoai, @ThoiLuong, @DaoDien, @NgayKhoiChieu, @GioiHanTuoi);
        END
        ELSE IF @HanhDong = 'UPDATE_PHIM'
        BEGIN
            IF @MaPhim IS NULL
                THROW 51033, 'MaPhim is required to update a film.', 1;

            UPDATE dbo.PHIM
            SET TenPhim = ISNULL(@TenPhim, TenPhim),
                TheLoai = ISNULL(@TheLoai, TheLoai),
                ThoiLuong = ISNULL(@ThoiLuong, ThoiLuong),
                DaoDien = ISNULL(@DaoDien, DaoDien),
                NgayKhoiChieu = ISNULL(@NgayKhoiChieu, NgayKhoiChieu),
                GioiHanTuoi = ISNULL(@GioiHanTuoi, GioiHanTuoi)
            WHERE MaPhim = @MaPhim;
            IF @@ROWCOUNT = 0
                THROW 51034, 'Film was not found.', 1;
        END
        ELSE IF @HanhDong = 'DELETE_PHIM'
        BEGIN
            IF @MaPhim IS NULL
                THROW 51035, 'MaPhim is required to delete a film.', 1;
            IF EXISTS (SELECT 1 FROM dbo.SUAT_CHIEU WHERE MaPhim = @MaPhim)
                THROW 51036, 'Cannot delete a film referenced by showtimes.', 1;

            DELETE FROM dbo.PHIM WHERE MaPhim = @MaPhim;
            IF @@ROWCOUNT = 0
                THROW 51037, 'Film was not found.', 1;
        END
        ELSE IF @HanhDong = 'CREATE_PHONG'
        BEGIN
            IF @MaCumRap IS NULL OR @TenPhong IS NULL OR @LoaiPhong IS NULL
                THROW 51038, 'Cluster, room name, and room type are required.', 1;

            IF @MaPhong IS NULL
            BEGIN
                DECLARE @NextPhong INT;
                SELECT @NextPhong = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaPhong, 2, 9))), 0) + 1
                FROM dbo.PHONG_CHIEU WITH (UPDLOCK, HOLDLOCK)
                WHERE MaPhong LIKE 'P%';
                SET @MaPhong = 'P' + RIGHT('00' + CONVERT(VARCHAR(8), @NextPhong), 2);
            END

            INSERT INTO dbo.PHONG_CHIEU (MaPhong, MaCumRap, TenPhong, LoaiPhong, TongSoGhe, TrangThai)
            VALUES (@MaPhong, @MaCumRap, @TenPhong, @LoaiPhong, 40, ISNULL(@TrangThaiPhong, N'Sẵn sàng'));

            ;WITH Rows5 AS (
                SELECT 'A' AS HangGhe, N'Thường' AS LoaiGhe UNION ALL
                SELECT 'B', N'Thường' UNION ALL
                SELECT 'C', N'VIP' UNION ALL
                SELECT 'D', N'VIP' UNION ALL
                SELECT 'E', N'Đôi'
            ),
            Cols8 AS (
                SELECT 1 AS SoThuTu UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
                UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
            )
            INSERT INTO dbo.GHE (MaGhe, MaPhong, HangGhe, SoThuTu, LoaiGhe, TrangThaiGhe)
            SELECT @MaPhong + '_' + r.HangGhe + RIGHT('0' + CONVERT(VARCHAR(2), c.SoThuTu), 2),
                   @MaPhong, r.HangGhe, c.SoThuTu, r.LoaiGhe, N'Hoạt động'
            FROM Rows5 r
            CROSS JOIN Cols8 c;
        END
        ELSE IF @HanhDong = 'UPDATE_PHONG'
        BEGIN
            IF @MaPhong IS NULL
                THROW 51039, 'MaPhong is required to update a room.', 1;

            UPDATE dbo.PHONG_CHIEU
            SET MaCumRap = ISNULL(@MaCumRap, MaCumRap),
                TenPhong = ISNULL(@TenPhong, TenPhong),
                LoaiPhong = ISNULL(@LoaiPhong, LoaiPhong),
                TrangThai = ISNULL(@TrangThaiPhong, TrangThai)
            WHERE MaPhong = @MaPhong;
            IF @@ROWCOUNT = 0
                THROW 51040, 'Room was not found.', 1;
        END
        ELSE
        BEGIN
            IF @MaPhong IS NULL
                THROW 51041, 'MaPhong is required to delete a room.', 1;
            IF EXISTS (SELECT 1 FROM dbo.SUAT_CHIEU WHERE MaPhong = @MaPhong)
                THROW 51042, 'Cannot delete a room referenced by showtimes.', 1;
            IF EXISTS (SELECT 1 FROM dbo.LICH_SU_BAO_TRI_PHONG WHERE MaPhong = @MaPhong)
                THROW 51043, 'Cannot delete a room with maintenance history.', 1;

            DELETE FROM dbo.GHE WHERE MaPhong = @MaPhong;
            DELETE FROM dbo.PHONG_CHIEU WHERE MaPhong = @MaPhong;
            IF @@ROWCOUNT = 0
                THROW 51044, 'Room was not found.', 1;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @HanhDong LIKE '%PHIM'
    BEGIN
        SELECT MaPhim, TenPhim, TheLoai, ThoiLuong, DaoDien, NgayKhoiChieu, GioiHanTuoi
        FROM dbo.PHIM
        WHERE @MaPhim IS NULL OR MaPhim = @MaPhim
        ORDER BY TenPhim, MaPhim;
    END
    ELSE
    BEGIN
        SELECT pc.MaPhong, pc.MaCumRap, cr.TenCumRap, pc.TenPhong, pc.LoaiPhong, pc.TongSoGhe, pc.TrangThai,
               COUNT(g.MaGhe) AS SoGheThucTe
        FROM dbo.PHONG_CHIEU pc
        INNER JOIN dbo.CUM_RAP cr ON cr.MaCumRap = pc.MaCumRap
        LEFT JOIN dbo.GHE g ON g.MaPhong = pc.MaPhong
        WHERE @MaPhong IS NULL OR pc.MaPhong = @MaPhong
        GROUP BY pc.MaPhong, pc.MaCumRap, cr.TenCumRap, pc.TenPhong, pc.LoaiPhong, pc.TongSoGhe, pc.TrangThai
        ORDER BY pc.MaCumRap, pc.MaPhong;
    END
END;
GO

-- ============================================================================
-- QL05: Tạo suất chiếu, giữ khoảng khóa RB_10 và sinh giá ghế từ bảng giá chuẩn
CREATE OR ALTER PROCEDURE dbo.sp_QL05_TaoSuatChieu
    @MaPhim       VARCHAR(10),
    @MaPhong      VARCHAR(10),
    @NgayChieu    DATE,
    @GioBatDau    TIME(0),
    @KhungGio     NVARCHAR(20),
    @LoaiNgay     NVARCHAR(20),
    @MaSuat       VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    IF @MaPhim IS NULL OR @MaPhong IS NULL OR @NgayChieu IS NULL OR @GioBatDau IS NULL
       OR @KhungGio IS NULL OR @LoaiNgay IS NULL
        THROW 51051, 'Film, room, date, start time, time slot, and day type are required.', 1;

    IF @GioBatDau < CAST('08:00:00' AS TIME(0))
        THROW 51052, 'Showtime must start at or after 08:00.', 1;

    DECLARE @ThoiLuong INT, @LoaiPhong NVARCHAR(20), @TrangThaiPhong NVARCHAR(30);
    SELECT @ThoiLuong = p.ThoiLuong
    FROM dbo.PHIM p
    WHERE p.MaPhim = @MaPhim;
    IF @ThoiLuong IS NULL
        THROW 51053, 'Film was not found.', 1;

    SELECT @LoaiPhong = pc.LoaiPhong, @TrangThaiPhong = pc.TrangThai
    FROM dbo.PHONG_CHIEU pc
    WHERE pc.MaPhong = @MaPhong;
    IF @LoaiPhong IS NULL
        THROW 51054, 'Room was not found.', 1;
    IF @TrangThaiPhong <> N'Sẵn sàng'
        THROW 51055, 'Room is not ready for a showtime.', 1;

    DECLARE @ThoiDiemBatDau DATETIME2(0) =
        DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), @GioBatDau), CAST(@NgayChieu AS DATETIME2(0)));
    DECLARE @ThoiDiemKetThuc DATETIME2(0) = DATEADD(MINUTE, @ThoiLuong + 15, @ThoiDiemBatDau);
    IF CAST(@ThoiDiemKetThuc AS DATE) <> @NgayChieu
        THROW 51056, 'Film duration plus cleanup time must fit before midnight.', 1;

    DECLARE @GioKetThuc TIME(0) = CAST(@ThoiDiemKetThuc AS TIME(0));
    IF @GioKetThuc <= @GioBatDau
        THROW 51057, 'Calculated showtime end is invalid.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- IX_SUATCHIEU_PHONG_NGAY_GIO supports a serializable range lock for RB_10.
        IF EXISTS (
            SELECT 1
            FROM dbo.SUAT_CHIEU WITH (UPDLOCK, HOLDLOCK, INDEX(IX_SUATCHIEU_PHONG_NGAY_GIO))
            WHERE MaPhong = @MaPhong
              AND NgayChieu = @NgayChieu
              AND TrangThaiSuatChieu <> N'Hủy sự cố'
              AND GioBatDau < @GioKetThuc
              AND GioKetThuc > @GioBatDau
        )
            THROW 51058, 'Vi phạm RB_10: showtime overlaps another show in this room.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.GHE g
            LEFT JOIN dbo.BANG_GIA_CHUAN bg
                ON bg.LoaiPhong = @LoaiPhong
               AND bg.KhungGio = @KhungGio
               AND bg.LoaiNgay = @LoaiNgay
               AND bg.LoaiGhe = g.LoaiGhe
            WHERE g.MaPhong = @MaPhong
              AND bg.MaGia IS NULL
        )
            THROW 51059, 'Standard ticket price is missing for at least one seat type.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.GHE WHERE MaPhong = @MaPhong)
            THROW 51060, 'Room does not have any physical seats.', 1;

        IF @MaSuat IS NULL
        BEGIN
            DECLARE @NextSuat INT;
            SELECT @NextSuat = ISNULL(MAX(TRY_CONVERT(INT, SUBSTRING(MaSuat, 3, 8))), 0) + 1
            FROM dbo.SUAT_CHIEU WITH (UPDLOCK, HOLDLOCK)
            WHERE MaSuat LIKE 'SC%';
            SET @MaSuat = 'SC' + RIGHT(
                '000' + CONVERT(VARCHAR(8), @NextSuat),
                CASE WHEN @NextSuat >= 1000 THEN LEN(CONVERT(VARCHAR(8), @NextSuat)) ELSE 3 END
            );
        END

        INSERT INTO dbo.SUAT_CHIEU
            (MaSuat, MaPhim, MaPhong, NgayChieu, GioBatDau, GioKetThuc, KhungGio, LoaiNgay, TrangThaiSuatChieu, GhiChuSuCo)
        VALUES
            (@MaSuat, @MaPhim, @MaPhong, @NgayChieu, @GioBatDau, @GioKetThuc, @KhungGio, @LoaiNgay, N'Sắp chiếu', NULL);

        INSERT INTO dbo.CHI_TIET_SUAT_GHE
            (MaSuat, MaGhe, TrangThai, ThoiDiemGiuCho, HanGiuCho, MaTK_GiuCho, GiaVe)
        SELECT
            @MaSuat,
            g.MaGhe,
            CASE WHEN g.TrangThaiGhe = N'Bảo trì' THEN N'Bảo trì' ELSE N'Trống' END,
            NULL,
            NULL,
            NULL,
            bg.GiaVe
        FROM dbo.GHE g
        INNER JOIN dbo.BANG_GIA_CHUAN bg
            ON bg.LoaiPhong = @LoaiPhong
           AND bg.KhungGio = @KhungGio
           AND bg.LoaiNgay = @LoaiNgay
           AND bg.LoaiGhe = g.LoaiGhe
        WHERE g.MaPhong = @MaPhong;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT sc.MaSuat, sc.MaPhim, p.TenPhim, sc.MaPhong, pc.TenPhong, sc.NgayChieu,
           sc.GioBatDau, sc.GioKetThuc, sc.KhungGio, sc.LoaiNgay, sc.TrangThaiSuatChieu,
           (SELECT COUNT(*) FROM dbo.CHI_TIET_SUAT_GHE c WHERE c.MaSuat = sc.MaSuat) AS SoGheDaTao
    FROM dbo.SUAT_CHIEU sc
    INNER JOIN dbo.PHIM p ON p.MaPhim = sc.MaPhim
    INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
    WHERE sc.MaSuat = @MaSuat;
END;
GO

-- QL06: Hủy suất hoặc chuyển phòng; vé bị ảnh hưởng chuyển sang trạng thái xử lý sự cố
CREATE OR ALTER PROCEDURE dbo.sp_QL06_XuLySuCoSuatChieu
    @MaSuat       VARCHAR(10),
    @HanhDong     VARCHAR(20), -- HUY | CHUYEN_PHONG
    @MaPhongMoi   VARCHAR(10) = NULL,
    @GhiChuSuCo   NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaSuat IS NULL OR @HanhDong IS NULL OR @HanhDong NOT IN ('HUY', 'CHUYEN_PHONG')
        THROW 51061, 'MaSuat and a valid HUY/CHUYEN_PHONG action are required.', 1;
    IF @HanhDong = 'CHUYEN_PHONG' AND @MaPhongMoi IS NULL
        THROW 51062, 'MaPhongMoi is required to transfer a showtime.', 1;

    DECLARE @MaPhongCu VARCHAR(10), @MaCumRap VARCHAR(10), @NgayChieu DATE,
            @GioBatDau TIME(0), @GioKetThuc TIME(0), @KhungGio NVARCHAR(20), @LoaiNgay NVARCHAR(20),
            @TrangThai NVARCHAR(30), @LoaiPhongMoi NVARCHAR(20), @TrangThaiPhongMoi NVARCHAR(30),
            @SoVeAnhHuong INT = 0;
    DECLARE @HoaDonAnhHuong TABLE (MaHD VARCHAR(12) PRIMARY KEY);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaPhongCu = sc.MaPhong, @NgayChieu = sc.NgayChieu,
               @GioBatDau = sc.GioBatDau, @GioKetThuc = sc.GioKetThuc,
               @KhungGio = sc.KhungGio, @LoaiNgay = sc.LoaiNgay,
               @TrangThai = sc.TrangThaiSuatChieu, @MaCumRap = pc.MaCumRap
        FROM dbo.SUAT_CHIEU sc WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
        WHERE sc.MaSuat = @MaSuat;

        IF @MaPhongCu IS NULL
            THROW 51063, 'Showtime was not found.', 1;
        IF @TrangThai <> N'Sắp chiếu'
            THROW 51064, 'Only an upcoming showtime can be processed for an incident.', 1;

        IF @HanhDong = 'CHUYEN_PHONG'
        BEGIN
            SELECT @LoaiPhongMoi = pc.LoaiPhong, @TrangThaiPhongMoi = pc.TrangThai
            FROM dbo.PHONG_CHIEU pc
            WHERE pc.MaPhong = @MaPhongMoi AND pc.MaCumRap = @MaCumRap;

            IF @LoaiPhongMoi IS NULL
                THROW 51065, 'Target room was not found in the same cinema cluster.', 1;
            IF @MaPhongMoi = @MaPhongCu
                THROW 51066, 'Target room must differ from the current room.', 1;
            IF @TrangThaiPhongMoi <> N'Sẵn sàng'
                THROW 51067, 'Target room is not ready.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.GHE WHERE MaPhong = @MaPhongMoi)
                THROW 51072, 'Target room does not have any physical seats.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.SUAT_CHIEU WITH (UPDLOCK, HOLDLOCK, INDEX(IX_SUATCHIEU_PHONG_NGAY_GIO))
                WHERE MaPhong = @MaPhongMoi
                  AND NgayChieu = @NgayChieu
                  AND MaSuat <> @MaSuat
                  AND TrangThaiSuatChieu <> N'Hủy sự cố'
                  AND GioBatDau < @GioKetThuc
                  AND GioKetThuc > @GioBatDau
            )
                THROW 51068, 'Vi phạm RB_10: target room already has an overlapping showtime.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.GHE g
                LEFT JOIN dbo.BANG_GIA_CHUAN bg
                    ON bg.LoaiPhong = @LoaiPhongMoi
                   AND bg.KhungGio = @KhungGio
                   AND bg.LoaiNgay = @LoaiNgay
                   AND bg.LoaiGhe = g.LoaiGhe
                WHERE g.MaPhong = @MaPhongMoi
                  AND bg.MaGia IS NULL
            )
                THROW 51069, 'Standard ticket price is missing for a target-room seat type.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.VE_XEM_PHIM v
                INNER JOIN dbo.GHE oldG ON oldG.MaGhe = v.MaGhe AND oldG.MaPhong = @MaPhongCu
                LEFT JOIN dbo.GHE newG
                    ON newG.MaPhong = @MaPhongMoi
                   AND newG.HangGhe = oldG.HangGhe
                   AND newG.SoThuTu = oldG.SoThuTu
                WHERE v.MaSuat = @MaSuat
                  AND newG.MaGhe IS NULL
            )
                THROW 51070, 'Target room has no matching seat for one or more existing tickets.', 1;

            INSERT INTO @HoaDonAnhHuong (MaHD)
            SELECT DISTINCT MaHD
            FROM dbo.VE_XEM_PHIM
            WHERE MaSuat = @MaSuat
              AND TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé');
            SELECT @SoVeAnhHuong = COUNT(*)
            FROM dbo.VE_XEM_PHIM
            WHERE MaSuat = @MaSuat
              AND TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé');

            IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_SUAT_GHE WHERE MaSuat = @MaSuat AND MaGhe IN (SELECT MaGhe FROM dbo.GHE WHERE MaPhong = @MaPhongMoi))
                THROW 51071, 'Target-room seat rows already exist for this showtime.', 1;

            INSERT INTO dbo.CHI_TIET_SUAT_GHE
                (MaSuat, MaGhe, TrangThai, ThoiDiemGiuCho, HanGiuCho, MaTK_GiuCho, GiaVe)
            SELECT @MaSuat, g.MaGhe,
                   CASE WHEN g.TrangThaiGhe = N'Bảo trì' THEN N'Bảo trì' ELSE N'Trống' END,
                   NULL, NULL, NULL, bg.GiaVe
            FROM dbo.GHE g
            INNER JOIN dbo.BANG_GIA_CHUAN bg
                ON bg.LoaiPhong = @LoaiPhongMoi
               AND bg.KhungGio = @KhungGio
               AND bg.LoaiNgay = @LoaiNgay
               AND bg.LoaiGhe = g.LoaiGhe
            WHERE g.MaPhong = @MaPhongMoi;

            UPDATE v
            SET MaGhe = newG.MaGhe,
                TrangThaiVe = CASE
                    WHEN v.TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé')
                    THEN N'Chờ hoàn tiền/Đổi suất'
                    ELSE v.TrangThaiVe
                END
            FROM dbo.VE_XEM_PHIM v
            INNER JOIN dbo.GHE oldG ON oldG.MaGhe = v.MaGhe AND oldG.MaPhong = @MaPhongCu
            INNER JOIN dbo.GHE newG
                ON newG.MaPhong = @MaPhongMoi
               AND newG.HangGhe = oldG.HangGhe
               AND newG.SoThuTu = oldG.SoThuTu
            WHERE v.MaSuat = @MaSuat;

            DELETE c
            FROM dbo.CHI_TIET_SUAT_GHE c
            INNER JOIN dbo.GHE g ON g.MaGhe = c.MaGhe
            WHERE c.MaSuat = @MaSuat
              AND g.MaPhong = @MaPhongCu;

            UPDATE dbo.SUAT_CHIEU
            SET MaPhong = @MaPhongMoi,
                TrangThaiSuatChieu = N'Đã chuyển phòng',
                GhiChuSuCo = COALESCE(@GhiChuSuCo, N'Chuyển phòng từ ' + @MaPhongCu + N' sang ' + @MaPhongMoi)
            WHERE MaSuat = @MaSuat;
        END
        ELSE
        BEGIN
            UPDATE dbo.SUAT_CHIEU
            SET TrangThaiSuatChieu = N'Hủy sự cố',
                GhiChuSuCo = COALESCE(@GhiChuSuCo, N'Hủy suất do sự cố')
            WHERE MaSuat = @MaSuat;

            UPDATE dbo.CHI_TIET_SUAT_GHE
            SET TrangThai = N'Trống',
                ThoiDiemGiuCho = NULL,
                HanGiuCho = NULL,
                MaTK_GiuCho = NULL
            WHERE MaSuat = @MaSuat
              AND TrangThai = N'Đang giữ chỗ';

            INSERT INTO @HoaDonAnhHuong (MaHD)
            SELECT DISTINCT MaHD
            FROM dbo.VE_XEM_PHIM
            WHERE MaSuat = @MaSuat
              AND TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé');

            UPDATE dbo.VE_XEM_PHIM
            SET TrangThaiVe = N'Chờ hoàn tiền/Đổi suất'
            WHERE MaSuat = @MaSuat
              AND TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé');
            SET @SoVeAnhHuong = @@ROWCOUNT;
        END

        UPDATE hd
        SET TrangThai = N'Chờ hoàn tiền/Đổi suất'
        FROM dbo.HOA_DON hd
        INNER JOIN @HoaDonAnhHuong affected ON affected.MaHD = hd.MaHD
        WHERE NOT EXISTS (
              SELECT 1
              FROM dbo.VE_XEM_PHIM v
              WHERE v.MaHD = hd.MaHD
                AND v.TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé')
          );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT sc.MaSuat, sc.MaPhim, sc.MaPhong, pc.TenPhong, sc.NgayChieu,
           sc.GioBatDau, sc.GioKetThuc, sc.TrangThaiSuatChieu, sc.GhiChuSuCo,
           @SoVeAnhHuong AS SoVeCanXuLy
    FROM dbo.SUAT_CHIEU sc
    INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
    WHERE sc.MaSuat = @MaSuat;

    SELECT v.MaVe, v.MaHD, v.MaSuat, v.MaGhe, v.TrangThaiVe, v.TienHoanTra
    FROM dbo.VE_XEM_PHIM v
    WHERE v.MaSuat = @MaSuat
    ORDER BY v.MaVe;
END;
GO

-- QL07: Quản lý dịch vụ, combo và định lượng thành phần (RB_07)
CREATE OR ALTER PROCEDURE dbo.sp_QL07_QuanLyDichVuCombo
    @HanhDong           VARCHAR(20) = 'LIST', -- LIST | UPSERT | SET_COMPONENT | REMOVE_COMPONENT | DELETE
    @MaDV               VARCHAR(10) = NULL,
    @TenDV              NVARCHAR(100) = NULL,
    @LoaiDV             NVARCHAR(30) = NULL,
    @DonViTinh          NVARCHAR(20) = NULL,
    @DonGia             DECIMAL(10, 2) = NULL,
    @MoTa               NVARCHAR(255) = NULL,
    @TrangThai          NVARCHAR(20) = NULL,
    @MaDV_ThanhPhan     VARCHAR(10) = NULL,
    @SoLuong            INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST'
    BEGIN
        SELECT dv.MaDV, dv.TenDV, dv.LoaiDV, dv.DonViTinh, dv.DonGia,
               dv.MoTa, dv.TrangThai,
               ISNULL(SUM(ISNULL(cc.SoLuong * thanhPhan.DonGia, 0)), 0) AS TongGiaThanhPhan
        FROM dbo.DICH_VU dv
        LEFT JOIN dbo.CHI_TIET_COMBO cc ON cc.MaCombo = dv.MaDV
        LEFT JOIN dbo.DICH_VU thanhPhan ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
        GROUP BY dv.MaDV, dv.TenDV, dv.LoaiDV, dv.DonViTinh, dv.DonGia,
                 dv.MoTa, dv.TrangThai
        ORDER BY dv.LoaiDV, dv.MaDV;

        SELECT cc.MaCombo, cc.MaDV_ThanhPhan, thanhPhan.TenDV,
               cc.SoLuong, thanhPhan.DonGia,
               cc.SoLuong * thanhPhan.DonGia AS ThanhTienThanhPhan
        FROM dbo.CHI_TIET_COMBO cc
        INNER JOIN dbo.DICH_VU thanhPhan ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
        ORDER BY cc.MaCombo, cc.MaDV_ThanhPhan;
        RETURN;
    END

    IF @HanhDong NOT IN ('UPSERT', 'SET_COMPONENT', 'REMOVE_COMPONENT', 'DELETE')
        THROW 51100, 'QL07 action must be LIST, UPSERT, SET_COMPONENT, REMOVE_COMPONENT, or DELETE.', 1;
    IF @MaDV IS NULL
        THROW 51101, 'MaDV is required for this QL07 action.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'UPSERT'
        BEGIN
            IF @TenDV IS NULL OR @LoaiDV IS NULL OR @DonViTinh IS NULL
               OR @DonGia IS NULL OR @TrangThai IS NULL
                THROW 51102, 'Service name, type, unit, price, and status are required.', 1;
            IF @LoaiDV NOT IN (N'Món đơn', N'Combo', N'Souvenir')
               OR @DonGia < 0
               OR @TrangThai NOT IN (N'Đang bán', N'Ngừng bán')
                THROW 51103, 'Service type, price, or status is invalid.', 1;

            DECLARE @LoaiDVHienTai NVARCHAR(30);
            SELECT @LoaiDVHienTai = LoaiDV
            FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK)
            WHERE MaDV = @MaDV;

            IF EXISTS (
                SELECT 1
                FROM dbo.CHI_TIET_COMBO WITH (UPDLOCK, HOLDLOCK)
                WHERE MaCombo = @MaDV
            ) AND @LoaiDV <> N'Combo'
                THROW 51104, 'A service with combo components cannot be changed to a non-combo type.', 1;

            IF @LoaiDV = N'Combo' AND EXISTS (
                SELECT cc.MaCombo
                FROM dbo.CHI_TIET_COMBO cc WITH (UPDLOCK, HOLDLOCK)
                INNER JOIN dbo.DICH_VU thanhPhan WITH (HOLDLOCK)
                    ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
                WHERE cc.MaCombo = @MaDV
                GROUP BY cc.MaCombo
                HAVING SUM(cc.SoLuong * thanhPhan.DonGia) > @DonGia
            )
                THROW 51105, 'RB_07: Combo price cannot exceed the total price of its components.', 1;

            IF @LoaiDV <> N'Combo' AND EXISTS (
                SELECT cc.MaCombo
                FROM dbo.CHI_TIET_COMBO cc WITH (UPDLOCK, HOLDLOCK)
                INNER JOIN dbo.DICH_VU combo WITH (UPDLOCK, HOLDLOCK)
                    ON combo.MaDV = cc.MaCombo
                INNER JOIN dbo.DICH_VU thanhPhan WITH (HOLDLOCK)
                    ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
                WHERE cc.MaCombo IN (
                    SELECT MaCombo
                    FROM dbo.CHI_TIET_COMBO WITH (HOLDLOCK)
                    WHERE MaDV_ThanhPhan = @MaDV
                )
                GROUP BY cc.MaCombo, combo.DonGia
                HAVING SUM(
                    cc.SoLuong *
                    CASE WHEN cc.MaDV_ThanhPhan = @MaDV THEN @DonGia ELSE thanhPhan.DonGia END
                ) < combo.DonGia
            )
                THROW 51106, 'RB_07: This price would make an existing combo cheaper than its components.', 1;

            IF @LoaiDVHienTai IS NULL
            BEGIN
                INSERT INTO dbo.DICH_VU (MaDV, TenDV, LoaiDV, DonViTinh, DonGia, MoTa, TrangThai)
                VALUES (@MaDV, @TenDV, @LoaiDV, @DonViTinh, @DonGia, @MoTa, @TrangThai);
            END
            ELSE
            BEGIN
                UPDATE dbo.DICH_VU
                SET TenDV = @TenDV,
                    LoaiDV = @LoaiDV,
                    DonViTinh = @DonViTinh,
                    DonGia = @DonGia,
                    MoTa = @MoTa,
                    TrangThai = @TrangThai
                WHERE MaDV = @MaDV;
            END
        END
        ELSE IF @HanhDong = 'SET_COMPONENT'
        BEGIN
            IF @MaDV_ThanhPhan IS NULL OR @SoLuong IS NULL OR @SoLuong <= 0
                THROW 51107, 'Component service and a positive quantity are required.', 1;

            DECLARE @GiaCombo DECIMAL(10, 2), @GiaThanhPhan DECIMAL(10, 2),
                    @LoaiThanhPhan NVARCHAR(30), @TongGiaThanhPhanKhac DECIMAL(18, 2);

            SELECT @GiaCombo = DonGia
            FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK)
            WHERE MaDV = @MaDV AND LoaiDV = N'Combo';
            IF @GiaCombo IS NULL
                THROW 51108, 'MaDV must identify an existing combo.', 1;

            SELECT @GiaThanhPhan = DonGia, @LoaiThanhPhan = LoaiDV
            FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK)
            WHERE MaDV = @MaDV_ThanhPhan;
            IF @GiaThanhPhan IS NULL
                THROW 51109, 'Component service was not found.', 1;
            IF @LoaiThanhPhan = N'Combo'
                THROW 51110, 'A combo cannot contain another combo.', 1;

            SELECT @TongGiaThanhPhanKhac = ISNULL(SUM(cc.SoLuong * dv.DonGia), 0)
            FROM dbo.CHI_TIET_COMBO cc WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.DICH_VU dv WITH (HOLDLOCK) ON dv.MaDV = cc.MaDV_ThanhPhan
            WHERE cc.MaCombo = @MaDV
              AND cc.MaDV_ThanhPhan <> @MaDV_ThanhPhan;

            IF @TongGiaThanhPhanKhac + (@SoLuong * @GiaThanhPhan) > @GiaCombo
                THROW 51111, 'RB_07: Combo price cannot exceed the total price of its components.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.CHI_TIET_COMBO WITH (UPDLOCK, HOLDLOCK)
                WHERE MaCombo = @MaDV AND MaDV_ThanhPhan = @MaDV_ThanhPhan
            )
                UPDATE dbo.CHI_TIET_COMBO
                SET SoLuong = @SoLuong
                WHERE MaCombo = @MaDV AND MaDV_ThanhPhan = @MaDV_ThanhPhan;
            ELSE
                INSERT INTO dbo.CHI_TIET_COMBO (MaCombo, MaDV_ThanhPhan, SoLuong)
                VALUES (@MaDV, @MaDV_ThanhPhan, @SoLuong);
        END
        ELSE IF @HanhDong = 'REMOVE_COMPONENT'
        BEGIN
            IF @MaDV_ThanhPhan IS NULL
                THROW 51112, 'MaDV_ThanhPhan is required to remove a combo component.', 1;
            IF NOT EXISTS (
                SELECT 1
                FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK)
                WHERE MaDV = @MaDV AND LoaiDV = N'Combo'
            )
                THROW 51113, 'MaDV must identify an existing combo.', 1;

            DELETE dbo.CHI_TIET_COMBO
            WHERE MaCombo = @MaDV AND MaDV_ThanhPhan = @MaDV_ThanhPhan;
            IF @@ROWCOUNT = 0
                THROW 51114, 'The requested combo component was not found.', 1;
        END
        ELSE
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK) WHERE MaDV = @MaDV
            )
                THROW 51115, 'Service was not found.', 1;
            IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_COMBO WHERE MaCombo = @MaDV OR MaDV_ThanhPhan = @MaDV)
               OR EXISTS (SELECT 1 FROM dbo.TON_KHO_CUM_RAP WHERE MaDV = @MaDV)
               OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_DV WHERE MaDV = @MaDV)
                THROW 51116, 'Service is referenced by a combo, inventory, or invoice and cannot be deleted.', 1;

            DELETE dbo.DICH_VU WHERE MaDV = @MaDV;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT MaDV, TenDV, LoaiDV, DonViTinh, DonGia, MoTa, TrangThai
    FROM dbo.DICH_VU
    WHERE MaDV = @MaDV;

    SELECT cc.MaCombo, cc.MaDV_ThanhPhan, dv.TenDV, cc.SoLuong, dv.DonGia,
           cc.SoLuong * dv.DonGia AS ThanhTienThanhPhan
    FROM dbo.CHI_TIET_COMBO cc
    INNER JOIN dbo.DICH_VU dv ON dv.MaDV = cc.MaDV_ThanhPhan
    WHERE cc.MaCombo = @MaDV
    ORDER BY cc.MaDV_ThanhPhan;
END;
GO

-- QL08: Khai báo đầu kỳ, kiểm kê tồn kho và cập nhật giá (UPDLOCK)
CREATE OR ALTER PROCEDURE dbo.sp_QL08_QuanLyTonKhoCumRap
    @HanhDong           VARCHAR(20) = 'LIST', -- LIST | OPENING | COUNT | CHANGE_PRICE
    @MaCumRap           VARCHAR(10) = NULL,
    @MaDV               VARCHAR(10) = NULL,
    @TonKhoDauKy        INT = NULL,
    @SoLuongTon         INT = NULL,
    @NguongToiThieu     INT = NULL,
    @SoLuongKiemKe      INT = NULL,
    @DonGiaMoi          DECIMAL(10, 2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @HanhDong = 'LIST'
    BEGIN
        SELECT tk.MaCumRap, cr.TenCumRap, tk.MaDV, dv.TenDV, dv.LoaiDV,
               dv.DonGia, tk.TonKhoDauKy, tk.SoLuongTon, tk.NguongToiThieu,
               tk.NgayCapNhat
        FROM dbo.TON_KHO_CUM_RAP tk
        INNER JOIN dbo.CUM_RAP cr ON cr.MaCumRap = tk.MaCumRap
        INNER JOIN dbo.DICH_VU dv ON dv.MaDV = tk.MaDV
        WHERE @MaCumRap IS NULL OR tk.MaCumRap = @MaCumRap
        ORDER BY tk.MaCumRap, tk.MaDV;
        RETURN;
    END

    IF @HanhDong NOT IN ('OPENING', 'COUNT', 'CHANGE_PRICE')
        THROW 51120, 'QL08 action must be LIST, OPENING, COUNT, or CHANGE_PRICE.', 1;
    IF @MaCumRap IS NULL OR @MaDV IS NULL
        THROW 51121, 'MaCumRap and MaDV are required for this QL08 action.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = 'OPENING'
        BEGIN
            IF @TonKhoDauKy IS NULL OR @NguongToiThieu IS NULL
               OR @TonKhoDauKy < 0 OR @NguongToiThieu < 0
               OR (@SoLuongTon IS NOT NULL AND @SoLuongTon < 0)
                THROW 51122, 'Opening stock, current stock, and minimum threshold must be non-negative.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.DICH_VU WITH (HOLDLOCK) WHERE MaDV = @MaDV)
                THROW 51123, 'Service was not found.', 1;
            IF EXISTS (
                SELECT 1
                FROM dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, HOLDLOCK)
                WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV
            )
                THROW 51124, 'Opening inventory already exists for this cluster and service.', 1;

            INSERT INTO dbo.TON_KHO_CUM_RAP
                (MaCumRap, MaDV, TonKhoDauKy, SoLuongTon, NguongToiThieu, NgayCapNhat)
            VALUES
                (@MaCumRap, @MaDV, @TonKhoDauKy, ISNULL(@SoLuongTon, @TonKhoDauKy),
                 @NguongToiThieu, GETDATE());
        END
        ELSE IF @HanhDong = 'COUNT'
        BEGIN
            IF @SoLuongKiemKe IS NULL OR @SoLuongKiemKe < 0
                THROW 51125, 'A non-negative counted stock quantity is required.', 1;

            UPDATE dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, ROWLOCK)
            SET SoLuongTon = @SoLuongKiemKe,
                NgayCapNhat = GETDATE()
            WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV;
            IF @@ROWCOUNT = 0
                THROW 51126, 'Inventory was not found for this cluster and service.', 1;
        END
        ELSE
        BEGIN
            IF @DonGiaMoi IS NULL OR @DonGiaMoi < 0
                THROW 51127, 'A non-negative new service price is required.', 1;

            DECLARE @TonHienTai INT, @LoaiDV NVARCHAR(30);
            SELECT @TonHienTai = SoLuongTon
            FROM dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, HOLDLOCK)
            WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV;
            IF @TonHienTai IS NULL
                THROW 51128, 'Inventory was not found for this cluster and service.', 1;

            SELECT @LoaiDV = LoaiDV
            FROM dbo.DICH_VU WITH (UPDLOCK, HOLDLOCK)
            WHERE MaDV = @MaDV;
            IF @LoaiDV IS NULL
                THROW 51129, 'Service was not found.', 1;

            IF @LoaiDV = N'Combo' AND EXISTS (
                SELECT cc.MaCombo
                FROM dbo.CHI_TIET_COMBO cc WITH (UPDLOCK, HOLDLOCK)
                INNER JOIN dbo.DICH_VU thanhPhan WITH (HOLDLOCK)
                    ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
                WHERE cc.MaCombo = @MaDV
                GROUP BY cc.MaCombo
                HAVING SUM(cc.SoLuong * thanhPhan.DonGia) > @DonGiaMoi
            )
                THROW 51130, 'RB_07: Combo price cannot be lower than the total price of its components.', 1;

            IF @LoaiDV <> N'Combo' AND EXISTS (
                SELECT cc.MaCombo
                FROM dbo.CHI_TIET_COMBO cc WITH (UPDLOCK, HOLDLOCK)
                INNER JOIN dbo.DICH_VU combo WITH (UPDLOCK, HOLDLOCK)
                    ON combo.MaDV = cc.MaCombo
                INNER JOIN dbo.DICH_VU thanhPhan WITH (HOLDLOCK)
                    ON thanhPhan.MaDV = cc.MaDV_ThanhPhan
                WHERE cc.MaCombo IN (
                    SELECT MaCombo
                    FROM dbo.CHI_TIET_COMBO WITH (HOLDLOCK)
                    WHERE MaDV_ThanhPhan = @MaDV
                )
                GROUP BY cc.MaCombo, combo.DonGia
                HAVING SUM(
                    cc.SoLuong *
                    CASE WHEN cc.MaDV_ThanhPhan = @MaDV THEN @DonGiaMoi ELSE thanhPhan.DonGia END
                ) < combo.DonGia
            )
                THROW 51131, 'RB_07: This price would invalidate an existing combo price.', 1;

            UPDATE dbo.DICH_VU
            SET DonGia = @DonGiaMoi
            WHERE MaDV = @MaDV;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT tk.MaCumRap, tk.MaDV, dv.TenDV, dv.LoaiDV, dv.DonGia,
           tk.TonKhoDauKy, tk.SoLuongTon, tk.NguongToiThieu, tk.NgayCapNhat
    FROM dbo.TON_KHO_CUM_RAP tk
    INNER JOIN dbo.DICH_VU dv ON dv.MaDV = tk.MaDV
    WHERE tk.MaCumRap = @MaCumRap AND tk.MaDV = @MaDV;
END;
GO

-- QL09: Thống kê doanh thu hóa đơn đã thanh toán và hoa hồng dịch vụ 1% (RB_09)
CREATE OR ALTER PROCEDURE dbo.sp_QL09_ThongKeDoanhThuHoaHong
    @TuNgay     DATE,
    @DenNgay    DATE,
    @MaNV       VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @TuNgay IS NULL OR @DenNgay IS NULL OR @DenNgay < @TuNgay
        THROW 51140, 'A valid date range with DenNgay on or after TuNgay is required.', 1;

    DECLARE @HoaDon TABLE (
        MaHD VARCHAR(12) PRIMARY KEY,
        TongTienVe DECIMAL(12, 2) NOT NULL,
        TongTienDichVu DECIMAL(12, 2) NOT NULL,
        TongThanhToan DECIMAL(12, 2) NOT NULL
    );
    DECLARE @HoaHong TABLE (
        MaNV VARCHAR(10) PRIMARY KEY,
        HoTen NVARCHAR(100) NOT NULL,
        DoanhSoDichVu DECIMAL(18, 2) NOT NULL,
        TienHoaHong DECIMAL(18, 2) NOT NULL
    );
    DECLARE @SoHoaDon INT, @TongTienVe DECIMAL(18, 2),
            @TongTienDichVu DECIMAL(18, 2), @TongDoanhThu DECIMAL(18, 2),
            @TongHoaHong DECIMAL(18, 2);

    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
        BEGIN TRANSACTION;

        INSERT INTO @HoaDon (MaHD, TongTienVe, TongTienDichVu, TongThanhToan)
        SELECT hd.MaHD, hd.TongTienVe, hd.TongTienDichVu, hd.TongThanhToan
        FROM dbo.HOA_DON hd WITH (HOLDLOCK, INDEX(IX_HOADON_NGAY_TRANGTHAI))
        WHERE hd.NgayGioLap >= @TuNgay
          AND hd.NgayGioLap < DATEADD(DAY, 1, @DenNgay)
          AND hd.TrangThai = N'Đã thanh toán';

        SELECT @SoHoaDon = COUNT(*),
               @TongTienVe = ISNULL(SUM(TongTienVe), 0),
               @TongTienDichVu = ISNULL(SUM(TongTienDichVu), 0),
               @TongDoanhThu = ISNULL(SUM(TongThanhToan), 0)
        FROM @HoaDon;

        INSERT INTO @HoaHong (MaNV, HoTen, DoanhSoDichVu, TienHoaHong)
        SELECT nv.MaNV, nv.HoTen,
               SUM(ct.ThanhTien),
               CAST(ROUND(SUM(ct.ThanhTien) * 0.01, 2) AS DECIMAL(18, 2))
        FROM @HoaDon hd
        INNER JOIN dbo.CHI_TIET_HOA_DON_DV ct WITH (HOLDLOCK) ON ct.MaHD = hd.MaHD
        INNER JOIN dbo.NHAN_VIEN nv WITH (HOLDLOCK) ON nv.MaNV = ct.MaNV_PhucVu
        WHERE ct.MaNV_PhucVu IS NOT NULL
          AND (@MaNV IS NULL OR nv.MaNV = @MaNV)
        GROUP BY nv.MaNV, nv.HoTen;

        SELECT @TongHoaHong = ISNULL(SUM(TienHoaHong), 0)
        FROM @HoaHong;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT @TuNgay AS TuNgay, @DenNgay AS DenNgay,
           @SoHoaDon AS SoHoaDon,
           @TongTienVe AS TongTienVe,
           @TongTienDichVu AS TongTienDichVu,
           @TongDoanhThu AS TongDoanhThu,
           CAST(1.00 AS DECIMAL(5, 2)) AS TyLeHoaHongPhanTram,
           @TongHoaHong AS TongHoaHong;

    SELECT MaNV, HoTen, DoanhSoDichVu, TienHoaHong
    FROM @HoaHong
    ORDER BY MaNV;
END;
GO

-- ============================================================================

-- 4. PHÂN HỆ NHÂN VIÊN KỸ THUẬT (KT01, KT02)
-- ============================================================================

-- KT01: Kiểm tra & cập nhật trạng thái phòng chiếu trước giờ chiếu 15 phút
CREATE OR ALTER PROCEDURE dbo.sp_KT01_KiemTraPhongChieu
    @MaPhong        VARCHAR(10),
    @MaNV_KyThuat   VARCHAR(10),
    @TrangThaiPhong NVARCHAR(30), -- Sẵn sàng | Đang dọn dẹp | Bảo trì
    @LoaiHangMuc    NVARCHAR(50),
    @TinhTrang      NVARCHAR(100),
    @BienPhapXuLy   NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;
    UPDATE dbo.PHONG_CHIEU WITH (UPDLOCK, ROWLOCK)
    SET TrangThai = @TrangThaiPhong
    WHERE MaPhong = @MaPhong;

    DECLARE @NextBT INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaBaoTri, 3, 10) AS INT)) FROM dbo.LICH_SU_BAO_TRI_PHONG WHERE MaBaoTri LIKE 'BT%'), 0) + 1;
    DECLARE @NewMaBT VARCHAR(12) = 'BT' + RIGHT('000' + CAST(@NextBT AS VARCHAR(8)), 3);

    INSERT INTO dbo.LICH_SU_BAO_TRI_PHONG (MaBaoTri, MaPhong, MaGhe, MaNV_KyThuat, ThoiDiemKiemTra, LoaiHangMuc, TinhTrang, BienPhapXuLy)
    VALUES (@NewMaBT, @MaPhong, NULL, @MaNV_KyThuat, GETDATE(), @LoaiHangMuc, @TinhTrang, @BienPhapXuLy);
    COMMIT TRAN;

    SELECT @NewMaBT AS MaBaoTri, @MaPhong AS MaPhong, @TrangThaiPhong AS TrangThaiMoi;
END;
GO

-- KT02: Bảo trì ghế ngồi (kích hoạt Trigger TRG_RB05_CapNhatBaoTriGhe khóa/mở các suất chiếu tương lai)
CREATE OR ALTER PROCEDURE dbo.sp_KT02_BaoTriGheNgoi
    @MaGhe              VARCHAR(15),
    @MaNV_KyThuat       VARCHAR(10),
    @TrangThaiGheMoi    NVARCHAR(30), -- Bảo trì | Hoạt động
    @TinhTrang          NVARCHAR(100),
    @BienPhapXuLy       NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MaPhong VARCHAR(10);
    SELECT @MaPhong = MaPhong FROM dbo.GHE WHERE MaGhe = @MaGhe;
    IF @MaPhong IS NULL
    BEGIN
        RAISERROR(N'Không tìm thấy ghế vật lý.', 16, 1);
        RETURN;
    END

    BEGIN TRAN;
    UPDATE dbo.GHE WITH (UPDLOCK, ROWLOCK)
    SET TrangThaiGhe = @TrangThaiGheMoi
    WHERE MaGhe = @MaGhe;

    DECLARE @NextBT2 INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaBaoTri, 3, 10) AS INT)) FROM dbo.LICH_SU_BAO_TRI_PHONG WHERE MaBaoTri LIKE 'BT%'), 0) + 1;
    DECLARE @NewMaBT2 VARCHAR(12) = 'BT' + RIGHT('000' + CAST(@NextBT2 AS VARCHAR(8)), 3);

    INSERT INTO dbo.LICH_SU_BAO_TRI_PHONG (MaBaoTri, MaPhong, MaGhe, MaNV_KyThuat, ThoiDiemKiemTra, LoaiHangMuc, TinhTrang, BienPhapXuLy)
    VALUES (@NewMaBT2, @MaPhong, @MaGhe, @MaNV_KyThuat, GETDATE(), N'Ghế ngồi', @TinhTrang, @BienPhapXuLy);
    COMMIT TRAN;

    SELECT
        @MaGhe AS MaGhe,
        @TrangThaiGheMoi AS TrangThaiGheMoi,
        (SELECT COUNT(*) FROM dbo.CHI_TIET_SUAT_GHE WHERE MaGhe = @MaGhe AND TrangThai = N'Bảo trì') AS SoSuatTuongLaiBiKhoa;
END;
GO

-- ============================================================================
-- 5. PHÂN HỆ KHÁCH HÀNG ONLINE (KH01, KH02, KH03, KH04)
-- ============================================================================

-- KH01: Đăng ký tài khoản khách hàng hội viên mới
CREATE OR ALTER PROCEDURE dbo.sp_KH01_DangKyKhachHang
    @TenDangNhap    VARCHAR(50),
    @MatKhau        VARCHAR(255),
    @HoTen          NVARCHAR(100),
    @SoDienThoai    VARCHAR(15),
    @Email          VARCHAR(100) = NULL,
    @LoaiThe        NVARCHAR(30) = N'Thường'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE TenDangNhap = @TenDangNhap)
    BEGIN
        RAISERROR(N'Tên đăng nhập này đã được sử dụng.', 16, 1);
        RETURN;
    END

    BEGIN TRAN;
    DECLARE @NextKH INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaKH, 3, 8) AS INT)) FROM dbo.KHACH_HANG WHERE MaKH LIKE 'KH%'), 0) + 1;
    DECLARE @NewMaKH VARCHAR(10) = 'KH' + RIGHT('00' + CAST(@NextKH AS VARCHAR(5)), CASE WHEN @NextKH >= 100 THEN 3 ELSE 2 END);

    INSERT INTO dbo.KHACH_HANG (MaKH, HoTen, SoDienThoai, Email, LoaiThe, DiemTichLuy)
    VALUES (@NewMaKH, @HoTen, @SoDienThoai, @Email, ISNULL(@LoaiThe, N'Thường'), 0);

    DECLARE @NextTK INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaTK, 3, 8) AS INT)) FROM dbo.TAI_KHOAN WHERE MaTK LIKE 'TK%'), 0) + 1;
    DECLARE @NewMaTK VARCHAR(10) = 'TK' + RIGHT('00' + CAST(@NextTK AS VARCHAR(5)), CASE WHEN @NextTK >= 100 THEN 3 ELSE 2 END);

    INSERT INTO dbo.TAI_KHOAN (MaTK, TenDangNhap, MatKhau, VaiTro, MaNV, MaKH, TrangThai)
    VALUES (@NewMaTK, @TenDangNhap, @MatKhau, N'Khách hàng', NULL, @NewMaKH, N'Hoạt động');
    COMMIT TRAN;

    EXEC dbo.sp_ALL01_DangNhap @TenDangNhap = @TenDangNhap, @MatKhau = @MatKhau;
END;
GO

-- KH02: Giữ ghế tạm thời 10 phút khi đặt vé Online (kiểm tra <= 6 vé/ngày & trước giờ chiếu >= 15 phút - RB_01, RB_02)
CREATE OR ALTER PROCEDURE dbo.sp_KH02_GiuGheTamOnline
    @MaTK               VARCHAR(10),
    @MaSuat             VARCHAR(10),
    @DanhSachGheJSON    NVARCHAR(MAX) -- JSON array: ["P04_D06", "P04_D07"]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    BEGIN TRAN;
    BEGIN TRY
        DECLARE @MaKH VARCHAR(10);
        SELECT @MaKH = MaKH FROM dbo.TAI_KHOAN WHERE MaTK = @MaTK AND TrangThai = N'Hoạt động';
        IF @MaKH IS NULL
            RAISERROR(N'Tài khoản khách hàng không hợp lệ.', 16, 1);

        -- Đọc tham số từ THAM_SO_HE_THONG
        DECLARE @SoPhutGiu INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('THOI_GIAN_GIU_GHE_ONLINE', 'THOI_GIAN_GIU_GHE_PHUT')), 10);
        DECLARE @HanMucVeNgay INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('SO_VE_TOI_DA_MOI_NGAY', 'SO_VE_TOI_DA_NGAY')), 6);
        DECLARE @DatTruocPhut INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('THOI_GIAN_DAT_TRUOC_TOI_THIEU', 'THOI_GIAN_DONG_DAT_VE_PHUT')), 15);

        DECLARE @NgayChieu DATE, @GioBatDau TIME(0), @TrangThaiSuat NVARCHAR(30);
        SELECT @NgayChieu = NgayChieu, @GioBatDau = GioBatDau, @TrangThaiSuat = TrangThaiSuatChieu
        FROM dbo.SUAT_CHIEU
        WHERE MaSuat = @MaSuat;

        IF @TrangThaiSuat <> N'Sắp chiếu'
            RAISERROR(N'Suất chiếu này không ở trạng thái mở bán.', 16, 1);

        DECLARE @ThoiDiemChieu DATETIME = DATEADD(SECOND, DATEDIFF(SECOND, '00:00:00', @GioBatDau), CAST(@NgayChieu AS DATETIME));
        IF DATEDIFF(MINUTE, GETDATE(), @ThoiDiemChieu) < @DatTruocPhut
            RAISERROR(N'Vi phạm RB_01: Phải đặt vé Online trước giờ bắt đầu suất chiếu ít nhất 15 phút.', 16, 1);

        DECLARE @GheYeuCau TABLE (MaGhe VARCHAR(15) PRIMARY KEY);
        INSERT INTO @GheYeuCau (MaGhe)
        SELECT DISTINCT CAST(value AS VARCHAR(15)) FROM OPENJSON(@DanhSachGheJSON);

        DECLARE @SoGheChon INT = (SELECT COUNT(*) FROM @GheYeuCau);
        IF @SoGheChon <= 0
            RAISERROR(N'Vui lòng chọn ít nhất 1 ghế.', 16, 1);

        -- RB_01: Kiểm tra hạn mức vé đã đặt trong ngày + số ghế đang chọn <= 6
        DECLARE @SoVeHomNay INT = (
            SELECT COUNT(*)
            FROM dbo.VE_XEM_PHIM v
            INNER JOIN dbo.HOA_DON hd ON v.MaHD = hd.MaHD
            WHERE hd.MaKH = @MaKH
              AND hd.KenhBan = N'Online'
              AND CAST(hd.NgayGioLap AS DATE) = CAST(GETDATE() AS DATE)
              AND v.TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé')
        );

        IF (@SoVeHomNay + @SoGheChon) > @HanMucVeNgay
            RAISERROR(N'Vi phạm RB_01: Vượt quá hạn mức tối đa 6 vé/ngày cho một tài khoản khách hàng.', 16, 1);

        -- Khóa cập nhật tuần tự theo thứ tự tăng dần MaGhe (Ordering Elements chống Cycle Deadlock + UPDLOCK chống Lost Update)
        DECLARE @CurGhe VARCHAR(15), @CurTT NVARCHAR(30), @CurTK VARCHAR(10), @CurHan DATETIME;
        DECLARE curGhe CURSOR LOCAL FAST_FORWARD FOR SELECT MaGhe FROM @GheYeuCau ORDER BY MaGhe ASC;
        OPEN curGhe;
        FETCH NEXT FROM curGhe INTO @CurGhe;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @CurTT = TrangThai, @CurTK = MaTK_GiuCho, @CurHan = HanGiuCho
            FROM dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
            WHERE MaSuat = @MaSuat AND MaGhe = @CurGhe;

            -- Nếu ghế quá hạn giữ chỗ thì coi như trống, ngược lại nếu người khác đang giữ hoặc đã bán/bảo trì thì từ chối
            IF @CurTT IS NULL
                RAISERROR(N'Ghế chọn không thuộc suất chiếu này.', 16, 1);

            IF @CurTT IN (N'Đã bán', N'Bảo trì')
               OR (@CurTT = N'Đang giữ chỗ' AND @CurTK <> @MaTK AND @CurHan >= GETDATE())
            BEGIN
                DECLARE @MsgGhe NVARCHAR(200) = N'Ghế ' + @CurGhe + N' hiện không còn trống (' + @CurTT + N').';
                RAISERROR(@MsgGhe, 16, 1);
            END

            UPDATE dbo.CHI_TIET_SUAT_GHE
            SET TrangThai = N'Đang giữ chỗ',
                ThoiDiemGiuCho = GETDATE(),
                HanGiuCho = DATEADD(MINUTE, @SoPhutGiu, GETDATE()),
                MaTK_GiuCho = @MaTK
            WHERE MaSuat = @MaSuat AND MaGhe = @CurGhe;

            FETCH NEXT FROM curGhe INTO @CurGhe;
        END
        CLOSE curGhe;
        DEALLOCATE curGhe;

        COMMIT TRAN;
        SELECT
            @MaSuat AS MaSuat,
            @SoGheChon AS SoGheDaGiu,
            DATEADD(MINUTE, @SoPhutGiu, GETDATE()) AS HanGiuCho,
            (@HanMucVeNgay - @SoVeHomNay) AS HanMucConLaiTrongNgay;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@Err, 16, 1);
    END CATCH
END;
GO

-- KH03: Thanh toán đặt vé Online (Ví điện tử / Thẻ -> Đã bán; Thanh toán tại quầy -> Giữ đến trước chiếu 15 phút)
CREATE OR ALTER PROCEDURE dbo.sp_KH03_ThanhToanDatVeOnline
    @MaTK               VARCHAR(10),
    @MaSuat             VARCHAR(10),
    @DanhSachGheJSON    NVARCHAR(MAX),          -- ["P04_D06", "P04_D07"]
    @DichVuJSON         NVARCHAR(MAX) = NULL,   -- [{"MaDV":"CB01","SoLuong":1}]
    @HinhThucThanhToan  NVARCHAR(30)            -- Ví điện tử | Thẻ | Thanh toán tại quầy
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    BEGIN TRAN;
    BEGIN TRY
        DECLARE @MaKH VARCHAR(10), @LoaiThe NVARCHAR(30);
        SELECT @MaKH = kh.MaKH, @LoaiThe = kh.LoaiThe
        FROM dbo.TAI_KHOAN tk
        INNER JOIN dbo.KHACH_HANG kh ON tk.MaKH = kh.MaKH
        WHERE tk.MaTK = @MaTK;

        IF @MaKH IS NULL
            RAISERROR(N'Không xác định được khách hàng.', 16, 1);

        DECLARE @MaCumRap VARCHAR(10), @NgayChieu DATE, @GioBatDau TIME(0);
        SELECT @MaCumRap = pc.MaCumRap, @NgayChieu = sc.NgayChieu, @GioBatDau = sc.GioBatDau
        FROM dbo.SUAT_CHIEU sc
        INNER JOIN dbo.PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
        WHERE sc.MaSuat = @MaSuat AND sc.TrangThaiSuatChieu = N'Sắp chiếu';

        IF @MaCumRap IS NULL
            RAISERROR(N'Suất chiếu không hợp lệ hoặc đã ngừng nhận đặt vé.', 16, 1);

        DECLARE @ThoiDiemChieu DATETIME = DATEADD(SECOND, DATEDIFF(SECOND, '00:00:00', @GioBatDau), CAST(@NgayChieu AS DATETIME));
        DECLARE @HanTaiQuayPhut INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('HAN_THANH_TOAN_TAI_QUAY', 'THOI_GIAN_DONG_DAT_VE_PHUT')), 15);
        DECLARE @HanMucVeNgay INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('SO_VE_TOI_DA_MOI_NGAY', 'SO_VE_TOI_DA_NGAY')), 6);

        IF DATEDIFF(MINUTE, GETDATE(), @ThoiDiemChieu) < @HanTaiQuayPhut
            RAISERROR(N'Vi phạm RB_01: Đã sát giờ chiếu (dưới 15 phút), không thể đặt vé Online.', 16, 1);

        DECLARE @GheDat TABLE (MaGhe VARCHAR(15) PRIMARY KEY, GiaVe DECIMAL(10,2));
        INSERT INTO @GheDat (MaGhe, GiaVe)
        SELECT DISTINCT CAST(j.value AS VARCHAR(15)), 0
        FROM OPENJSON(@DanhSachGheJSON) j;

        DECLARE @SoGhe INT = (SELECT COUNT(*) FROM @GheDat);
        DECLARE @SoVeDaDat INT = (
            SELECT COUNT(*)
            FROM dbo.VE_XEM_PHIM v
            INNER JOIN dbo.HOA_DON hd ON v.MaHD = hd.MaHD
            WHERE hd.MaKH = @MaKH AND hd.KenhBan = N'Online'
              AND CAST(hd.NgayGioLap AS DATE) = CAST(GETDATE() AS DATE)
              AND v.TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé')
        );
        IF (@SoVeDaDat + @SoGhe) > @HanMucVeNgay
            RAISERROR(N'Vi phạm RB_01: Quá hạn mức 6 vé/ngày trên tài khoản.', 16, 1);

        -- Khóa ghế theo thứ tự MaGhe ASC
        DECLARE @G VARCHAR(15), @TT NVARCHAR(30), @TK VARCHAR(10), @Han DATETIME, @Gia DECIMAL(10,2);
        DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT MaGhe FROM @GheDat ORDER BY MaGhe ASC;
        OPEN cur;
        FETCH NEXT FROM cur INTO @G;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @TT = TrangThai, @TK = MaTK_GiuCho, @Han = HanGiuCho, @Gia = GiaVe
            FROM dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
            WHERE MaSuat = @MaSuat AND MaGhe = @G;

            IF @TT IN (N'Đã bán', N'Bảo trì')
               OR (@TT = N'Đang giữ chỗ' AND ISNULL(@TK, '') <> @MaTK AND @Han >= GETDATE())
            BEGIN
                DECLARE @ErrSeat NVARCHAR(200) = N'Ghế ' + @G + N' đã có người đặt hoặc không khả dụng.';
                RAISERROR(@ErrSeat, 16, 1);
            END

            UPDATE @GheDat SET GiaVe = @Gia WHERE MaGhe = @G;
            FETCH NEXT FROM cur INTO @G;
        END
        CLOSE cur;
        DEALLOCATE cur;

        -- Áp dụng ưu đãi hạng thẻ hội viên (Thường 0%, Thành viên 5%, HSSV 10%, VIP 20%)
        DECLARE @PhanTramGiam DECIMAL(5,2) = CASE @LoaiThe
            WHEN N'VIP' THEN 20
            WHEN N'Học sinh/Sinh viên' THEN 10
            WHEN N'Thành viên' THEN 5
            ELSE 0
        END;

        DECLARE @TongTienVe DECIMAL(12,2) = ISNULL((SELECT SUM(GiaVe) FROM @GheDat), 0);
        DECLARE @TongTienDV DECIMAL(12,2) = 0;

        -- Kiểm tra & trừ tồn kho dịch vụ kèm theo (theo thứ tự MaDV ASC)
        DECLARE @DVDat TABLE (MaDV VARCHAR(10) PRIMARY KEY, SoLuong INT, DonGia DECIMAL(10,2));
        IF ISJSON(@DichVuJSON) = 1
        BEGIN
            INSERT INTO @DVDat (MaDV, SoLuong, DonGia)
            SELECT
                CAST(JSON_VALUE(value, '$.MaDV') AS VARCHAR(10)),
                CAST(JSON_VALUE(value, '$.SoLuong') AS INT),
                0
            FROM OPENJSON(@DichVuJSON)
            WHERE CAST(JSON_VALUE(value, '$.SoLuong') AS INT) > 0;

            DECLARE @CurDV VARCHAR(10), @CurSL INT, @Ton INT, @GiaDV DECIMAL(10,2);
            DECLARE curDV CURSOR LOCAL FAST_FORWARD FOR SELECT MaDV, SoLuong FROM @DVDat ORDER BY MaDV ASC;
            OPEN curDV;
            FETCH NEXT FROM curDV INTO @CurDV, @CurSL;
            WHILE @@FETCH_STATUS = 0
            BEGIN
                SELECT @GiaDV = DonGia FROM dbo.DICH_VU WHERE MaDV = @CurDV AND TrangThai = N'Đang bán';
                SELECT @Ton = SoLuongTon FROM dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, ROWLOCK) WHERE MaCumRap = @MaCumRap AND MaDV = @CurDV;

                IF @GiaDV IS NULL OR ISNULL(@Ton, 0) < @CurSL
                BEGIN
                    DECLARE @ErrTon NVARCHAR(200) = N'Vi phạm RB_07: Sản phẩm ' + @CurDV + N' không đủ số lượng tồn kho tại cụm rạp.';
                    RAISERROR(@ErrTon, 16, 1);
                END

                UPDATE dbo.TON_KHO_CUM_RAP
                SET SoLuongTon = SoLuongTon - @CurSL, NgayCapNhat = GETDATE()
                WHERE MaCumRap = @MaCumRap AND MaDV = @CurDV;

                UPDATE @DVDat SET DonGia = @GiaDV WHERE MaDV = @CurDV;
                FETCH NEXT FROM curDV INTO @CurDV, @CurSL;
            END
            CLOSE curDV;
            DEALLOCATE curDV;

            SELECT @TongTienDV = ISNULL(SUM(SoLuong * DonGia), 0) FROM @DVDat;
        END

        DECLARE @TongThanhToan DECIMAL(12,2) = ROUND(@TongTienVe * (1.0 - @PhanTramGiam / 100.0) + @TongTienDV, 0);
        DECLARE @LaTaiQuay BIT = CASE WHEN @HinhThucThanhToan = N'Thanh toán tại quầy' THEN 1 ELSE 0 END;

        DECLARE @NextHD INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaHD, 3, 10) AS INT)) FROM dbo.HOA_DON WHERE MaHD LIKE 'HD%'), 2611050) + 1;
        DECLARE @NewMaHD VARCHAR(12) = 'HD' + CAST(@NextHD AS VARCHAR(10));

        INSERT INTO dbo.HOA_DON (MaHD, MaKH, MaNV_Lap, MaNV_ThuNgan, NgayGioLap, KenhBan, HinhThucThanhToan, TongTienVe, TongTienDichVu, PhanTramGiamGia, TongThanhToan, TrangThai)
        VALUES (
            @NewMaHD, @MaKH, NULL, NULL, GETDATE(), N'Online', @HinhThucThanhToan,
            @TongTienVe, @TongTienDV, @PhanTramGiam, @TongThanhToan,
            CASE WHEN @LaTaiQuay = 1 THEN N'Chờ thanh toán' ELSE N'Đã thanh toán' END
        );

        -- Sinh các vé xem phim & cập nhật trạng thái ghế
        DECLARE @NextVE INT = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(MaVe, 3, 10) AS INT)) FROM dbo.VE_XEM_PHIM WHERE MaVe LIKE 'VE%'), 2611100);
        INSERT INTO dbo.VE_XEM_PHIM (MaVe, MaHD, MaSuat, MaGhe, GiaVeGoc, TrangThaiVe, TienHoanTra, NgayGioInVe)
        SELECT
            'VE' + CAST(@NextVE + ROW_NUMBER() OVER (ORDER BY MaGhe) AS VARCHAR(10)),
            @NewMaHD, @MaSuat, MaGhe, GiaVe,
            CASE WHEN @LaTaiQuay = 1 THEN N'Giữ chỗ tại quầy' ELSE N'Đã thanh toán' END,
            0, NULL
        FROM @GheDat;

        IF @LaTaiQuay = 1
        BEGIN
            UPDATE ctsg
            SET ctsg.TrangThai = N'Đang giữ chỗ',
                ctsg.ThoiDiemGiuCho = GETDATE(),
                ctsg.HanGiuCho = DATEADD(MINUTE, -@HanTaiQuayPhut, @ThoiDiemChieu),
                ctsg.MaTK_GiuCho = @MaTK
            FROM dbo.CHI_TIET_SUAT_GHE ctsg
            INNER JOIN @GheDat gd ON ctsg.MaGhe = gd.MaGhe
            WHERE ctsg.MaSuat = @MaSuat;
        END
        ELSE
        BEGIN
            UPDATE ctsg
            SET ctsg.TrangThai = N'Đã bán',
                ctsg.ThoiDiemGiuCho = NULL,
                ctsg.HanGiuCho = NULL,
                ctsg.MaTK_GiuCho = NULL
            FROM dbo.CHI_TIET_SUAT_GHE ctsg
            INNER JOIN @GheDat gd ON ctsg.MaGhe = gd.MaGhe
            WHERE ctsg.MaSuat = @MaSuat;

            UPDATE dbo.KHACH_HANG
            SET DiemTichLuy = DiemTichLuy + CAST(@TongThanhToan / 10000 AS INT)
            WHERE MaKH = @MaKH;
        END

        IF EXISTS (SELECT 1 FROM @DVDat)
        BEGIN
            INSERT INTO dbo.CHI_TIET_HOA_DON_DV (MaHD, MaDV, MaNV_PhucVu, SoLuong, DonGia, ThanhTien)
            SELECT @NewMaHD, MaDV, NULL, SoLuong, DonGia, SoLuong * DonGia
            FROM @DVDat;
        END

        COMMIT TRAN;
        SELECT @NewMaHD AS MaHD, @TongThanhToan AS TongThanhToan, @HinhThucThanhToan AS HinhThucThanhToan;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@Err, 16, 1);
    END CATCH
END;
GO

-- KH04: Quản lý vé của tôi, Hủy vé Online (hoàn 80% / phạt 100% - RB_04) & Đổi suất vé sự cố
CREATE OR ALTER PROCEDURE dbo.sp_KH04_QuanLyVaHuyVeOnline
    @MaTK           VARCHAR(10),
    @HanhDong       VARCHAR(20) = 'LIST', -- LIST | HUY_VE | DOI_SUAT
    @MaVe           VARCHAR(12) = NULL,
    @MaSuatMoi      VARCHAR(10) = NULL,
    @MaGheMoi       VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MaKH VARCHAR(10);
    SELECT @MaKH = MaKH FROM dbo.TAI_KHOAN WHERE MaTK = @MaTK;

    BEGIN TRY
        IF @HanhDong = 'HUY_VE'
        BEGIN
            BEGIN TRAN;
            DECLARE @MaHD VARCHAR(12), @MaSuat VARCHAR(10), @MaGhe VARCHAR(15), @GiaVeGoc DECIMAL(10,2),
                    @TrangThaiVe NVARCHAR(30), @PhanTramGiam DECIMAL(5,2), @NgayChieu DATE, @GioBatDau TIME(0);

            SELECT
                @MaHD = v.MaHD, @MaSuat = v.MaSuat, @MaGhe = v.MaGhe,
                @GiaVeGoc = v.GiaVeGoc, @TrangThaiVe = v.TrangThaiVe,
                @PhanTramGiam = hd.PhanTramGiamGia,
                @NgayChieu = sc.NgayChieu, @GioBatDau = sc.GioBatDau
            FROM dbo.VE_XEM_PHIM v WITH (UPDLOCK, ROWLOCK)
            INNER JOIN dbo.HOA_DON hd ON v.MaHD = hd.MaHD
            INNER JOIN dbo.SUAT_CHIEU sc ON v.MaSuat = sc.MaSuat
            WHERE v.MaVe = @MaVe AND hd.MaKH = @MaKH;

            IF @MaHD IS NULL
                RAISERROR(N'Không tìm thấy vé thuộc tài khoản của bạn.', 16, 1);

            IF @TrangThaiVe NOT IN (N'Đã thanh toán', N'Giữ chỗ tại quầy', N'Chờ hoàn tiền/Đổi suất')
                RAISERROR(N'Vé này đã in tại quầy hoặc đã hủy trước đó.', 16, 1);

            DECLARE @SoGioHoan INT = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS INT) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo = 'SO_GIO_HUY_VE_HOAN_TIEN'), 2);
            DECLARE @TyLeHoan DECIMAL(5,2) = ISNULL((SELECT TOP 1 TRY_CAST(GiaTri AS DECIMAL(5,2)) FROM dbo.THAM_SO_HE_THONG WHERE TenThamSo IN ('TY_LE_HOAN_TIEN_HUY_VE', 'TY_LE_HOAN_TIEN_PHAN_TRAM')), 80);

            DECLARE @ThoiDiemChieu DATETIME = DATEADD(SECOND, DATEDIFF(SECOND, '00:00:00', @GioBatDau), CAST(@NgayChieu AS DATETIME));
            DECLARE @SoPhutConLai INT = DATEDIFF(MINUTE, GETDATE(), @ThoiDiemChieu);
            DECLARE @TienHoan DECIMAL(10,2) = 0;
            DECLARE @TTVeMoi NVARCHAR(30);

            IF @TrangThaiVe = N'Chờ hoàn tiền/Đổi suất'
            BEGIN
                SET @TienHoan = ROUND(@GiaVeGoc * (1.0 - @PhanTramGiam / 100.0), 0);
                SET @TTVeMoi = N'Hủy - Hoàn 80%'; -- dùng miền giá trị CK14 cho vé đã hoàn
                UPDATE dbo.HOA_DON SET TrangThai = N'Đã hoàn tiền' WHERE MaHD = @MaHD;
            END
            ELSE IF @TrangThaiVe = N'Giữ chỗ tại quầy'
            BEGIN
                SET @TienHoan = 0;
                SET @TTVeMoi = N'Hủy - Phạt 100%';
            END
            ELSE IF @SoPhutConLai >= (@SoGioHoan * 60)
            BEGIN
                SET @TienHoan = ROUND(@GiaVeGoc * (1.0 - @PhanTramGiam / 100.0) * (@TyLeHoan / 100.0), 0);
                SET @TTVeMoi = N'Hủy - Hoàn 80%';
            END
            ELSE
            BEGIN
                SET @TienHoan = 0;
                SET @TTVeMoi = N'Hủy - Phạt 100%';
            END

            UPDATE dbo.VE_XEM_PHIM
            SET TrangThaiVe = @TTVeMoi,
                TienHoanTra = @TienHoan
            WHERE MaVe = @MaVe;

            -- Trả ghế về Trống
            UPDATE dbo.CHI_TIET_SUAT_GHE
            SET TrangThai = CASE WHEN TrangThai = N'Bảo trì' THEN N'Bảo trì' ELSE N'Trống' END,
                ThoiDiemGiuCho = NULL,
                HanGiuCho = NULL,
                MaTK_GiuCho = NULL
            WHERE MaSuat = @MaSuat AND MaGhe = @MaGhe;

            -- Nếu mọi vé trong hóa đơn đều đã hủy thì cập nhật trạng thái hóa đơn
            IF NOT EXISTS (
                SELECT 1 FROM dbo.VE_XEM_PHIM
                WHERE MaHD = @MaHD AND TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé', N'Chờ hoàn tiền/Đổi suất')
            )
            BEGIN
                UPDATE dbo.HOA_DON
                SET TrangThai = CASE WHEN @TienHoan > 0 THEN N'Đã hoàn tiền' ELSE N'Đã hủy' END
                WHERE MaHD = @MaHD;
            END

            COMMIT TRAN;
        END
        ELSE IF @HanhDong = 'DOI_SUAT'
        BEGIN
            BEGIN TRAN;
            IF NOT EXISTS (
                SELECT 1 FROM dbo.VE_XEM_PHIM v
                INNER JOIN dbo.HOA_DON hd ON v.MaHD = hd.MaHD
                WHERE v.MaVe = @MaVe AND hd.MaKH = @MaKH AND v.TrangThaiVe = N'Chờ hoàn tiền/Đổi suất'
            )
                RAISERROR(N'Chỉ các vé thuộc suất chiếu gặp sự cố mới được đổi suất trực tuyến.', 16, 1);

            IF NOT EXISTS (
                SELECT 1 FROM dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
                WHERE MaSuat = @MaSuatMoi AND MaGhe = @MaGheMoi AND TrangThai = N'Trống'
            )
                RAISERROR(N'Ghế mới chọn ở suất thay thế không còn trống.', 16, 1);

            UPDATE dbo.CHI_TIET_SUAT_GHE
            SET TrangThai = N'Đã bán', ThoiDiemGiuCho = NULL, HanGiuCho = NULL, MaTK_GiuCho = NULL
            WHERE MaSuat = @MaSuatMoi AND MaGhe = @MaGheMoi;

            UPDATE dbo.VE_XEM_PHIM
            SET MaSuat = @MaSuatMoi,
                MaGhe = @MaGheMoi,
                TrangThaiVe = N'Đã thanh toán',
                TienHoanTra = 0
            WHERE MaVe = @MaVe;

            UPDATE hd
            SET hd.TrangThai = N'Đã thanh toán'
            FROM dbo.HOA_DON hd
            INNER JOIN dbo.VE_XEM_PHIM v ON hd.MaHD = v.MaHD
            WHERE v.MaVe = @MaVe;
            COMMIT TRAN;
        END

        SELECT
            v.MaVe, v.MaHD, hd.NgayGioLap, hd.KenhBan, hd.HinhThucThanhToan, hd.PhanTramGiamGia,
            v.MaSuat, p.TenPhim, pc.TenPhong, pc.LoaiPhong, cr.TenCumRap,
            sc.NgayChieu, CONVERT(VARCHAR(5), sc.GioBatDau, 108) AS GioBatDau,
            v.MaGhe, v.GiaVeGoc, v.TrangThaiVe, v.TienHoanTra,
            DATEDIFF(
                MINUTE,
                GETDATE(),
                DATEADD(SECOND, DATEDIFF(SECOND, '00:00:00', sc.GioBatDau), CAST(sc.NgayChieu AS DATETIME))
            ) AS SoPhutTruocChieu
        FROM dbo.VE_XEM_PHIM v
        INNER JOIN dbo.HOA_DON hd ON v.MaHD = hd.MaHD
        INNER JOIN dbo.SUAT_CHIEU sc ON v.MaSuat = sc.MaSuat
        INNER JOIN dbo.PHIM p ON sc.MaPhim = p.MaPhim
        INNER JOIN dbo.PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
        INNER JOIN dbo.CUM_RAP cr ON pc.MaCumRap = cr.MaCumRap
        WHERE hd.MaKH = @MaKH
        ORDER BY hd.NgayGioLap DESC, v.MaVe ASC;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@Err, 16, 1);
    END CATCH
END;
GO

-- ============================================================================
-- 6. PHÂN HỆ BÁN VÉ, THU NGÂN TẠI QUẦY, DỊCH VỤ & SCHEDULER (BV01, TN01, DV01-02, SYS01-02)
-- [VÙNG PHỤ TRÁCH CỦA ĐỖ BÁ DANH LỘC (24122041): Task 20 / T-SP-08]
-- (sp_BV01_LapPhieuBanVeTaiQuay, sp_TN01_ThuNganXacNhanThanhToan, sp_DV01_KiemTraVeHienTai,
--  sp_DV02_BanDichVuTaiQuay, sp_SYS01_ThuHoiGheQuaHan, sp_SYS02_HuyHoaDonQuaHan)
-- ============================================================================

-- BV01: Lập hóa đơn giữ vé tại quầy, áp dụng ưu đãi theo hạng thẻ hội viên
CREATE OR ALTER PROCEDURE dbo.sp_BV01_LapPhieuBanVeTaiQuay
    @MaNV_BanVe        VARCHAR(10),
    @MaSuat            VARCHAR(10),
    @DanhSachGheJSON   NVARCHAR(MAX),
    @MaKH              VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaNV_BanVe IS NULL OR @MaSuat IS NULL OR COALESCE(ISJSON(@DanhSachGheJSON), 0) <> 1
        THROW 51200, 'Employee, showtime, and a valid seat JSON array are required.', 1;
    IF EXISTS (
        SELECT 1
        FROM OPENJSON(@DanhSachGheJSON)
        WHERE [type] <> 1 OR [value] IS NULL OR LEN([value]) = 0 OR LEN([value]) > 15
    )
        THROW 51201, 'Seat list must contain only non-empty seat codes of at most 15 characters.', 1;

    IF EXISTS (
        SELECT CAST([value] AS VARCHAR(15))
        FROM OPENJSON(@DanhSachGheJSON)
        GROUP BY CAST([value] AS VARCHAR(15))
        HAVING COUNT(*) > 1
    )
        THROW 51203, 'Seat list contains duplicate seat codes.', 1;

    DECLARE @Ghe TABLE (MaGhe VARCHAR(15) PRIMARY KEY, GiaVe DECIMAL(10, 2) NULL);
    INSERT INTO @Ghe (MaGhe)
    SELECT CAST([value] AS VARCHAR(15))
    FROM OPENJSON(@DanhSachGheJSON);

    IF NOT EXISTS (SELECT 1 FROM @Ghe)
        THROW 51202, 'At least one seat is required.', 1;

    DECLARE @Now DATETIME = GETDATE(), @MaCumRap VARCHAR(10),
            @MaCumRapNV VARCHAR(10), @ChucVu NVARCHAR(30), @MaTK VARCHAR(10),
            @NgayChieu DATE, @GioBatDau TIME(0),
            @LoaiThe NVARCHAR(30), @PhanTramGiam DECIMAL(5, 2) = 0,
            @ThoiDiemChieu DATETIME, @HanThanhToanPhut INT,
            @TongTienVe DECIMAL(12, 2), @TongThanhToan DECIMAL(12, 2),
            @NextHD BIGINT, @NextVE BIGINT, @NewMaHD VARCHAR(12);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaCumRap = pc.MaCumRap, @NgayChieu = sc.NgayChieu,
               @GioBatDau = sc.GioBatDau
        FROM dbo.SUAT_CHIEU sc WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
        WHERE sc.MaSuat = @MaSuat
          AND sc.TrangThaiSuatChieu IN (N'Sắp chiếu', N'Đã chuyển phòng');

        IF @MaCumRap IS NULL
            THROW 51204, 'Showtime was not found or is not available for sale.', 1;

        SELECT @MaCumRapNV = MaCumRap, @ChucVu = ChucVu
        FROM dbo.NHAN_VIEN WITH (HOLDLOCK)
        WHERE MaNV = @MaNV_BanVe;
        SELECT TOP (1) @MaTK = MaTK
        FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE MaNV = @MaNV_BanVe AND TrangThai = N'Hoạt động'
        ORDER BY MaTK;

        IF @MaCumRapNV IS NULL OR @ChucVu <> N'Bán vé'
            THROW 51205, 'Employee must be an active ticket-sales employee.', 1;
        IF @MaCumRapNV <> @MaCumRap
            THROW 51206, 'Ticket-sales employee and showtime must belong to the same cluster.', 1;

        IF @MaKH IS NOT NULL
        BEGIN
            SELECT @LoaiThe = LoaiThe
            FROM dbo.KHACH_HANG WITH (HOLDLOCK)
            WHERE MaKH = @MaKH;
            IF @LoaiThe IS NULL
                THROW 51207, 'Customer was not found.', 1;
        END

        SET @PhanTramGiam = CASE @LoaiThe
            WHEN N'VIP' THEN 20
            WHEN N'Học sinh/Sinh viên' THEN 10
            WHEN N'Thành viên' THEN 5
            ELSE 0
        END;

        SET @ThoiDiemChieu = DATEADD(
            SECOND,
            DATEDIFF(SECOND, '00:00:00', @GioBatDau),
            CAST(@NgayChieu AS DATETIME)
        );
        SET @HanThanhToanPhut = ISNULL((
            SELECT TOP (1) TRY_CONVERT(INT, GiaTri)
            FROM dbo.THAM_SO_HE_THONG
            WHERE TenThamSo = 'HAN_THANH_TOAN_TAI_QUAY'
        ), 15);
        IF @HanThanhToanPhut <= 0
            THROW 51208, 'Counter payment deadline setting must be positive.', 1;
        IF DATEDIFF(MINUTE, @Now, @ThoiDiemChieu) < @HanThanhToanPhut
            THROW 51209, 'Showtime is too close to create a counter reservation.', 1;

        DECLARE @MaGhe VARCHAR(15), @TrangThaiGhe NVARCHAR(30),
                @GiaVe DECIMAL(10, 2);
        DECLARE curGhe CURSOR LOCAL FAST_FORWARD FOR
            SELECT MaGhe FROM @Ghe ORDER BY MaGhe;
        OPEN curGhe;
        FETCH NEXT FROM curGhe INTO @MaGhe;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TrangThaiGhe = NULL;
            SET @GiaVe = NULL;

            SELECT @TrangThaiGhe = TrangThai, @GiaVe = GiaVe
            FROM dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
            WHERE MaSuat = @MaSuat AND MaGhe = @MaGhe;

            IF @TrangThaiGhe IS NULL
                THROW 51210, 'A requested seat does not exist for this showtime.', 1;
            IF @TrangThaiGhe <> N'Trống'
                THROW 51211, 'A requested seat is not available; run the expired-hold scheduler before reusing held seats.', 1;

            UPDATE @Ghe SET GiaVe = @GiaVe WHERE MaGhe = @MaGhe;
            FETCH NEXT FROM curGhe INTO @MaGhe;
        END
        CLOSE curGhe;
        DEALLOCATE curGhe;

        SELECT @TongTienVe = SUM(GiaVe) FROM @Ghe;
        SET @TongThanhToan = ROUND(@TongTienVe * (1.0 - @PhanTramGiam / 100.0), 0);

        SELECT @NextHD = ISNULL(MAX(TRY_CONVERT(BIGINT, SUBSTRING(MaHD, 3, 10))), 2611050) + 1
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD LIKE 'HD%';
        SELECT @NextVE = ISNULL(MAX(TRY_CONVERT(BIGINT, SUBSTRING(MaVe, 3, 10))), 2611100) + 1
        FROM dbo.VE_XEM_PHIM WITH (UPDLOCK, HOLDLOCK)
        WHERE MaVe LIKE 'VE%';

        IF @NextHD > 9999999999 OR @NextVE + (SELECT COUNT(*) FROM @Ghe) - 1 > 9999999999
            THROW 51212, 'Invoice or ticket number exceeds the supported identifier length.', 1;
        SET @NewMaHD = 'HD' + CONVERT(VARCHAR(10), @NextHD);

        INSERT INTO dbo.HOA_DON
            (MaHD, MaKH, MaNV_Lap, MaNV_ThuNgan, NgayGioLap, KenhBan,
             HinhThucThanhToan, TongTienVe, TongTienDichVu, PhanTramGiamGia,
             TongThanhToan, TrangThai)
        VALUES
            (@NewMaHD, @MaKH, @MaNV_BanVe, NULL, @Now, N'Tại quầy',
             N'Thanh toán tại quầy', @TongTienVe, 0, @PhanTramGiam,
             @TongThanhToan, N'Chờ thanh toán');

        UPDATE ctsg
        SET TrangThai = N'Đang giữ chỗ',
            ThoiDiemGiuCho = @Now,
            HanGiuCho = DATEADD(MINUTE, -@HanThanhToanPhut, @ThoiDiemChieu),
            MaTK_GiuCho = @MaTK
        FROM dbo.CHI_TIET_SUAT_GHE ctsg
        INNER JOIN @Ghe ghe ON ghe.MaGhe = ctsg.MaGhe
        WHERE ctsg.MaSuat = @MaSuat
          AND ctsg.TrangThai = N'Trống';

        IF @@ROWCOUNT <> (SELECT COUNT(*) FROM @Ghe)
            THROW 51213, 'A seat changed state while creating the counter invoice.', 1;

        INSERT INTO dbo.VE_XEM_PHIM
            (MaVe, MaHD, MaSuat, MaGhe, GiaVeGoc, TrangThaiVe, TienHoanTra, NgayGioInVe)
        SELECT
            'VE' + CONVERT(VARCHAR(10), @NextVE + ROW_NUMBER() OVER (ORDER BY ghe.MaGhe) - 1),
            @NewMaHD, @MaSuat, ghe.MaGhe, ghe.GiaVe,
            N'Giữ chỗ tại quầy', 0, NULL
        FROM @Ghe ghe;

        COMMIT TRANSACTION;

        SELECT MaHD, MaKH, MaNV_Lap, NgayGioLap, KenhBan, TongTienVe,
               PhanTramGiamGia, TongThanhToan, TrangThai
        FROM dbo.HOA_DON
        WHERE MaHD = @NewMaHD;

        SELECT MaVe, MaSuat, MaGhe, GiaVeGoc, TrangThaiVe
        FROM dbo.VE_XEM_PHIM
        WHERE MaHD = @NewMaHD
        ORDER BY MaGhe;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'curGhe') >= 0 CLOSE curGhe;
        IF CURSOR_STATUS('local', 'curGhe') > -3 DEALLOCATE curGhe;
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- TN01: Thu ngân xác nhận thanh toán, chuyển ghế sang đã bán và in vé
CREATE OR ALTER PROCEDURE dbo.sp_TN01_ThuNganXacNhanThanhToan
    @MaHD               VARCHAR(12),
    @MaNV_ThuNgan       VARCHAR(10),
    @HinhThucThanhToan  NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaHD IS NULL OR @MaNV_ThuNgan IS NULL OR @HinhThucThanhToan IS NULL
       OR @HinhThucThanhToan NOT IN (N'Tiền mặt', N'Quét QR', N'Thẻ', N'Ví điện tử')
        THROW 51220, 'Invoice, cashier, and a valid payment method are required.', 1;

    DECLARE @Now DATETIME = GETDATE(), @TrangThaiHD NVARCHAR(30),
            @KenhBan NVARCHAR(20), @MaKH VARCHAR(10), @TongThanhToan DECIMAL(12, 2),
            @MaCumRapNV VARCHAR(10), @ChucVu NVARCHAR(30), @SoVe INT,
            @MaSuat VARCHAR(10), @MaGhe VARCHAR(15), @TrangThaiGhe NVARCHAR(30),
            @HanGiuCho DATETIME;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @TrangThaiHD = TrangThai, @KenhBan = KenhBan,
               @MaKH = MaKH, @TongThanhToan = TongThanhToan
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD = @MaHD;

        IF @TrangThaiHD IS NULL
            THROW 51221, 'Invoice was not found.', 1;
        IF @TrangThaiHD <> N'Chờ thanh toán' OR @KenhBan <> N'Tại quầy'
            THROW 51222, 'Only an unpaid counter invoice can be confirmed by the cashier.', 1;

        SELECT @MaCumRapNV = MaCumRap, @ChucVu = ChucVu
        FROM dbo.NHAN_VIEN WITH (HOLDLOCK)
        WHERE MaNV = @MaNV_ThuNgan;
        IF @MaCumRapNV IS NULL OR @ChucVu <> N'Thu ngân'
            THROW 51223, 'Employee must be a cashier.', 1;

        SELECT @SoVe = COUNT(*)
        FROM dbo.VE_XEM_PHIM WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD = @MaHD AND TrangThaiVe = N'Giữ chỗ tại quầy';
        IF ISNULL(@SoVe, 0) = 0 OR EXISTS (
            SELECT 1
            FROM dbo.VE_XEM_PHIM WITH (HOLDLOCK)
            WHERE MaHD = @MaHD AND TrangThaiVe <> N'Giữ chỗ tại quầy'
        )
            THROW 51224, 'Invoice does not contain only counter-held tickets.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.VE_XEM_PHIM v WITH (HOLDLOCK)
            INNER JOIN dbo.SUAT_CHIEU sc ON sc.MaSuat = v.MaSuat
            INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
            WHERE v.MaHD = @MaHD
              AND (pc.MaCumRap <> @MaCumRapNV OR sc.TrangThaiSuatChieu NOT IN (N'Sắp chiếu', N'Đã chuyển phòng'))
        )
            THROW 51225, 'Cashier and all invoiced showtimes must belong to the same active cluster.', 1;

        DECLARE curVe CURSOR LOCAL FAST_FORWARD FOR
            SELECT MaSuat, MaGhe
            FROM dbo.VE_XEM_PHIM WITH (UPDLOCK, HOLDLOCK)
            WHERE MaHD = @MaHD
            ORDER BY MaSuat, MaGhe;
        OPEN curVe;
        FETCH NEXT FROM curVe INTO @MaSuat, @MaGhe;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @TrangThaiGhe = NULL;
            SET @HanGiuCho = NULL;
            SELECT @TrangThaiGhe = TrangThai, @HanGiuCho = HanGiuCho
            FROM dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
            WHERE MaSuat = @MaSuat AND MaGhe = @MaGhe;

            IF @TrangThaiGhe <> N'Đang giữ chỗ' OR @HanGiuCho IS NULL OR @HanGiuCho <= @Now
                THROW 51226, 'A ticket seat is no longer held or its counter payment deadline has expired.', 1;

            FETCH NEXT FROM curVe INTO @MaSuat, @MaGhe;
        END
        CLOSE curVe;
        DEALLOCATE curVe;

        UPDATE ctsg
        SET TrangThai = N'Đã bán',
            ThoiDiemGiuCho = NULL,
            HanGiuCho = NULL,
            MaTK_GiuCho = NULL
        FROM dbo.CHI_TIET_SUAT_GHE ctsg
        INNER JOIN dbo.VE_XEM_PHIM v ON v.MaSuat = ctsg.MaSuat AND v.MaGhe = ctsg.MaGhe
        WHERE v.MaHD = @MaHD AND v.TrangThaiVe = N'Giữ chỗ tại quầy';

        UPDATE dbo.VE_XEM_PHIM
        SET TrangThaiVe = N'Đã in vé',
            NgayGioInVe = @Now
        WHERE MaHD = @MaHD AND TrangThaiVe = N'Giữ chỗ tại quầy';

        UPDATE dbo.HOA_DON
        SET MaNV_ThuNgan = @MaNV_ThuNgan,
            HinhThucThanhToan = @HinhThucThanhToan,
            TrangThai = N'Đã thanh toán'
        WHERE MaHD = @MaHD AND TrangThai = N'Chờ thanh toán';

        IF @MaKH IS NOT NULL
            UPDATE dbo.KHACH_HANG
            SET DiemTichLuy = DiemTichLuy + CAST(@TongThanhToan / 10000 AS INT)
            WHERE MaKH = @MaKH;

        COMMIT TRANSACTION;

        SELECT MaHD, MaKH, MaNV_ThuNgan, HinhThucThanhToan,
               TongThanhToan, TrangThai
        FROM dbo.HOA_DON
        WHERE MaHD = @MaHD;

        SELECT MaVe, MaSuat, MaGhe, GiaVeGoc, TrangThaiVe, NgayGioInVe
        FROM dbo.VE_XEM_PHIM
        WHERE MaHD = @MaHD
        ORDER BY MaSuat, MaGhe;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'curVe') >= 0 CLOSE curVe;
        IF CURSOR_STATUS('local', 'curVe') > -3 DEALLOCATE curVe;
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- DV01: Kiểm tra vé dịch vụ còn hiệu lực trong ngày hiện tại (RB_08)
CREATE OR ALTER PROCEDURE dbo.sp_DV01_KiemTraVeHienTai
    @MaVe VARCHAR(12)
AS
BEGIN
    SET NOCOUNT ON;

    IF @MaVe IS NULL
        THROW 51230, 'MaVe is required.', 1;

    DECLARE @MaHD VARCHAR(12), @TrangThaiVe NVARCHAR(30),
            @TrangThaiHD NVARCHAR(30), @NgayChieu DATE;
    SELECT @MaHD = v.MaHD, @TrangThaiVe = v.TrangThaiVe,
           @TrangThaiHD = hd.TrangThai, @NgayChieu = sc.NgayChieu
    FROM dbo.VE_XEM_PHIM v
    INNER JOIN dbo.HOA_DON hd ON hd.MaHD = v.MaHD
    INNER JOIN dbo.SUAT_CHIEU sc ON sc.MaSuat = v.MaSuat
    WHERE v.MaVe = @MaVe;

    IF @MaHD IS NULL
        THROW 51234, 'Ticket was not found.', 1;
    IF @TrangThaiVe NOT IN (N'Đã thanh toán', N'Đã in vé')
       OR @TrangThaiHD <> N'Đã thanh toán'
       OR @NgayChieu <> CONVERT(DATE, GETDATE())
        THROW 51235, 'RB_08: Service sales require a paid ticket for a showtime on the current date.', 1;

    SELECT v.MaVe, v.MaHD, v.MaSuat, v.MaGhe, v.TrangThaiVe,
           hd.TrangThai AS TrangThaiHoaDon, sc.NgayChieu, pc.MaCumRap
    FROM dbo.VE_XEM_PHIM v
    INNER JOIN dbo.HOA_DON hd ON hd.MaHD = v.MaHD
    INNER JOIN dbo.SUAT_CHIEU sc ON sc.MaSuat = v.MaSuat
    INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
    WHERE v.MaVe = @MaVe;
END;
GO

-- DV02: Bán dịch vụ cho vé trong ngày, trừ kho và cộng dồn hóa đơn (RB_07, RB_08)
CREATE OR ALTER PROCEDURE dbo.sp_DV02_BanDichVuTaiQuay
    @MaNV_PhucVu   VARCHAR(10),
    @MaVe          VARCHAR(12),
    @DichVuJSON    NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaNV_PhucVu IS NULL OR @MaVe IS NULL OR COALESCE(ISJSON(@DichVuJSON), 0) <> 1
        THROW 51230, 'Service employee, ticket, and a valid service JSON array are required.', 1;
    IF EXISTS (
        SELECT 1
        FROM OPENJSON(@DichVuJSON) AS item
        WHERE item.[type] <> 5
           OR JSON_VALUE(item.[value], '$.MaDV') IS NULL
           OR LEN(JSON_VALUE(item.[value], '$.MaDV')) > 10
           OR TRY_CONVERT(INT, JSON_VALUE(item.[value], '$.SoLuong')) IS NULL
           OR TRY_CONVERT(INT, JSON_VALUE(item.[value], '$.SoLuong')) <= 0
    )
        THROW 51231, 'Each service item must provide a service code and a positive integer quantity.', 1;

    DECLARE @DongJSON TABLE (MaDV VARCHAR(10) NOT NULL, SoLuong INT NOT NULL);
    INSERT INTO @DongJSON (MaDV, SoLuong)
    SELECT CAST(JSON_VALUE(item.[value], '$.MaDV') AS VARCHAR(10)),
           TRY_CONVERT(INT, JSON_VALUE(item.[value], '$.SoLuong'))
    FROM OPENJSON(@DichVuJSON) AS item;

    IF NOT EXISTS (SELECT 1 FROM @DongJSON)
        THROW 51232, 'At least one service item is required.', 1;
    IF EXISTS (
        SELECT MaDV
        FROM @DongJSON
        GROUP BY MaDV
        HAVING SUM(CONVERT(BIGINT, SoLuong)) > 2147483647
    )
        THROW 51233, 'Combined service quantity exceeds the supported range.', 1;

    DECLARE @DVDat TABLE (
        MaDV VARCHAR(10) PRIMARY KEY,
        SoLuong INT NOT NULL,
        DonGia DECIMAL(10, 2) NULL
    );
    INSERT INTO @DVDat (MaDV, SoLuong)
    SELECT MaDV, SUM(SoLuong)
    FROM @DongJSON
    GROUP BY MaDV;

    DECLARE @Now DATETIME = GETDATE(), @MaHD VARCHAR(12),
            @MaCumRap VARCHAR(10), @MaCumRapNV VARCHAR(10),
            @TrangThaiVe NVARCHAR(30), @TrangThaiHD NVARCHAR(30),
            @NgayChieu DATE, @ChucVu NVARCHAR(30),
            @MaDV VARCHAR(10), @SoLuong INT, @Ton INT,
            @GiaDV DECIMAL(10, 2), @TrangThaiDV NVARCHAR(20),
            @TongTienBan DECIMAL(18, 2);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaHD = MaHD
        FROM dbo.VE_XEM_PHIM
        WHERE MaVe = @MaVe;
        IF @MaHD IS NULL
            THROW 51234, 'Ticket was not found.', 1;

        SELECT @TrangThaiHD = TrangThai
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD = @MaHD;
        SELECT @MaCumRap = pc.MaCumRap,
               @TrangThaiVe = v.TrangThaiVe, @NgayChieu = sc.NgayChieu
        FROM dbo.VE_XEM_PHIM v WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.SUAT_CHIEU sc WITH (HOLDLOCK) ON sc.MaSuat = v.MaSuat
        INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
        WHERE v.MaVe = @MaVe AND v.MaHD = @MaHD;
        IF @TrangThaiVe NOT IN (N'Đã thanh toán', N'Đã in vé')
           OR @TrangThaiHD <> N'Đã thanh toán'
           OR @NgayChieu <> CONVERT(DATE, @Now)
            THROW 51235, 'RB_08: Service sales require a paid ticket for a showtime on the current date.', 1;

        SELECT @MaCumRapNV = MaCumRap, @ChucVu = ChucVu
        FROM dbo.NHAN_VIEN WITH (HOLDLOCK)
        WHERE MaNV = @MaNV_PhucVu;
        IF @MaCumRapNV IS NULL OR @ChucVu <> N'Dịch vụ'
            THROW 51236, 'Employee must belong to the service department.', 1;
        IF @MaCumRapNV <> @MaCumRap
            THROW 51237, 'Service employee and ticket showtime must belong to the same cluster.', 1;

        DECLARE curDV CURSOR LOCAL FAST_FORWARD FOR
            SELECT MaDV, SoLuong FROM @DVDat ORDER BY MaDV;
        OPEN curDV;
        FETCH NEXT FROM curDV INTO @MaDV, @SoLuong;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Ton = NULL;
            SET @GiaDV = NULL;
            SET @TrangThaiDV = NULL;

            SELECT @Ton = SoLuongTon
            FROM dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, ROWLOCK)
            WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV;
            SELECT @GiaDV = DonGia, @TrangThaiDV = TrangThai
            FROM dbo.DICH_VU WITH (HOLDLOCK)
            WHERE MaDV = @MaDV;

            IF @GiaDV IS NULL OR @TrangThaiDV <> N'Đang bán'
                THROW 51238, 'Service does not exist or is not available for sale.', 1;
            IF @Ton IS NULL OR @Ton < @SoLuong
                THROW 51239, 'RB_07: Insufficient inventory for the requested service.', 1;

            UPDATE dbo.TON_KHO_CUM_RAP
            SET SoLuongTon = SoLuongTon - @SoLuong,
                NgayCapNhat = @Now
            WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV;

            UPDATE @DVDat SET DonGia = @GiaDV WHERE MaDV = @MaDV;
            FETCH NEXT FROM curDV INTO @MaDV, @SoLuong;
        END
        CLOSE curDV;
        DEALLOCATE curDV;

        SELECT @TongTienBan = SUM(CONVERT(DECIMAL(18, 2), SoLuong) * DonGia)
        FROM @DVDat;

        IF EXISTS (
            SELECT 1
            FROM @DVDat dv
            INNER JOIN dbo.CHI_TIET_HOA_DON_DV c WITH (UPDLOCK, HOLDLOCK)
                ON c.MaHD = @MaHD AND c.MaDV = dv.MaDV
            WHERE c.MaNV_PhucVu IS NULL OR c.MaNV_PhucVu <> @MaNV_PhucVu
        )
            THROW 51240, 'An existing service line on this invoice is assigned to another employee; it cannot be merged without losing commission attribution.', 1;

        UPDATE c
        SET SoLuong = c.SoLuong + dv.SoLuong,
            DonGia = dv.DonGia,
            ThanhTien = c.ThanhTien + (dv.SoLuong * dv.DonGia)
        FROM dbo.CHI_TIET_HOA_DON_DV c
        INNER JOIN @DVDat dv ON dv.MaDV = c.MaDV
        WHERE c.MaHD = @MaHD;

        INSERT INTO dbo.CHI_TIET_HOA_DON_DV
            (MaHD, MaDV, MaNV_PhucVu, SoLuong, DonGia, ThanhTien)
        SELECT @MaHD, dv.MaDV, @MaNV_PhucVu, dv.SoLuong, dv.DonGia,
               dv.SoLuong * dv.DonGia
        FROM @DVDat dv
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.CHI_TIET_HOA_DON_DV c WITH (HOLDLOCK)
            WHERE c.MaHD = @MaHD AND c.MaDV = dv.MaDV
        );

        UPDATE dbo.HOA_DON
        SET TongTienDichVu = TongTienDichVu + @TongTienBan,
            TongThanhToan = ROUND(
                TongTienVe * (1.0 - PhanTramGiamGia / 100.0)
                + TongTienDichVu + @TongTienBan,
                0
            )
        WHERE MaHD = @MaHD AND TrangThai = N'Đã thanh toán';

        IF @@ROWCOUNT = 0
            THROW 51241, 'Invoice is no longer paid; service sale was cancelled.', 1;

        COMMIT TRANSACTION;

        SELECT MaHD, TongTienVe, TongTienDichVu, PhanTramGiamGia,
               TongThanhToan, TrangThai
        FROM dbo.HOA_DON
        WHERE MaHD = @MaHD;

        SELECT MaDV, SoLuong, DonGia, ThanhTien
        FROM dbo.CHI_TIET_HOA_DON_DV
        WHERE MaHD = @MaHD
        ORDER BY MaDV;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'curDV') >= 0 CLOSE curDV;
        IF CURSOR_STATUS('local', 'curDV') > -3 DEALLOCATE curDV;
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- SYS02: Hủy hóa đơn giữ chỗ quầy hết hạn và hoàn lại dịch vụ vào tồn kho
CREATE OR ALTER PROCEDURE dbo.sp_SYS02_HuyHoaDonQuaHan
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Now DATETIME = GETDATE(), @LockResult INT,
            @SoVeHuy INT = 0,
            @SoHoaDonHuy INT = 0, @SoLuongHoanKho BIGINT = 0;
    DECLARE @HoaDonChoThanhToan TABLE (MaHD VARCHAR(12) PRIMARY KEY);
    DECLARE @VeChoThanhToan TABLE (
        MaHD VARCHAR(12) NOT NULL,
        MaSuat VARCHAR(10) NOT NULL,
        MaGhe VARCHAR(15) NOT NULL,
        MaCumRap VARCHAR(10) NOT NULL,
        PRIMARY KEY (MaHD, MaSuat, MaGhe)
    );
    DECLARE @HoaDonHetHan TABLE (MaHD VARCHAR(12) PRIMARY KEY, MaCumRap VARCHAR(10) NOT NULL);
    DECLARE @TonHoan TABLE (
        MaCumRap VARCHAR(10) NOT NULL,
        MaDV VARCHAR(10) NOT NULL,
        SoLuong BIGINT NOT NULL,
        PRIMARY KEY (MaCumRap, MaDV)
    );

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @LockResult = sys.sp_getapplock
            @Resource = N'CineMax:ExpiredSeatScheduler',
            @LockMode = N'Exclusive',
            @LockOwner = N'Transaction',
            @LockTimeout = 10000;
        IF @LockResult < 0
            THROW 51250, 'Could not acquire the expired-seat scheduler lock.', 1;

        INSERT INTO @HoaDonChoThanhToan (MaHD)
        SELECT MaHD
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE TrangThai = N'Chờ thanh toán';

        INSERT INTO @VeChoThanhToan (MaHD, MaSuat, MaGhe, MaCumRap)
        SELECT v.MaHD, v.MaSuat, v.MaGhe, pc.MaCumRap
        FROM @HoaDonChoThanhToan hd
        INNER JOIN dbo.VE_XEM_PHIM v WITH (UPDLOCK, HOLDLOCK) ON v.MaHD = hd.MaHD
        INNER JOIN dbo.SUAT_CHIEU sc ON sc.MaSuat = v.MaSuat
        INNER JOIN dbo.PHONG_CHIEU pc ON pc.MaPhong = sc.MaPhong
        WHERE v.TrangThaiVe = N'Giữ chỗ tại quầy';

        INSERT INTO @HoaDonHetHan (MaHD, MaCumRap)
        SELECT v.MaHD, MIN(v.MaCumRap)
        FROM @VeChoThanhToan v
        INNER JOIN dbo.CHI_TIET_SUAT_GHE ctsg WITH (UPDLOCK, ROWLOCK)
            ON ctsg.MaSuat = v.MaSuat AND ctsg.MaGhe = v.MaGhe
        WHERE ctsg.TrangThai <> N'Đang giữ chỗ'
           OR ctsg.HanGiuCho <= @Now
        GROUP BY v.MaHD;

        INSERT INTO @TonHoan (MaCumRap, MaDV, SoLuong)
        SELECT hd.MaCumRap, ct.MaDV, SUM(CONVERT(BIGINT, ct.SoLuong))
        FROM @HoaDonHetHan hd
        INNER JOIN dbo.CHI_TIET_HOA_DON_DV ct WITH (UPDLOCK, HOLDLOCK)
            ON ct.MaHD = hd.MaHD
        GROUP BY hd.MaCumRap, ct.MaDV;

        DECLARE @MaCumRap VARCHAR(10), @MaDV VARCHAR(10), @SoLuong BIGINT;
        DECLARE curHoanKho CURSOR LOCAL FAST_FORWARD FOR
            SELECT MaCumRap, MaDV, SoLuong
            FROM @TonHoan
            ORDER BY MaCumRap, MaDV;
        OPEN curHoanKho;
        FETCH NEXT FROM curHoanKho INTO @MaCumRap, @MaDV, @SoLuong;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @SoLuong > 2147483647
                THROW 51251, 'Restocked quantity exceeds the supported inventory range.', 1;

            UPDATE dbo.TON_KHO_CUM_RAP WITH (UPDLOCK, ROWLOCK)
            SET SoLuongTon = SoLuongTon + CONVERT(INT, @SoLuong),
                NgayCapNhat = @Now
            WHERE MaCumRap = @MaCumRap AND MaDV = @MaDV;
            IF @@ROWCOUNT = 0
                THROW 51252, 'Inventory row for an expired invoice was not found.', 1;

            SET @SoLuongHoanKho += @SoLuong;
            FETCH NEXT FROM curHoanKho INTO @MaCumRap, @MaDV, @SoLuong;
        END
        CLOSE curHoanKho;
        DEALLOCATE curHoanKho;

        UPDATE dbo.VE_XEM_PHIM
        SET TrangThaiVe = N'Hủy - Phạt 100%'
        WHERE MaHD IN (SELECT MaHD FROM @HoaDonHetHan)
          AND TrangThaiVe = N'Giữ chỗ tại quầy';
        SET @SoVeHuy = @@ROWCOUNT;

        UPDATE dbo.HOA_DON
        SET TrangThai = N'Đã hủy'
        WHERE MaHD IN (SELECT MaHD FROM @HoaDonHetHan)
          AND TrangThai = N'Chờ thanh toán';
        SET @SoHoaDonHuy = @@ROWCOUNT;

        COMMIT TRANSACTION;

        SELECT @Now AS ThoiDiemChay,
               @SoVeHuy AS SoVeHuy,
               @SoHoaDonHuy AS SoHoaDonHuy,
               @SoLuongHoanKho AS SoLuongHoanKho;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'curHoanKho') >= 0 CLOSE curHoanKho;
        IF CURSOR_STATUS('local', 'curHoanKho') > -3 DEALLOCATE curHoanKho;
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- SYS01: Thu hồi ghế giữ chỗ đã hết hạn hoặc thuộc hóa đơn đã bị hủy
CREATE OR ALTER PROCEDURE dbo.sp_SYS01_ThuHoiGheQuaHan
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Now DATETIME = GETDATE(), @LockResult INT, @SoGheThuHoi INT = 0;
    DECLARE @GheHoaDonHuy TABLE (MaSuat VARCHAR(10), MaGhe VARCHAR(15), PRIMARY KEY (MaSuat, MaGhe));

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @LockResult = sys.sp_getapplock
            @Resource = N'CineMax:ExpiredSeatScheduler',
            @LockMode = N'Exclusive',
            @LockOwner = N'Transaction',
            @LockTimeout = 10000;
        IF @LockResult < 0
            THROW 51250, 'Could not acquire the expired-seat scheduler lock.', 1;

        INSERT INTO @GheHoaDonHuy (MaSuat, MaGhe)
        SELECT v.MaSuat, v.MaGhe
        FROM dbo.HOA_DON hd WITH (HOLDLOCK)
        INNER JOIN dbo.VE_XEM_PHIM v WITH (HOLDLOCK) ON v.MaHD = hd.MaHD
        WHERE hd.TrangThai = N'Đã hủy'
          AND v.TrangThaiVe = N'Hủy - Phạt 100%';

        UPDATE dbo.CHI_TIET_SUAT_GHE WITH (UPDLOCK, ROWLOCK)
        SET TrangThai = N'Trống',
            ThoiDiemGiuCho = NULL,
            HanGiuCho = NULL,
            MaTK_GiuCho = NULL
        WHERE TrangThai = N'Đang giữ chỗ'
          AND HanGiuCho <= @Now;
        SET @SoGheThuHoi = @@ROWCOUNT;

        UPDATE ctsg WITH (UPDLOCK, ROWLOCK)
        SET TrangThai = N'Trống',
            ThoiDiemGiuCho = NULL,
            HanGiuCho = NULL,
            MaTK_GiuCho = NULL
        FROM dbo.CHI_TIET_SUAT_GHE ctsg
        INNER JOIN @GheHoaDonHuy gh
            ON gh.MaSuat = ctsg.MaSuat AND gh.MaGhe = ctsg.MaGhe
        WHERE ctsg.TrangThai = N'Đang giữ chỗ';
        SET @SoGheThuHoi += @@ROWCOUNT;

        COMMIT TRANSACTION;

        SELECT @Now AS ThoiDiemChay, @SoGheThuHoi AS SoGheThuHoi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
