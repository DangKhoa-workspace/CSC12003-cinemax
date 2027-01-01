# Chuẩn Hóa Ràng Buộc Toàn Vẹn & Lược Đồ 20 Bảng 3NF (Đồng Bộ Đợt 1 - Đợt 2)

- **Phụ trách thực hiện:** Hoàng Lê Đăng Khoa (`24120343`) - Tasks `01 [T-DOC12-01]` & `02 [T-DOC12-02]`
- **Người kiểm dò chéo:** Đỗ Bá Danh Lộc (`24122041`)
- **Mục đích:** Khóa cứng danh mục mã ràng buộc (`CK01-17`, `IA01-07`, `RB_01-12`), đặc tả hậu kiểm `ROLLBACK` thực tế cho `TC01 - TC02`, và chuẩn kiểu dữ liệu 20 bảng để hai thành viên cài đặt `database/01_schema_tables.sql` và `database/02_constraints_indexes.sql` khớp 100%.

---

## 1. Danh mục 12 Ràng buộc Nghiệp vụ Liên quan hệ (`RB_01` - `RB_12`) Đã Đồng bộ

> Lưu ý đồng bộ quan trọng ở `UC01` và `QL05` (Báo cáo Đợt 2): Ràng buộc chống trùng lịch chiếu thống nhất dùng mã **`RB_10`** (không nhầm với **`RB_09`** là hoa hồng 1% nhân viên dịch vụ).

| Mã RB | Tên ràng buộc | Nội dung quy tắc chuẩn hóa giữa Đợt 1 & Đợt 2 |
| :---: | :--- | :--- |
| `RB_01` | Giới hạn mua vé Online tối đa trong ngày | Mỗi tài khoản Khách hàng Online chỉ được đặt tối đa `6` vé hiệu lực trong cùng một ngày chiếu (đọc từ `THAM_SO_HE_THONG.SO_VE_TOI_DA_NGAY`). |
| `RB_02` | Thời hạn khóa giữ ghế tạm Online & Giữ vé tại quầy | Đặt Online giữ ghế tạm `10` phút (`THOI_GIAN_GIU_GHE_PHUT`). Nếu chọn "Thanh toán tại quầy", vé được giữ đến trước giờ bắt đầu suất chiếu `15` phút (`THOI_GIAN_ DONG_DAT_VE_PHUT`); quá hạn Scheduler tự thu hồi ghế về `Trống`. |
| `RB_03` | Đóng cổng đặt vé Online sát giờ chiếu | Chỉ cho phép khách đặt vé Online khi thời điểm hiện tại cách `GioBatDau` của suất chiếu tối thiểu `15` phút. |
| `RB_04` | Chính sách hoàn tiền 80% / phạt 100% khi hủy vé Online | Hủy trước giờ chiếu `>= 2` giờ (`SO_GIO_HUY_VE_HOAN_TIEN`): hoàn `80%` (`TY_LE_HOAN_TIEN_PHAN_TRAM`), trả ghế về `Trống`. Hủy trong vòng `< 2` giờ trước giờ chiếu: phí phạt `100%` (`TienHoanTra = 0`), vẫn giải phóng ghế về `Trống`. |
| `RB_05` | Khóa ghế bảo trì tự động sang các suất tương lai | Khi Kỹ thuật cập nhật `GHE.TrangThaiGhe = N'Bảo trì'`, Trigger `TRG_RB05_CapNhatBaoTriGhe` tự động chuyển các dòng ghế tương ứng ở các suất `Sắp chiếu` (đang `Trống`) sang `Bảo trì` (và mở lại `Trống` khi sửa xong). |
| `RB_06` | Xử lý sự cố suất chiếu nguyên tử | Khi Quản lý hủy suất hoặc chuyển phòng sự cố (`QL06`), các vé đã bán của suất bị hủy hoặc không tương thích ghế tự động chuyển sang `Chờ hoàn tiền/Đổi suất` trong cùng 1 giao tác. |
| `RB_07` | Kiểm tra tồn kho khi `COMMIT` & Nhất quán giá gói Combo | (1) Khi xuất bán dịch vụ/Combo tại cụm rạp, `SoLuong <= SoLuongTon` và trừ kho ngay khi `COMMIT`. (2) Tổng đơn giá bán lẻ của các món thành phần trong `CHI_TIET_COMBO` phải **lớn hơn hoặc bằng** đơn giá gói Combo đó (`SUM(SoLuong * DonGia_MonLe) >= DonGia_Combo`). |
| `RB_08` | Điều kiện mua dịch vụ F&B tại quầy có vé trong ngày | Khi khách mua thêm dịch vụ F&B tại quầy theo mã vé sẵn có (`DV01`), mã vé phải tồn tại, không bị hủy và có `SUAT_CHIEU.NgayChieu` trùng với ngày hiện tại. |
| `RB_09` | Ghi nhận hoa hồng 1% nhân viên dịch vụ | Dòng `CHI_TIET_HOA_DON_DV` khi có `MaNV_PhucVu` bắt buộc nhân viên đó có `ChucVu = N'Dịch vụ'` để tính `1%` hoa hồng doanh số dịch vụ cuối kỳ (`TY_LE_HOA_HONG_DV_PHAN_TRAM`). |
| `RB_10` | Chống trùng lịch chiếu (+15 phút dọn phòng) & Kiểm tra phòng | `GioKetThuc = GioBatDau + ThoiLuong + 15 phút`. Không được tồn tại 2 suất chiếu chưa hủy trong cùng `MaPhong`, cùng `NgayChieu` có khoảng `[GioBatDau, GioKetThuc)` giao nhau; đồng thời phòng chiếu không ở trạng thái `Bảo trì`. |
| `RB_11` | Chống xuất trùng vé hiệu lực trên cùng ghế của suất chiếu | Trên bảng `VE_XEM_PHIM`, tại mọi thời điểm mỗi cặp `(MaSuat, MaGhe)` chỉ có tối đa 1 vé hiệu lực (`TrangThaiVe NOT IN (N'Đã hủy', N'Đã đổi suất')`), cài bằng Filtered Unique Index `UX_RB11_VE_GHE_HIEULUC`. |
| `RB_12` | Không phân ca cho nhân viên trong ngày nghỉ phép đã duyệt | Không được phân ca làm việc (`TrangThai <> N'Nghỉ phép'`) cho nhân viên vào ngày nằm trong khoảng `[NgayBatDau, NgayKetThuc]` của đơn nghỉ phép có `TrangThaiDuyet = N'Đã duyệt'`. |

---

## 2. Đặc tả Cơ chế Hậu kiểm `ROLLBACK` Thực tế cho Nhóm Dirty Read (`Task 02`)

1. **Kịch bản `TC01` (`QL08` đổi đơn giá món lẻ vs `DV01` đọc giá tính tiền ở `READ UNCOMMITTED`):**
   - `T1 (QL08)` mở giao tác `BEGIN TRAN`, thực hiện `UPDATE dbo.DICH_VU SET DonGia = 20000 WHERE MaDV = 'DV01'` (giá `20.000 >= 0` nên vượt qua `CK15`, dữ liệu bẩn được ghi thẳng vào data page và giữ `X-Lock`).
   - Trong lúc `T1` đang `WAITFOR DELAY` trước bước hậu kiểm gói Combo, `T2 (DV01)` chạy `READ UNCOMMITTED` đọc trúng giá chưa commit `20.000đ` (thay vì giá gốc `55.000đ`).
   - Hết delay, bước hậu kiểm **`RB_07`** trong `T1` kiểm tra gói `CB01` (gồm `1 DV01 + 1 DV02`, giá gói `79.000đ`) thấy tổng giá lẻ mới `20.000 + 35.000 = 55.000 < 79.000` -> vi phạm `RB_07` nên `T1` thực thi **`ROLLBACK TRAN`** khôi phục giá `55.000đ`.
2. **Kịch bản `TC02` (`QL05` thêm suất chiếu mới vs `ALL03` tra cứu lịch chiếu ở `READ UNCOMMITTED`):**
   - `T1 (QL05)` mở giao tác `BEGIN TRAN`, thực hiện `INSERT` tạm suất chiếu `SC099` vào `dbo.SUAT_CHIEU` tại phòng `P04` khung giờ `19:30 - 22:00` (thỏa toàn bộ `CK06, CK07`, bản ghi bẩn đã nằm trong bảng và giữ `X-Lock`).
   - Trong lúc `T1` đang `WAITFOR DELAY`, `T2 (ALL03)` chạy `READ UNCOMMITTED` quét thấy suất chiếu ảo `SC099` hiển thị lên màn hình tra cứu của khách.
   - Hết delay, bước hậu kiểm **`RB_10`** trong `T1` phát hiện `SC099` chồng lấn khung giờ với suất `SC018` đã có sẵn tại phòng `P04` -> vi phạm `RB_10` nên `T1` thực thi **`ROLLBACK TRAN`** xóa bỏ `SC099`.

---

## 3. Chuẩn Kiểu Dữ Liệu 6 Bảng Giao Dịch & Dịch Vụ Còn Lại (Dành cho Danh Lộc - `Task 08 [T-DB-03]`)

Để khớp khóa ngoại với 14 bảng đầu trong `database/01_schema_tables.sql` và khớp với `database/02_constraints_indexes.sql` ngày mai, 6 bảng của `Task 08` dùng đúng cấu trúc cột sau:

1. **`dbo.HOA_DON`**:
   - `MaHD VARCHAR(12) NOT NULL` (PK `PK_HOA_DON`)
   - `MaKH VARCHAR(10) NULL` (FK -> `dbo.KHACH_HANG(MaKH)`)
   - `MaNV_Lap VARCHAR(10) NULL` (FK -> `dbo.NHAN_VIEN(MaNV)`)
   - `MaNV_ThuNgan VARCHAR(10) NULL` (FK -> `dbo.NHAN_VIEN(MaNV)`)
   - `NgayGioLap DATETIME NOT NULL`
   - `KenhBan NVARCHAR(20) NOT NULL`
   - `HinhThucThanhToan NVARCHAR(30) NOT NULL`
   - `TongTienVe DECIMAL(12, 2) NOT NULL DEFAULT (0)`
   - `TongTienDichVu DECIMAL(12, 2) NOT NULL DEFAULT (0)`
   - `PhanTramGiamGia DECIMAL(5, 2) NOT NULL DEFAULT (0)`
   - `TongThanhToan DECIMAL(12, 2) NOT NULL DEFAULT (0)`
   - `TrangThai NVARCHAR(30) NOT NULL`
2. **`dbo.VE_XEM_PHIM`**:
   - `MaVe VARCHAR(12) NOT NULL` (PK `PK_VE_XEM_PHIM`)
   - `MaHD VARCHAR(12) NOT NULL` (FK -> `dbo.HOA_DON(MaHD)`)
   - `MaSuat VARCHAR(10) NOT NULL`, `MaGhe VARCHAR(15) NOT NULL` (**Composite FK** `FK_VE_SUATGHE` -> `dbo.CHI_TIET_SUAT_GHE(MaSuat, MaGhe)`)
   - `GiaVeGoc DECIMAL(10, 2) NOT NULL`
   - `TrangThaiVe NVARCHAR(30) NOT NULL`
   - `TienHoanTra DECIMAL(10, 2) NOT NULL DEFAULT (0)`
   - `NgayGioInVe DATETIME NULL`
3. **`dbo.DICH_VU`**:
   - `MaDV VARCHAR(10) NOT NULL` (PK `PK_DICH_VU`), `TenDV NVARCHAR(100) NOT NULL`, `LoaiDV NVARCHAR(30) NOT NULL`, `DonViTinh NVARCHAR(20) NOT NULL`, `DonGia DECIMAL(10, 2) NOT NULL`, `MoTa NVARCHAR(255) NULL`, `TrangThai NVARCHAR(20) NOT NULL`
4. **`dbo.CHI_TIET_COMBO`**:
   - `MaCombo VARCHAR(10) NOT NULL`, `MaDV_ThanhPhan VARCHAR(10) NOT NULL`, `SoLuong INT NOT NULL`
   - PK `(MaCombo, MaDV_ThanhPhan)`; 2 FK tham chiếu `dbo.DICH_VU(MaDV)`
5. **`dbo.TON_KHO_CUM_RAP`**:
   - `MaCumRap VARCHAR(10) NOT NULL`, `MaDV VARCHAR(10) NOT NULL`, `TonKhoDauKy INT NOT NULL`, `SoLuongTon INT NOT NULL`, `NguongToiThieu INT NOT NULL`, `NgayCapNhat DATETIME NOT NULL DEFAULT (GETDATE())`
   - PK `(MaCumRap, MaDV)`; FK -> `dbo.CUM_RAP(MaCumRap)` và `dbo.DICH_VU(MaDV)`
6. **`dbo.CHI_TIET_HOA_DON_DV`**:
   - `MaHD VARCHAR(12) NOT NULL`, `MaDV VARCHAR(10) NOT NULL`, `MaNV_PhucVu VARCHAR(10) NULL`, `SoLuong INT NOT NULL`, `DonGia DECIMAL(10, 2) NOT NULL`, `ThanhTien DECIMAL(12, 2) NOT NULL`
   - PK `(MaHD, MaDV)`; FK -> `dbo.HOA_DON(MaHD)`, `dbo.DICH_VU(MaDV)`, `dbo.NHAN_VIEN(MaNV)`
