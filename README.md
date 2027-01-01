# CineMax - Hệ thống Quản lý Bán vé & Dịch vụ Rạp chiếu phim (`CSC12003`)

Đồ án Thực hành môn **CSC12003 - Hệ quản trị Cơ sở dữ liệu** (Nhóm 07):
- Hoàng Lê Đăng Khoa - `24120343`
- Đỗ Bá Danh Lộc - `24122041`

---

## 1. Yêu cầu Cài đặt Môi trường

- **Microsoft SQL Server 2019 / 2022** (Developer hoặc Express, x64) + công cụ dòng lệnh `sqlcmd`
- **Microsoft ODBC Driver 18 for SQL Server (x64)**
- **Node.js LTS (v20.x hoặc v22.x, x64)** và `npm v10+`

---

## 2. Khởi tạo Dự án Sau Khi Clone

```powershell
# 1. Tạo file biến môi trường cục bộ (chỉnh Server=localhost\SQLEXPRESS nếu dùng bản Express)
if (-not (Test-Path ".env.local")) { Copy-Item ".env.example" ".env.local" }

# 2. Cài đặt đúng phiên bản thư viện theo package-lock.json
npm ci

# 3. Nạp các file SQL hiện có vào CineMaxDB (hiển thị live log từng bước)
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File ".\database\setup_db.ps1" -Server "localhost"

# 4. Chạy server phát triển (http://localhost:3000)
npm run dev
```

---

## 3. Cấu trúc Thư mục Khung Dự án

```text
CSC12003-cinemax/
├── database/               # Các script T-SQL (01..08), setup_db.ps1 & bộ kiểm thử SSMS
│   └── tests/              # Script kiểm thử tranh chấp T1 / T2 trên SSMS
├── src/
│   ├── app/                # Next.js App Router (UI Pages & API Routes)
│   │   └── api/            # REST API kết nối Stored Procedures trên SQL Server
│   ├── components/         # UI Components dùng chung
│   └── lib/                # ODBC Connection Pool, Session & điều phối thực nghiệm khóa
├── .editorconfig           # Chuẩn hóa UTF-8 & định dạng mã nguồn giữa 2 máy
├── .env.example            # Mẫu chuỗi kết nối ODBC SQL Server cục bộ
├── .gitattributes          # Khóa chuẩn bảng mã UTF-8 trên Git
├── .gitignore              # Loại trừ node_modules, .next, .env.local
├── next.config.mjs         # Cấu hình Next.js + external native package odbc
├── package.json            # Dependencies & scripts (Turbopack)
└── tsconfig.json           # Cấu hình TypeScript
```
