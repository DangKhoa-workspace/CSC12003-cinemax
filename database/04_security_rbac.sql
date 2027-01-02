-- ============================================================================
-- File 04: Cơ chế An toàn & Phân quyền Truy cập DAC / RBAC (Chuẩn đầu ra G8)
-- ============================================================================

USE CineMaxDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 0. Tạo SQL Login cho ứng dụng Web Next.js kết nối cục bộ qua TCP/IP
USE master;
GO
IF SUSER_ID(N'cinemax_app') IS NULL
BEGIN
    CREATE LOGIN cinemax_app WITH PASSWORD = N'CineMax@2026!App', CHECK_POLICY = OFF, DEFAULT_DATABASE = CineMaxDB;
END
ELSE
BEGIN
    ALTER LOGIN cinemax_app WITH PASSWORD = N'CineMax@2026!App', DEFAULT_DATABASE = CineMaxDB;
    ALTER LOGIN cinemax_app ENABLE;
END
GO
USE CineMaxDB;
GO
IF DATABASE_PRINCIPAL_ID(N'cinemax_app') IS NULL
    CREATE USER cinemax_app FOR LOGIN cinemax_app;
ALTER ROLE db_owner ADD MEMBER cinemax_app;
-- Cấp quyền VIEW SERVER STATE để Concurrency Lab đọc sys.dm_tran_locks & sys.dm_exec_requests trực tiếp
USE master;
GRANT VIEW SERVER STATE TO cinemax_app;
USE CineMaxDB;
GO

-- 1. Khởi tạo 7 Database Roles tương ứng 7 nhóm tác nhân của CineMax
DECLARE @Roles TABLE (RoleName SYSNAME);
INSERT INTO @Roles VALUES
    (N'role_Admin'),
    (N'role_QuanLy'),
    (N'role_BanVe'),
    (N'role_ThuNgan'),
    (N'role_DichVu'),
    (N'role_KyThuat'),
    (N'role_KhachHang');

DECLARE @r SYSNAME;
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR SELECT RoleName FROM @Roles;
OPEN cur;
FETCH NEXT FROM cur INTO @r;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF DATABASE_PRINCIPAL_ID(@r) IS NULL
        EXEC(N'CREATE ROLE [' + @r + N'];');
    FETCH NEXT FROM cur INTO @r;
END
CLOSE cur;
DEALLOCATE cur;
GO

-- 2. Tạo Database Users đại diện (WITHOUT LOGIN để tương thích mọi máy SQL Server
-- và hỗ trợ kiểm chứng quyền thực tế bằng EXECUTE AS USER = '...')
IF DATABASE_PRINCIPAL_ID(N'usr_admin') IS NULL     CREATE USER usr_admin WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_quanly') IS NULL    CREATE USER usr_quanly WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_banve') IS NULL     CREATE USER usr_banve WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_thungan') IS NULL   CREATE USER usr_thungan WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_dichvu') IS NULL    CREATE USER usr_dichvu WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_kythuat') IS NULL   CREATE USER usr_kythuat WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'usr_khachhang') IS NULL CREATE USER usr_khachhang WITHOUT LOGIN;
GO

ALTER ROLE role_Admin     ADD MEMBER usr_admin;
ALTER ROLE role_QuanLy    ADD MEMBER usr_quanly;
ALTER ROLE role_BanVe     ADD MEMBER usr_banve;
ALTER ROLE role_ThuNgan   ADD MEMBER usr_thungan;
ALTER ROLE role_DichVu    ADD MEMBER usr_dichvu;
ALTER ROLE role_KyThuat   ADD MEMBER usr_kythuat;
ALTER ROLE role_KhachHang ADD MEMBER usr_khachhang;
GO

-- 3. Cấp quyền truy cập theo chính sách DAC + RBAC
-- 3.1. role_Admin: Quản trị tài khoản, tham số hệ thống, bảng giá chuẩn
GRANT SELECT, INSERT, UPDATE ON dbo.TAI_KHOAN TO role_Admin;
GRANT SELECT, INSERT, UPDATE ON dbo.THAM_SO_HE_THONG TO role_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.BANG_GIA_CHUAN TO role_Admin;
GRANT SELECT ON dbo.NHAN_VIEN TO role_Admin;
GRANT SELECT ON dbo.KHACH_HANG TO role_Admin;
GRANT SELECT ON dbo.CUM_RAP TO role_Admin;

-- 3.2. role_QuanLy: Quản lý nhân sự, phân ca, duyệt nghỉ phép, phim/phòng/suất chiếu, dịch vụ, tồn kho, báo cáo
GRANT SELECT, INSERT, UPDATE ON dbo.NHAN_VIEN TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.PHAN_CA TO role_QuanLy;
GRANT SELECT, UPDATE ON dbo.DON_NGHI_PHEP TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.PHIM TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.PHONG_CHIEU TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.GHE TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.SUAT_CHIEU TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.CHI_TIET_SUAT_GHE TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.DICH_VU TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.CHI_TIET_COMBO TO role_QuanLy;
GRANT SELECT, INSERT, UPDATE ON dbo.TON_KHO_CUM_RAP TO role_QuanLy;
GRANT SELECT ON dbo.BANG_GIA_CHUAN TO role_QuanLy;
GRANT SELECT, UPDATE ON dbo.HOA_DON TO role_QuanLy;
GRANT SELECT, UPDATE ON dbo.VE_XEM_PHIM TO role_QuanLy;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON_DV TO role_QuanLy;
GRANT SELECT ON dbo.LICH_SU_BAO_TRI_PHONG TO role_QuanLy;
GRANT SELECT ON dbo.CUM_RAP TO role_QuanLy;
GRANT SELECT ON dbo.THAM_SO_HE_THONG TO role_QuanLy;

-- 3.3. role_BanVe: Tra cứu phim/suất/sơ đồ ghế, kiểm tra khách/thẻ ưu đãi, tạo hóa đơn & phiếu đặt vé tại quầy
GRANT SELECT ON dbo.CUM_RAP TO role_BanVe;
GRANT SELECT ON dbo.PHONG_CHIEU TO role_BanVe;
GRANT SELECT ON dbo.GHE TO role_BanVe;
GRANT SELECT ON dbo.PHIM TO role_BanVe;
GRANT SELECT ON dbo.SUAT_CHIEU TO role_BanVe;
GRANT SELECT, UPDATE ON dbo.CHI_TIET_SUAT_GHE TO role_BanVe;
GRANT SELECT ON dbo.KHACH_HANG TO role_BanVe;
GRANT SELECT ON dbo.DICH_VU TO role_BanVe;
GRANT SELECT ON dbo.TON_KHO_CUM_RAP TO role_BanVe;
GRANT SELECT, INSERT, UPDATE ON dbo.HOA_DON TO role_BanVe;
GRANT SELECT, INSERT, UPDATE ON dbo.VE_XEM_PHIM TO role_BanVe;
GRANT SELECT, INSERT ON dbo.CHI_TIET_HOA_DON_DV TO role_BanVe;
GRANT SELECT, INSERT ON dbo.DON_NGHI_PHEP TO role_BanVe;
DENY DELETE ON dbo.HOA_DON TO role_BanVe;
DENY INSERT, UPDATE, DELETE ON dbo.BANG_GIA_CHUAN TO role_BanVe;

-- 3.4. role_ThuNgan: Xác nhận thanh toán hóa đơn, chuyển trạng thái ghế Đã bán, in vé giấy
GRANT SELECT, UPDATE ON dbo.HOA_DON TO role_ThuNgan;
GRANT SELECT, UPDATE ON dbo.VE_XEM_PHIM TO role_ThuNgan;
GRANT SELECT, UPDATE ON dbo.CHI_TIET_SUAT_GHE TO role_ThuNgan;
GRANT SELECT, UPDATE ON dbo.TON_KHO_CUM_RAP TO role_ThuNgan;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON_DV TO role_ThuNgan;
GRANT SELECT ON dbo.KHACH_HANG TO role_ThuNgan;
GRANT SELECT ON dbo.SUAT_CHIEU TO role_ThuNgan;
GRANT SELECT ON dbo.PHIM TO role_ThuNgan;
GRANT SELECT, INSERT ON dbo.DON_NGHI_PHEP TO role_ThuNgan;

-- 3.5. role_DichVu: Kiểm tra vé hợp lệ trong ngày, bán combo/bắp nước, trừ tồn kho real-time
GRANT SELECT ON dbo.VE_XEM_PHIM TO role_DichVu;
GRANT SELECT ON dbo.SUAT_CHIEU TO role_DichVu;
GRANT SELECT ON dbo.DICH_VU TO role_DichVu;
GRANT SELECT ON dbo.CHI_TIET_COMBO TO role_DichVu;
GRANT SELECT, UPDATE ON dbo.TON_KHO_CUM_RAP TO role_DichVu;
GRANT SELECT, INSERT, UPDATE ON dbo.HOA_DON TO role_DichVu;
GRANT SELECT, INSERT, UPDATE ON dbo.CHI_TIET_HOA_DON_DV TO role_DichVu;
GRANT SELECT, INSERT ON dbo.DON_NGHI_PHEP TO role_DichVu;
DENY UPDATE, DELETE ON dbo.DICH_VU TO role_DichVu;

-- 3.6. role_KyThuat: Kiểm tra phòng chiếu trước 15p, cập nhật trạng thái phòng & bảo trì ghế
GRANT SELECT, UPDATE ON dbo.PHONG_CHIEU TO role_KyThuat;
GRANT SELECT, UPDATE ON dbo.GHE TO role_KyThuat;
GRANT SELECT, UPDATE ON dbo.CHI_TIET_SUAT_GHE TO role_KyThuat;
GRANT SELECT ON dbo.SUAT_CHIEU TO role_KyThuat;
GRANT SELECT, INSERT ON dbo.LICH_SU_BAO_TRI_PHONG TO role_KyThuat;
GRANT SELECT, INSERT ON dbo.DON_NGHI_PHEP TO role_KyThuat;
DENY SELECT ON dbo.HOA_DON TO role_KyThuat;

-- 3.7. role_KhachHang: Tra cứu phim/suất/sơ đồ ghế, đặt vé online, thanh toán, hủy vé, xem lịch sử cá nhân
GRANT SELECT ON dbo.CUM_RAP TO role_KhachHang;
GRANT SELECT ON dbo.PHONG_CHIEU TO role_KhachHang;
GRANT SELECT ON dbo.GHE TO role_KhachHang;
GRANT SELECT ON dbo.PHIM TO role_KhachHang;
GRANT SELECT ON dbo.SUAT_CHIEU TO role_KhachHang;
GRANT SELECT, UPDATE ON dbo.CHI_TIET_SUAT_GHE TO role_KhachHang;
GRANT SELECT, INSERT, UPDATE ON dbo.KHACH_HANG TO role_KhachHang;
GRANT SELECT ON dbo.DICH_VU TO role_KhachHang;
GRANT SELECT, UPDATE ON dbo.TON_KHO_CUM_RAP TO role_KhachHang;
GRANT SELECT, INSERT, UPDATE ON dbo.HOA_DON TO role_KhachHang;
GRANT SELECT, INSERT, UPDATE ON dbo.VE_XEM_PHIM TO role_KhachHang;
GRANT SELECT, INSERT ON dbo.CHI_TIET_HOA_DON_DV TO role_KhachHang;
GRANT SELECT ON dbo.THAM_SO_HE_THONG TO role_KhachHang;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.NHAN_VIEN TO role_KhachHang;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.PHAN_CA TO role_KhachHang;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.DON_NGHI_PHEP TO role_KhachHang;
DENY INSERT, UPDATE, DELETE ON dbo.BANG_GIA_CHUAN TO role_KhachHang;
GO

-- 4. View / Thủ tục tra cứu Data Dictionary phân quyền trên SQL Server (phục vụ màn hình AD01 & QA)
CREATE OR ALTER PROCEDURE dbo.sp_Admin_XemMaTranPhanQuyenSQL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        r.name AS RoleName,
        m.name AS DatabaseUser,
        dp.state_desc AS PermissionState,
        dp.permission_name AS PermissionName,
        OBJECT_NAME(dp.major_id) AS TargetObject
    FROM sys.database_principals r
    LEFT JOIN sys.database_role_members drm ON r.principal_id = drm.role_principal_id
    LEFT JOIN sys.database_principals m ON drm.member_principal_id = m.principal_id
    LEFT JOIN sys.database_permissions dp ON r.principal_id = dp.grantee_principal_id
    WHERE r.type = 'R' AND r.name LIKE 'role_%'
    ORDER BY r.name, dp.state_desc, TargetObject, dp.permission_name;
END;
GO
