-- ============================================================================
-- File 02: Ràng buộc Miền giá trị (CK01-17), Liên thuộc tính (IA01-07) & Chỉ mục
-- ============================================================================

USE CineMaxDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- PHẦN A: RÀNG BUỘC MIỀN GIÁ TRỊ & DUY NHẤT (CK01 - CK17)
-- ============================================================================

-- CK01 & CK02: PHONG_CHIEU
ALTER TABLE dbo.PHONG_CHIEU ADD
    CONSTRAINT CK01_PHONG_LOAI CHECK (LoaiPhong IN (N'2D Standard', N'3D', N'IMAX', N'ScreenX')),
    CONSTRAINT CK02_PHONG_TRANGTHAI CHECK (TrangThai IN (N'Sẵn sàng', N'Đang dọn dẹp', N'Bảo trì') AND TongSoGhe > 0);
GO

-- CK03: GHE
ALTER TABLE dbo.GHE ADD
    CONSTRAINT CK03_GHE_LOAI_TT CHECK (
        LoaiGhe IN (N'Thường', N'VIP', N'Đôi')
        AND TrangThaiGhe IN (N'Hoạt động', N'Bảo trì')
        AND SoThuTu > 0
    ),
    CONSTRAINT UQ03_GHE_VITRI UNIQUE (MaPhong, HangGhe, SoThuTu);
GO

-- CK04: PHIM
ALTER TABLE dbo.PHIM ADD
    CONSTRAINT CK04_PHIM_THOILUONG_TUOI CHECK (
        ThoiLuong > 0
        AND GioiHanTuoi IN ('P', 'K', 'T13', 'T16', 'T18')
    );
GO

-- CK05: BANG_GIA_CHUAN
ALTER TABLE dbo.BANG_GIA_CHUAN ADD
    CONSTRAINT CK05_BANGGIA_DOMAIN CHECK (
        LoaiPhong IN (N'2D Standard', N'3D', N'IMAX', N'ScreenX')
        AND KhungGio IN (N'Suất sớm', N'Suất tối')
        AND LoaiNgay IN (N'Ngày thường', N'Cuối tuần', N'Lễ')
        AND LoaiGhe IN (N'Thường', N'VIP', N'Đôi')
        AND GiaVe > 0
    ),
    CONSTRAINT UQ05_BANGGIA_TOHOP UNIQUE (LoaiPhong, KhungGio, LoaiNgay, LoaiGhe);
GO

-- CK06: SUAT_CHIEU
ALTER TABLE dbo.SUAT_CHIEU ADD
    CONSTRAINT CK06_SUAT_TRANGTHAI CHECK (
        TrangThaiSuatChieu IN (N'Sắp chiếu', N'Đang chiếu', N'Đã chiếu', N'Hủy sự cố', N'Đã chuyển phòng')
        AND KhungGio IN (N'Suất sớm', N'Suất tối')
        AND LoaiNgay IN (N'Ngày thường', N'Cuối tuần', N'Lễ')
    );
GO

-- CK07: CHI_TIET_SUAT_GHE
ALTER TABLE dbo.CHI_TIET_SUAT_GHE ADD
    CONSTRAINT CK07_CTSG_TRANGTHAI CHECK (
        TrangThai IN (N'Trống', N'Đang giữ chỗ', N'Đã bán', N'Bảo trì')
        AND GiaVe >= 0
    );
GO

-- CK08: KHACH_HANG
ALTER TABLE dbo.KHACH_HANG ADD
    CONSTRAINT CK08_KH_LOAITHE CHECK (
        LoaiThe IN (N'Thường', N'Học sinh/Sinh viên', N'Thành viên', N'VIP')
        AND DiemTichLuy >= 0
    );
GO

-- CK09: NHAN_VIEN
ALTER TABLE dbo.NHAN_VIEN ADD
    CONSTRAINT CK09_NV_CHUCVU_LUONG CHECK (
        ChucVu IN (N'Quản lý', N'Bán vé', N'Thu ngân', N'Dịch vụ', N'Kỹ thuật', N'Quản trị hệ thống')
        AND GioiTinh IN (N'Nam', N'Nữ', N'Khác')
        AND LuongCoBan > 0
    ),
    CONSTRAINT UQ09_NV_CCCD UNIQUE (CCCD);
GO

-- CK10: TAI_KHOAN
ALTER TABLE dbo.TAI_KHOAN ADD
    CONSTRAINT CK10_TK_VAITRO_TT CHECK (
        VaiTro IN (N'Quản trị hệ thống', N'Quản lý', N'Bán vé', N'Thu ngân', N'Dịch vụ', N'Kỹ thuật', N'Khách hàng')
        AND TrangThai IN (N'Hoạt động', N'Khóa')
    ),
    CONSTRAINT UQ10_TK_TENDANGNHAP UNIQUE (TenDangNhap);
GO

-- CK11: PHAN_CA
ALTER TABLE dbo.PHAN_CA ADD
    CONSTRAINT CK11_PHANCA_DOMAIN CHECK (
        CaLamViec IN (N'Ca sáng (07:30-15:30)', N'Ca tối (15:30-24:00)')
        AND TrangThai IN (N'Đã phân công', N'Hoàn thành', N'Nghỉ phép')
    ),
    CONSTRAINT UQ11_PHANCA_DUYNHAT UNIQUE (MaNV, NgayLamViec, CaLamViec);
GO

-- CK12: DON_NGHI_PHEP
ALTER TABLE dbo.DON_NGHI_PHEP ADD
    CONSTRAINT CK12_DNP_TRANGTHAI CHECK (
        TrangThaiDuyet IN (N'Chờ duyệt', N'Đã duyệt', N'Từ chối')
    );
GO

-- CK13: HOA_DON
ALTER TABLE dbo.HOA_DON ADD
    CONSTRAINT CK13_HD_DOMAIN CHECK (
        KenhBan IN (N'Online', N'Tại quầy')
        AND HinhThucThanhToan IN (N'Tiền mặt', N'Quét QR', N'Thẻ', N'Ví điện tử', N'Thanh toán tại quầy')
        AND PhanTramGiamGia BETWEEN 0 AND 20
        AND TongTienVe >= 0
        AND TongTienDichVu >= 0
        AND TongThanhToan >= 0
        AND TrangThai IN (N'Chờ thanh toán', N'Đã thanh toán', N'Đã hủy', N'Chờ hoàn tiền/Đổi suất', N'Đã hoàn tiền')
    );
GO

-- CK14: VE_XEM_PHIM
ALTER TABLE dbo.VE_XEM_PHIM ADD
    CONSTRAINT CK14_VE_DOMAIN CHECK (
        TrangThaiVe IN (
            N'Giữ chỗ tại quầy',
            N'Đã thanh toán',
            N'Đã in vé',
            N'Hủy - Hoàn 80%',
            N'Hủy - Phạt 100%',
            N'Chờ hoàn tiền/Đổi suất'
        )
        AND GiaVeGoc >= 0
        AND TienHoanTra >= 0
    );
GO

-- CK15: DICH_VU
ALTER TABLE dbo.DICH_VU ADD
    CONSTRAINT CK15_DV_DOMAIN CHECK (
        LoaiDV IN (N'Món đơn', N'Combo', N'Souvenir')
        AND DonGia >= 0
        AND TrangThai IN (N'Đang bán', N'Ngừng bán')
    );
GO

-- CK16: TON_KHO_CUM_RAP
ALTER TABLE dbo.TON_KHO_CUM_RAP ADD
    CONSTRAINT CK16_TONKHO_DOMAIN CHECK (
        TonKhoDauKy >= 0
        AND SoLuongTon >= 0
        AND NguongToiThieu >= 0
    );
GO

-- CK17: CHI_TIET_HOA_DON_DV
ALTER TABLE dbo.CHI_TIET_HOA_DON_DV ADD
    CONSTRAINT CK17_CTHDDV_DOMAIN CHECK (
        SoLuong > 0
        AND DonGia >= 0
    );
GO

-- ============================================================================
-- PHẦN B: RÀNG BUỘC LIÊN THUỘC TÍNH TRONG CÙNG QUAN HỆ (IA01 - IA07)
-- ============================================================================

-- IA01: Combo không tự chứa chính nó
ALTER TABLE dbo.CHI_TIET_COMBO ADD
    CONSTRAINT IA01_CTC_THANHPHAN CHECK (MaCombo <> MaDV_ThanhPhan AND SoLuong > 0);
GO

-- IA02: Khung giờ hoạt động hợp lệ của suất chiếu (08:00:00 -> 23:59:59)
ALTER TABLE dbo.SUAT_CHIEU ADD
    CONSTRAINT IA02_SUAT_KHUNGGIO CHECK (
        GioBatDau >= '08:00:00'
        AND GioKetThuc <= '23:59:59'
        AND GioKetThuc > GioBatDau
    );
GO

-- IA03: Ràng buộc loại trừ (Exclusive XOR) trên TAI_KHOAN
ALTER TABLE dbo.TAI_KHOAN ADD
    CONSTRAINT IA03_TK_XOR CHECK (
        (MaNV IS NOT NULL AND MaKH IS NULL)
        OR (MaNV IS NULL AND MaKH IS NOT NULL)
    );
GO

-- IA04: Tính hợp lệ trạng thái giữ chỗ trên CHI_TIET_SUAT_GHE
ALTER TABLE dbo.CHI_TIET_SUAT_GHE ADD
    CONSTRAINT IA04_CTSG_GIUCHO CHECK (
        (TrangThai = N'Đang giữ chỗ' AND ThoiDiemGiuCho IS NOT NULL AND HanGiuCho IS NOT NULL AND HanGiuCho > ThoiDiemGiuCho)
        OR (TrangThai = N'Trống' AND ThoiDiemGiuCho IS NULL AND HanGiuCho IS NULL AND MaTK_GiuCho IS NULL)
        OR (TrangThai IN (N'Đã bán', N'Bảo trì'))
    );
GO

-- IA05: Công thức tổng thanh toán hóa đơn (cho phép sai số làm tròn <= 1 VNĐ)
ALTER TABLE dbo.HOA_DON ADD
    CONSTRAINT IA05_HD_TONGTHANHTOAN CHECK (
        ABS(TongThanhToan - (TongTienVe * (1.0 - PhanTramGiamGia / 100.0) + TongTienDichVu)) <= 1.0
    );
GO

-- IA06: Công thức thành tiền chi tiết dịch vụ
ALTER TABLE dbo.CHI_TIET_HOA_DON_DV ADD
    CONSTRAINT IA06_CTHDDV_THANHTIEN CHECK (
        ABS(ThanhTien - (SoLuong * DonGia)) <= 1.0
    );
GO

-- IA07: Ngày nghỉ phép hợp lệ
ALTER TABLE dbo.DON_NGHI_PHEP ADD
    CONSTRAINT IA07_DNP_NGAY CHECK (NgayKetThuc >= NgayBatDau);
GO

-- ============================================================================
-- PHẦN C: CHỈ MỤC HỖ TRỢ TRUY XUẤT & KHÓA MỨC DÒNG / KHOẢNG KHÓA (G9 & LOCKING)
-- ============================================================================

-- RB_11: Filtered Unique Index ngăn xuất trùng hai vé hiệu lực cho cùng 1 ghế trong 1 suất
CREATE UNIQUE NONCLUSTERED INDEX UX_RB11_VE_GHE_HIEULUC
ON dbo.VE_XEM_PHIM (MaSuat, MaGhe)
WHERE TrangThaiVe IN (N'Giữ chỗ tại quầy', N'Đã thanh toán', N'Đã in vé');
GO

-- Chỉ mục hỗ trợ Key-Range Lock chống Phantom Read trên lịch suất chiếu theo Phòng + Ngày (TC09)
CREATE NONCLUSTERED INDEX IX_SUATCHIEU_PHONG_NGAY_GIO
ON dbo.SUAT_CHIEU (MaPhong, NgayChieu, GioBatDau, GioKetThuc)
INCLUDE (MaPhim, TrangThaiSuatChieu);
GO

-- Chỉ mục hỗ trợ tra cứu sơ đồ ghế & quét ghế quá hạn giữ chỗ (SYS01, SYS02, TC03, TC06)
CREATE NONCLUSTERED INDEX IX_CTSG_TRANGTHAI_HANGIU
ON dbo.CHI_TIET_SUAT_GHE (TrangThai, HanGiuCho)
INCLUDE (MaSuat, MaGhe, MaTK_GiuCho);
GO

-- Chỉ mục hỗ trợ Key-Range Lock khi thống kê doanh thu hóa đơn theo khoảng thời gian (TC08, QL09)
CREATE NONCLUSTERED INDEX IX_HOADON_NGAY_TRANGTHAI
ON dbo.HOA_DON (NgayGioLap, TrangThai)
INCLUDE (MaKH, MaNV_ThuNgan, TongTienVe, TongTienDichVu, TongThanhToan);
GO

-- Chỉ mục hỗ trợ kiểm tra hạn mức 6 vé/ngày/tài khoản (RB_01) & tra cứu vé theo hóa đơn
CREATE NONCLUSTERED INDEX IX_VEXEMPHIM_MAHD_TRANGTHAI
ON dbo.VE_XEM_PHIM (MaHD, TrangThaiVe)
INCLUDE (MaSuat, MaGhe, GiaVeGoc);
GO

-- Chỉ mục hỗ trợ tính hoa hồng 1% nhân viên dịch vụ cuối tháng (RB_09, QL09)
CREATE NONCLUSTERED INDEX IX_CTHDDV_MANV_PHUCVU
ON dbo.CHI_TIET_HOA_DON_DV (MaNV_PhucVu)
INCLUDE (MaHD, MaDV, SoLuong, ThanhTien);
GO
