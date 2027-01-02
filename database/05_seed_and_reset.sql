-- ============================================================================
-- File 05: Dữ liệu Mẫu Chuẩn hóa cho 20 Bảng & Thủ tục sp_ResetDemoData
-- ============================================================================

USE CineMaxDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ResetDemoData
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @HomNay DATE = CAST(GETDATE() AS DATE);
    DECLARE @NgayMai DATE = DATEADD(DAY, 1, @HomNay);
    DECLARE @HomQua DATE = DATEADD(DAY, -1, @HomNay);

    BEGIN TRY
        BEGIN TRANSACTION;

    -- Xóa dữ liệu theo đúng thứ tự phụ thuộc khóa ngoại
    DELETE FROM dbo.CHI_TIET_HOA_DON_DV;
    DELETE FROM dbo.VE_XEM_PHIM;
    DELETE FROM dbo.HOA_DON;
    DELETE FROM dbo.CHI_TIET_SUAT_GHE;
    DELETE FROM dbo.SUAT_CHIEU;
    DELETE FROM dbo.LICH_SU_BAO_TRI_PHONG;
    DELETE FROM dbo.PHAN_CA;
    DELETE FROM dbo.DON_NGHI_PHEP;
    DELETE FROM dbo.TON_KHO_CUM_RAP;
    DELETE FROM dbo.CHI_TIET_COMBO;
    DELETE FROM dbo.DICH_VU;
    DELETE FROM dbo.TAI_KHOAN;
    DELETE FROM dbo.NHAN_VIEN;
    DELETE FROM dbo.KHACH_HANG;
    DELETE FROM dbo.BANG_GIA_CHUAN;
    DELETE FROM dbo.PHIM;
    DELETE FROM dbo.GHE;
    DELETE FROM dbo.PHONG_CHIEU;
    DELETE FROM dbo.CUM_RAP;
    DELETE FROM dbo.THAM_SO_HE_THONG;

    -- 1. THAM_SO_HE_THONG
    INSERT INTO dbo.THAM_SO_HE_THONG (TenThamSo, GiaTri, DonVi, MoTa) VALUES
        ('THOI_GIAN_GIU_GHE_ONLINE', '10', N'Phút', N'Thời gian khóa giữ ghế tạm thời khi đặt vé trực tuyến'),
        ('HAN_THANH_TOAN_TAI_QUAY', '15', N'Phút', N'Thời hạn phải thanh toán trước giờ chiếu đối với vé giữ chỗ tại quầy'),
        ('SO_VE_TOI_DA_MOI_NGAY', '6', N'Vé/ngày', N'Hạn mức số vé đặt trực tuyến tối đa mỗi ngày trên một tài khoản'),
        ('THOI_GIAN_DAT_TRUOC_TOI_THIEU', '15', N'Phút', N'Thời gian tối thiểu phải đặt vé online trước giờ bắt đầu chiếu'),
        ('TY_LE_HOA_HONG_DICH_VU', '1', N'%', N'Tỷ lệ hoa hồng cuối tháng tính trên doanh số cho nhân viên dịch vụ'),
        ('TY_LE_HOAN_TIEN_HUY_VE', '80', N'%', N'Tỷ lệ hoàn tiền khi khách hủy vé trước giờ chiếu từ 2 giờ trở lên'),
        ('SO_GIO_HUY_VE_HOAN_TIEN', '2', N'Giờ', N'Mốc số giờ trước suất chiếu để được hoàn 80% tiền vé');

    -- 2. CUM_RAP (4 thành phố lớn)
    INSERT INTO dbo.CUM_RAP (MaCumRap, TenCumRap, DiaChi, ThanhPho) VALUES
        ('CR01', N'CineMax Bà Triệu', N'191 Bà Triệu, Quận Hai Bà Trưng, Hà Nội', N'Hà Nội'),
        ('CR02', N'CineMax Nguyễn Văn Cừ', N'227 Nguyễn Văn Cừ, Phường 4, Quận 5, TP.HCM', N'TP.HCM'),
        ('CR03', N'CineMax Cầu Rồng', N'36 Bạch Đằng, Quận Hải Châu, Đà Nẵng', N'Đà Nẵng'),
        ('CR04', N'CineMax Ninh Kiều', N'209 Đường 30/4, Quận Ninh Kiều, Cần Thơ', N'Cần Thơ');

    -- 3. PHONG_CHIEU
    INSERT INTO dbo.PHONG_CHIEU (MaPhong, MaCumRap, TenPhong, LoaiPhong, TongSoGhe, TrangThai) VALUES
        ('P01', 'CR02', N'Phòng 01 (2D)', N'2D Standard', 40, N'Sẵn sàng'),
        ('P02', 'CR02', N'Phòng 02 (3D)', N'3D', 40, N'Sẵn sàng'),
        ('P03', 'CR02', N'IMAX 01', N'IMAX', 40, N'Sẵn sàng'),
        ('P04', 'CR02', N'ScreenX 01', N'ScreenX', 40, N'Sẵn sàng'),
        ('P05', 'CR02', N'Phòng 05 Dự phòng (3D)', N'3D', 40, N'Sẵn sàng'),
        ('P06', 'CR01', N'Phòng HN-IMAX', N'IMAX', 24, N'Sẵn sàng'),
        ('P07', 'CR03', N'Phòng DN-01', N'2D Standard', 24, N'Sẵn sàng'),
        ('P08', 'CR04', N'Phòng CT-01', N'3D', 24, N'Sẵn sàng');

    -- 4. GHE: Sinh sơ đồ ghế A01..E08 (40 ghế) cho P01..P05 và A01..C08 (24 ghế) cho P06..P08
    ;WITH Rooms AS (
        SELECT MaPhong, TongSoGhe FROM dbo.PHONG_CHIEU
    ),
    Rows5 AS (
        SELECT 'A' AS Hang, 1 AS RowNum, N'Thường' AS Loai UNION ALL
        SELECT 'B', 2, N'Thường' UNION ALL
        SELECT 'C', 3, N'VIP' UNION ALL
        SELECT 'D', 4, N'VIP' UNION ALL
        SELECT 'E', 5, N'Đôi'
    ),
    Cols8 AS (
        SELECT 1 AS Col UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL
        SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    )
    INSERT INTO dbo.GHE (MaGhe, MaPhong, HangGhe, SoThuTu, LoaiGhe, TrangThaiGhe)
    SELECT
        r.MaPhong + '_' + rw.Hang + RIGHT('0' + CAST(c.Col AS VARCHAR(2)), 2),
        r.MaPhong,
        rw.Hang,
        c.Col,
        rw.Loai,
        CASE WHEN r.MaPhong = 'P02' AND rw.Hang = 'B' AND c.Col = 5 THEN N'Bảo trì' ELSE N'Hoạt động' END
    FROM Rooms r
    CROSS JOIN Rows5 rw
    CROSS JOIN Cols8 c
    WHERE (r.TongSoGhe = 40) OR (r.TongSoGhe = 24 AND rw.RowNum <= 3);

    -- 5. PHIM
    INSERT INTO dbo.PHIM (MaPhim, TenPhim, TheLoai, ThoiLuong, DaoDien, NgayKhoiChieu, GioiHanTuoi) VALUES
        ('MV01', N'Mai', N'Tâm lý, Tình cảm', 131, N'Trấn Thành', DATEADD(DAY, -20, @HomNay), 'T18'),
        ('MV02', N'Lật Mặt 8: Vòng Tay Nắng', N'Gia đình, Hành động', 138, N'Lý Hải', DATEADD(DAY, -10, @HomNay), 'T13'),
        ('MV03', N'Dune: Phần Hai', N'Khoa học viễn tưởng', 166, N'Denis Villeneuve', DATEADD(DAY, -15, @HomNay), 'T13'),
        ('MV04', N'Conan Movie 27: Ngôi Sao 5 Cánh', N'Hoạt hình, Trinh thám', 110, N'Chika Nagaoka', DATEADD(DAY, -7, @HomNay), 'K'),
        ('MV05', N'Venom: Kèo Cuối', N'Hành động, Viễn tưởng', 109, N'Kelly Marcel', DATEADD(DAY, -5, @HomNay), 'T13'),
        ('MV06', N'Inside Out 2: Những Mảnh Ghép Cảm Xúc', N'Hoạt hình, Gia đình', 96, N'Kelsey Mann', DATEADD(DAY, -12, @HomNay), 'P');

    -- 6. BANG_GIA_CHUAN: Sinh đầy đủ 72 tổ hợp (4 Loại phòng x 2 Khung giờ x 3 Loại ngày x 3 Loại ghế)
    ;WITH LP AS (
        SELECT N'2D Standard' AS LoaiPhong, 80000 AS BasePrice UNION ALL
        SELECT N'3D', 105000 UNION ALL
        SELECT N'IMAX', 145000 UNION ALL
        SELECT N'ScreenX', 155000
    ),
    KG AS (
        SELECT N'Suất sớm' AS KhungGio, 0 AS AddTime UNION ALL
        SELECT N'Suất tối', 15000
    ),
    LN AS (
        SELECT N'Ngày thường' AS LoaiNgay, 0 AS AddDay UNION ALL
        SELECT N'Cuối tuần', 15000 UNION ALL
        SELECT N'Lễ', 25000
    ),
    LG AS (
        SELECT N'Thường' AS LoaiGhe, 0 AS AddSeat UNION ALL
        SELECT N'VIP', 10000 UNION ALL
        SELECT N'Đôi', 35000
    ),
    AllPrices AS (
        SELECT
            ROW_NUMBER() OVER (ORDER BY LP.BasePrice, KG.AddTime, LN.AddDay, LG.AddSeat) AS RN,
            LP.LoaiPhong, KG.KhungGio, LN.LoaiNgay, LG.LoaiGhe,
            CAST(LP.BasePrice + KG.AddTime + LN.AddDay + LG.AddSeat AS DECIMAL(10,2)) AS GiaVe
        FROM LP CROSS JOIN KG CROSS JOIN LN CROSS JOIN LG
    )
    INSERT INTO dbo.BANG_GIA_CHUAN (MaGia, LoaiPhong, KhungGio, LoaiNgay, LoaiGhe, GiaVe)
    SELECT 'BG' + RIGHT('00' + CAST(RN AS VARCHAR(3)), 2), LoaiPhong, KhungGio, LoaiNgay, LoaiGhe, GiaVe
    FROM AllPrices;

    -- 7. NHAN_VIEN
    INSERT INTO dbo.NHAN_VIEN (MaNV, MaCumRap, HoTen, NgaySinh, GioiTinh, CCCD, DiaChi, SoDienThoai, ChucVu, LuongCoBan) VALUES
        ('NV01', 'CR02', N'Trần Quản Trị', '1992-04-12', N'Nam', '079092001101', N'Quận 1, TP.HCM', '0901000001', N'Quản trị hệ thống', 22000000),
        ('NV02', 'CR02', N'Nguyễn Minh Tuấn', '1994-08-20', N'Nam', '079094001102', N'Quận 5, TP.HCM', '0901000002', N'Quản lý', 18000000),
        ('NV03', 'CR02', N'Trần Thanh Hải', '1995-11-05', N'Nam', '079095001103', N'Quận 3, TP.HCM', '0901000003', N'Quản lý', 17500000),
        ('NV04', 'CR02', N'Lê Thị Hồng Nhung', '2001-02-15', N'Nữ', '079201001104', N'Quận 10, TP.HCM', '0901000004', N'Bán vé', 8500000),
        ('NV05', 'CR02', N'Võ Minh Trí', '2000-06-18', N'Nam', '079200001105', N'Quận 5, TP.HCM', '0901000005', N'Thu ngân', 9000000),
        ('NV06', 'CR02', N'Phạm Hoàng Nam', '2002-09-10', N'Nam', '079202001106', N'Quận 8, TP.HCM', '0901000006', N'Dịch vụ', 8200000),
        ('NV07', 'CR02', N'Đặng Thảo Vy', '2003-01-25', N'Nữ', '079203001107', N'Quận 7, TP.HCM', '0901000007', N'Dịch vụ', 8200000),
        ('NV08', 'CR02', N'Trần Quốc Bảo', '1998-12-03', N'Nam', '079098001108', N'Quận Tân Bình, TP.HCM', '0901000008', N'Kỹ thuật', 11000000),
        ('NV09', 'CR01', N'Đỗ Hoàng Quân', '1993-05-14', N'Nam', '001093001109', N'Hai Bà Trưng, Hà Nội', '0901000009', N'Quản lý', 18000000);

    -- 8. KHACH_HANG
    INSERT INTO dbo.KHACH_HANG (MaKH, HoTen, SoDienThoai, Email, LoaiThe, DiemTichLuy) VALUES
        ('KH01', N'Hoàng Lê Đăng Khoa', '0912343343', 'dangkhoa@student.hcmus.edu.vn', N'VIP', 1450),
        ('KH02', N'Đỗ Bá Danh Lộc', '0912041041', 'danhloc@student.hcmus.edu.vn', N'Học sinh/Sinh viên', 380),
        ('KH03', N'Nguyễn Lan Anh', '0988112233', 'lananh@gmail.com', N'Thành viên', 620),
        ('KH04', N'Lê Quốc Huy', '0977556677', 'quochuy@gmail.com', N'Thường', 50);

    -- 9. TAI_KHOAN (Mật khẩu demo thống nhất: 123456)
    INSERT INTO dbo.TAI_KHOAN (MaTK, TenDangNhap, MatKhau, VaiTro, MaNV, MaKH, TrangThai) VALUES
        ('TK01', 'admin', '123456', N'Quản trị hệ thống', 'NV01', NULL, N'Hoạt động'),
        ('TK02', 'ql_nguyenvancu_01', '123456', N'Quản lý', 'NV02', NULL, N'Hoạt động'),
        ('TK03', 'ql_nguyenvancu_02', '123456', N'Quản lý', 'NV03', NULL, N'Hoạt động'),
        ('TK04', 'bv_hongnhung', '123456', N'Bán vé', 'NV04', NULL, N'Hoạt động'),
        ('TK05', 'tn_minhtri', '123456', N'Thu ngân', 'NV05', NULL, N'Hoạt động'),
        ('TK06', 'dv_hoangnam', '123456', N'Dịch vụ', 'NV06', NULL, N'Hoạt động'),
        ('TK07', 'dv_thaovy', '123456', N'Dịch vụ', 'NV07', NULL, N'Hoạt động'),
        ('TK08', 'kt_quocbao', '123456', N'Kỹ thuật', 'NV08', NULL, N'Hoạt động'),
        ('TK09', 'ql_batrieu_01', '123456', N'Quản lý', 'NV09', NULL, N'Hoạt động'),
        ('TK10', 'kh_dangkhoa', '123456', N'Khách hàng', NULL, 'KH01', N'Hoạt động'),
        ('TK11', 'kh_danhloc', '123456', N'Khách hàng', NULL, 'KH02', N'Hoạt động'),
        ('TK12', 'kh_lananh', '123456', N'Khách hàng', NULL, 'KH03', N'Hoạt động'),
        ('TK13', 'kh_quochuy', '123456', N'Khách hàng', NULL, 'KH04', N'Hoạt động');

    -- 10. SUAT_CHIEU (Bố trí lịch chiếu hôm nay & ngày mai để luôn sẵn sàng demo mọi chức năng + 11 kịch bản TC)
    INSERT INTO dbo.SUAT_CHIEU (MaSuat, MaPhim, MaPhong, NgayChieu, GioBatDau, GioKetThuc, KhungGio, LoaiNgay, TrangThaiSuatChieu, GhiChuSuCo) VALUES
        -- Các suất trong ngày hôm nay (@HomNay)
        ('SC012', 'MV01', 'P03', @HomNay, '09:00:00', '11:26:00', N'Suất sớm', N'Ngày thường', N'Đã chiếu', NULL),
        ('SC015', 'MV02', 'P02', @NgayMai, '14:00:00', '16:33:00', N'Suất sớm', N'Ngày thường', N'Sắp chiếu', N'Máy chiếu P02 cần theo dõi bóng đèn'),
        ('SC016', 'MV04', 'P01', @HomNay, '20:30:00', '22:35:00', N'Suất tối', N'Ngày thường', N'Sắp chiếu', NULL),
        -- Suất chiếu trọng tâm ngày mai (@NgayMai) luôn cách hiện tại > 2h để demo Đặt vé, Hủy vé 80%, TC03, TC06, TC09, TC10A, TC10B
        ('SC018', 'MV03', 'P04', @NgayMai, '18:30:00', '21:31:00', N'Suất tối', N'Ngày thường', N'Sắp chiếu', NULL),
        ('SC021', 'MV04', 'P01', @NgayMai, '09:30:00', '11:35:00', N'Suất sớm', N'Ngày thường', N'Sắp chiếu', NULL),
        ('SC024', 'MV05', 'P02', @NgayMai, '19:30:00', '21:34:00', N'Suất tối', N'Ngày thường', N'Sắp chiếu', NULL),
        ('SC025', 'MV06', 'P06', @NgayMai, '18:00:00', '19:51:00', N'Suất tối', N'Ngày thường', N'Sắp chiếu', NULL);

    -- 11. CHI_TIET_SUAT_GHE: Khởi tạo toàn bộ sơ đồ ghế cho các suất chiếu theo giá chuẩn
    INSERT INTO dbo.CHI_TIET_SUAT_GHE (MaSuat, MaGhe, TrangThai, ThoiDiemGiuCho, HanGiuCho, MaTK_GiuCho, GiaVe)
    SELECT
        sc.MaSuat,
        g.MaGhe,
        CASE WHEN g.TrangThaiGhe = N'Bảo trì' THEN N'Bảo trì' ELSE N'Trống' END,
        NULL,
        NULL,
        NULL,
        ISNULL(bg.GiaVe, 100000)
    FROM dbo.SUAT_CHIEU sc
    INNER JOIN dbo.PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
    INNER JOIN dbo.GHE g ON pc.MaPhong = g.MaPhong
    LEFT JOIN dbo.BANG_GIA_CHUAN bg
        ON bg.LoaiPhong = pc.LoaiPhong
       AND bg.KhungGio = sc.KhungGio
       AND bg.LoaiNgay = sc.LoaiNgay
       AND bg.LoaiGhe = g.LoaiGhe;

    -- Đánh dấu một số ghế mẫu 'Đã bán' và 'Đang giữ chỗ' trên SC018 & SC016 để giao diện trực quan ngay khi mở
    UPDATE dbo.CHI_TIET_SUAT_GHE
    SET TrangThai = N'Đã bán'
    WHERE (MaSuat = 'SC018' AND MaGhe IN ('P04_C04', 'P04_C05'))
       OR (MaSuat = 'SC016' AND MaGhe IN ('P01_C03', 'P01_C04'))
       OR (MaSuat = 'SC015' AND MaGhe IN ('P02_C02', 'P02_C03'));

    -- 1 ghế giữ chỗ Online đã quá hạn (để test SYS01 thu hồi ngay!)
    UPDATE dbo.CHI_TIET_SUAT_GHE
    SET TrangThai = N'Đang giữ chỗ',
        ThoiDiemGiuCho = DATEADD(MINUTE, -25, GETDATE()),
        HanGiuCho = DATEADD(MINUTE, -15, GETDATE()),
        MaTK_GiuCho = 'TK12'
    WHERE MaSuat = 'SC018' AND MaGhe = 'P04_C03';

    -- 12. DICH_VU & CHI_TIET_COMBO
    INSERT INTO dbo.DICH_VU (MaDV, TenDV, LoaiDV, DonViTinh, DonGia, MoTa, TrangThai) VALUES
        ('DV01', N'Bắp rang bơ Caramel (Lớn)', N'Món đơn', N'Hộp', 55000, N'Bắp Mỹ nổ bơ Caramel size L', N'Đang bán'),
        ('DV02', N'Nước ngọt Coca-Cola (Ly L)', N'Món đơn', N'Ly', 35000, N'Coca-Cola tươi 32oz', N'Đang bán'),
        ('DV03', N'Nước suối Aquafina 500ml', N'Món đơn', N'Chai', 20000, N'Nước tinh khiết đóng chai', N'Đang bán'),
        ('CB01', N'Combo Đôi (1 Bắp L + 2 Nước L)', N'Combo', N'Combo', 99000, N'Tiết kiệm 26.000đ so với mua lẻ (125.000đ)', N'Đang bán'),
        ('CB02', N'Combo Gia Đình (2 Bắp L + 4 Nước L)', N'Combo', N'Combo', 189000, N'Gói gia đình 4 người tiết kiệm', N'Đang bán'),
        ('SV01', N'Ly nước in hình Conan Limited', N'Souvenir', N'Cái', 149000, N'Ly sưu tầm phiên bản giới hạn Movie 27', N'Đang bán'),
        ('SV02', N'Móc khóa Dune Sandworm', N'Souvenir', N'Cái', 79000, N'Móc khóa kim loại Dune Part Two', N'Đang bán');

    INSERT INTO dbo.CHI_TIET_COMBO (MaCombo, MaDV_ThanhPhan, SoLuong) VALUES
        ('CB01', 'DV01', 1),
        ('CB01', 'DV02', 2),
        ('CB02', 'DV01', 2),
        ('CB02', 'DV02', 4);

    -- 13. TON_KHO_CUM_RAP (CB01 tại CR02 có đúng 10 phần để demo TC04 cực rõ)
    INSERT INTO dbo.TON_KHO_CUM_RAP (MaCumRap, MaDV, TonKhoDauKy, SoLuongTon, NguongToiThieu, NgayCapNhat) VALUES
        ('CR02', 'DV01', 200, 120, 20, GETDATE()),
        ('CR02', 'DV02', 250, 160, 30, GETDATE()),
        ('CR02', 'DV03', 150, 95, 20, GETDATE()),
        ('CR02', 'CB01', 50, 10, 10, GETDATE()),
        ('CR02', 'CB02', 40, 25, 8, GETDATE()),
        ('CR02', 'SV01', 30, 4, 10, GETDATE()),
        ('CR02', 'SV02', 20, 0, 5, GETDATE()),
        ('CR01', 'DV01', 150, 110, 20, GETDATE()),
        ('CR01', 'DV02', 180, 140, 25, GETDATE()),
        ('CR01', 'CB01', 50, 32, 10, GETDATE());

    -- 14. HOA_DON, VE_XEM_PHIM & CHI_TIET_HOA_DON_DV mẫu
    -- HD01: Vé hôm nay của KH01 (hợp lệ trong ngày để NV Dịch vụ quét mã VE2611088 tại quầy DV01!)
    INSERT INTO dbo.HOA_DON (MaHD, MaKH, MaNV_Lap, MaNV_ThuNgan, NgayGioLap, KenhBan, HinhThucThanhToan, TongTienVe, TongTienDichVu, PhanTramGiamGia, TongThanhToan, TrangThai) VALUES
        ('HD2611042', 'KH01', NULL, NULL, GETDATE(), N'Online', N'Ví điện tử', 190000, 99000, 20, 251000, N'Đã thanh toán'),
        -- HD02: Vé suất ngày mai SC018 của KH01 (để demo hủy vé hoàn tiền 80% KH04!)
        ('HD2611043', 'KH01', NULL, NULL, GETDATE(), N'Online', N'Ví điện tử', 360000, 0, 20, 288000, N'Đã thanh toán'),
        -- HD03: Vé suất SC015 của KH02 (để demo khi Quản lý hủy/chuyển phòng SC015 ở QL06 thì vé chuyển sang Chờ hoàn tiền/Đổi suất!)
        ('HD2611044', 'KH02', 'NV04', 'NV05', GETDATE(), N'Tại quầy', N'Quét QR', 230000, 149000, 10, 356000, N'Đã thanh toán'),
        -- HD04: Hóa đơn chờ thanh toán quá hạn giữ chỗ Online (để SYS01 quét hủy tự động)
        ('HD2611045', 'KH03', NULL, NULL, DATEADD(MINUTE, -25, GETDATE()), N'Online', N'Ví điện tử', 180000, 0, 5, 171000, N'Chờ thanh toán');

    INSERT INTO dbo.VE_XEM_PHIM (MaVe, MaHD, MaSuat, MaGhe, GiaVeGoc, TrangThaiVe, TienHoanTra, NgayGioInVe) VALUES
        ('VE2611088', 'HD2611042', 'SC016', 'P01_C03', 95000, N'Đã thanh toán', 0, NULL),
        ('VE2611089', 'HD2611042', 'SC016', 'P01_C04', 95000, N'Đã thanh toán', 0, NULL),
        ('VE2611090', 'HD2611043', 'SC018', 'P04_C04', 180000, N'Đã thanh toán', 0, NULL),
        ('VE2611091', 'HD2611043', 'SC018', 'P04_C05', 180000, N'Đã thanh toán', 0, NULL),
        ('VE2611092', 'HD2611044', 'SC015', 'P02_C02', 115000, N'Đã in vé', 0, GETDATE()),
        ('VE2611093', 'HD2611044', 'SC015', 'P02_C03', 115000, N'Đã in vé', 0, GETDATE());

    INSERT INTO dbo.CHI_TIET_HOA_DON_DV (MaHD, MaDV, MaNV_PhucVu, SoLuong, DonGia, ThanhTien) VALUES
        ('HD2611042', 'CB01', NULL, 1, 99000, 99000),
        ('HD2611044', 'SV01', 'NV06', 1, 149000, 149000);

    -- 15. DON_NGHI_PHEP & PHAN_CA mẫu
    INSERT INTO dbo.DON_NGHI_PHEP (MaDon, MaNV_XinNghi, NgayBatDau, NgayKetThuc, LyDo, TrangThaiDuyet, MaNV_Duyet, NgayDuyet) VALUES
        ('NP001', 'NV07', @NgayMai, @NgayMai, N'Khám sức khỏe định kỳ', N'Đã duyệt', 'NV02', GETDATE()),
        ('NP002', 'NV05', DATEADD(DAY, 2, @HomNay), DATEADD(DAY, 3, @HomNay), N'Giải quyết việc gia đình', N'Chờ duyệt', NULL, NULL);

    INSERT INTO dbo.PHAN_CA (MaPhanCa, MaNV, MaNV_QuanLy, NgayLamViec, CaLamViec, TrangThai) VALUES
        ('PC001', 'NV04', 'NV02', @HomNay, N'Ca tối (15:30-24:00)', N'Đã phân công'),
        ('PC002', 'NV05', 'NV02', @HomNay, N'Ca tối (15:30-24:00)', N'Đã phân công'),
        ('PC003', 'NV06', 'NV02', @HomNay, N'Ca tối (15:30-24:00)', N'Đã phân công'),
        ('PC004', 'NV08', 'NV02', @HomNay, N'Ca sáng (07:30-15:30)', N'Hoàn thành');

    -- 16. LICH_SU_BAO_TRI_PHONG mẫu
    INSERT INTO dbo.LICH_SU_BAO_TRI_PHONG (MaBaoTri, MaPhong, MaGhe, MaNV_KyThuat, ThoiDiemKiemTra, LoaiHangMuc, TinhTrang, BienPhapXuLy) VALUES
        ('BT001', 'P03', NULL, 'NV08', DATEADD(HOUR, -3, GETDATE()), N'Máy chiếu & Âm thanh', N'Hoạt động tốt trước suất chiếu 15p', N'Xác nhận Sẵn sàng'),
        ('BT002', 'P02', 'P02_B05', 'NV08', DATEADD(HOUR, -2, GETDATE()), N'Ghế ngồi', N'Lỏng ốc tay vịn ghế B05', N'Đã khóa ghế Bảo trì chờ thay linh kiện');
    COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Chạy nạp dữ liệu mẫu ngay sau khi khởi tạo
EXEC dbo.sp_ResetDemoData;
GO
