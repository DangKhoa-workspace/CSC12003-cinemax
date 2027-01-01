export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-screen max-w-3xl flex-col justify-center px-6 py-16">
      <div className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
        <p className="text-xs font-semibold uppercase tracking-wider text-rose-600">
          CSC12003 - Hệ quản trị Cơ sở dữ liệu (Nhóm 07)
        </p>
        <h1 className="mt-2 text-2xl font-bold text-slate-900">
          CineMax - Khung Khởi Tạo Dự Án
        </h1>
        <p className="mt-3 text-sm leading-relaxed text-slate-600">
          Môi trường Next.js (Turbopack + TypeScript + Tailwind CSS) và cấu hình kết nối
          Microsoft SQL Server cục bộ qua ODBC Driver 18 đã sẵn sàng để phát triển các phân hệ.
        </p>
      </div>
    </main>
  );
}
