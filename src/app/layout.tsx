import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "CineMax - Hệ thống Quản lý Rạp chiếu phim (CSC12003)",
  description: "Đồ án thực hành Hệ quản trị Cơ sở dữ liệu - Nhóm 07",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="vi">
      <body className="min-h-screen bg-slate-50 text-slate-900 antialiased">
        {children}
      </body>
    </html>
  );
}
