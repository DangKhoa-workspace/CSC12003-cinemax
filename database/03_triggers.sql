-- ============================================================================
-- ĐỒ ÁN THỰC HÀNH CSC12003 - HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU
-- File 03: Triggers Toàn vẹn Nghiệp vụ Liên quan hệ (RB_05, RB_12, RB_09)
-- Task 10 [T-DB-05] - Người làm: Hoàng Lê Đăng Khoa (24120343)
-- ============================================================================

USE CineMaxDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1. RB_05: Khi Nhân viên Kỹ thuật đánh dấu ghế vật lý sang 'Bảo trì' (hoặc khôi phục 'Hoạt động'),
-- tự động khóa/mở ghế đó trên sơ đồ CHI_TIET_SUAT_GHE của tất cả các suất chiếu tương lai (Sắp chiếu).
CREATE OR ALTER TRIGGER dbo.TRG_RB05_CapNhatBaoTriGhe
ON dbo.GHE
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(TrangThaiGhe) RETURN;

    -- Khóa ghế sang 'Bảo trì' cho mọi suất chiếu 'Sắp chiếu' nếu ghế chưa bán
    UPDATE ctsg
    SET ctsg.TrangThai = N'Bảo trì',
        ctsg.ThoiDiemGiuCho = NULL,
        ctsg.HanGiuCho = NULL,
        ctsg.MaTK_GiuCho = NULL
    FROM dbo.CHI_TIET_SUAT_GHE ctsg
    INNER JOIN inserted i ON ctsg.MaGhe = i.MaGhe
    INNER JOIN dbo.SUAT_CHIEU sc ON ctsg.MaSuat = sc.MaSuat
    WHERE i.TrangThaiGhe = N'Bảo trì'
      AND sc.TrangThaiSuatChieu = N'Sắp chiếu'
      AND ctsg.TrangThai IN (N'Trống', N'Đang giữ chỗ');

    -- Mở lại ghế về 'Trống' khi Kỹ thuật sửa xong chuyển ghế về 'Hoạt động'
    UPDATE ctsg
    SET ctsg.TrangThai = N'Trống',
        ctsg.ThoiDiemGiuCho = NULL,
        ctsg.HanGiuCho = NULL,
        ctsg.MaTK_GiuCho = NULL
    FROM dbo.CHI_TIET_SUAT_GHE ctsg
    INNER JOIN inserted i ON ctsg.MaGhe = i.MaGhe
    INNER JOIN deleted d ON i.MaGhe = d.MaGhe
    INNER JOIN dbo.SUAT_CHIEU sc ON ctsg.MaSuat = sc.MaSuat
    WHERE d.TrangThaiGhe = N'Bảo trì'
      AND i.TrangThaiGhe = N'Hoạt động'
      AND sc.TrangThaiSuatChieu = N'Sắp chiếu'
      AND ctsg.TrangThai = N'Bảo trì';
END;
GO

-- 2. RB_12: Không được phân ca làm việc cho nhân viên vào ngày đã có đơn nghỉ phép 'Đã duyệt'
CREATE OR ALTER TRIGGER dbo.TRG_RB12_KiemTraPhanCaNghiPhep
ON dbo.PHAN_CA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.DON_NGHI_PHEP dnp
            ON i.MaNV = dnp.MaNV_XinNghi
        WHERE i.TrangThai <> N'Nghỉ phép'
          AND dnp.TrangThaiDuyet = N'Đã duyệt'
          AND i.NgayLamViec BETWEEN dnp.NgayBatDau AND dnp.NgayKetThuc
    )
    BEGIN
        RAISERROR(N'Vi phạm RB_12: Nhân viên đã có đơn xin nghỉ phép được duyệt trong ngày phân ca này.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- 3. RB_09: Nhân viên ghi nhận hưởng 1% hoa hồng trên CHI_TIET_HOA_DON_DV phải có ChucVu = 'Dịch vụ'
CREATE OR ALTER TRIGGER dbo.TRG_RB09_KiemTraNhanVienDichVu
ON dbo.CHI_TIET_HOA_DON_DV
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.NHAN_VIEN nv ON i.MaNV_PhucVu = nv.MaNV
        WHERE i.MaNV_PhucVu IS NOT NULL
          AND nv.ChucVu <> N'Dịch vụ'
    )
    BEGIN
        RAISERROR(N'Vi phạm RB_09: Nhân viên phục vụ hưởng hoa hồng dịch vụ phải thuộc bộ phận Dịch vụ.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
