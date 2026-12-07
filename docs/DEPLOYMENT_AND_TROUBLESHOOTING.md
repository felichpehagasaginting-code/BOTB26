# Deployment & Troubleshooting (`DEPLOYMENT_AND_TROUBLESHOOTING.md`)

Panduan proses deployment ke **Vercel**, penerapan migrasi SQL di **Supabase**, serta solusi kendala umum di lapangan.

---

## 1. Migrasi Database Supabase (Wajib 1× Setelah Upgrade)

1. Buka **Supabase Dashboard** → **SQL Editor**.
2. Salin seluruh isi [`docs/SUPABASE_MIGRATION.sql`](./SUPABASE_MIGRATION.sql) dan klik **Run**.
3. Migrasi ini mengaktifkan:
   - Kolom `is_paused` dan `paused_remaining_sec` pada `botb_rooms`.
   - RPC server-side `admin_verify_or_create_room` & `admin_list_rooms` dengan password admin **`itonly`**.
   - RPC `admin_pause_resume_room` (Jeda/Lanjutkan Timer) dan `admin_delete_room` (Hapus Room).

---

## 2. Alur Deployment (GitHub → Vercel)

Repository terhubung ke GitHub (`felichpehagasaginting-code/BOTB26`, branch `main`) dengan auto-deploy ke **Vercel** (`https://botb26.vercel.app`).

### Checklist Sebelum Push
1. **Validasi Sintaks & JSON**:
   Pastikan `shared.js`, `sw.js`, `manifest.json`, `vercel.json`, serta blok `<script>` di `BOTB.html` dan `admin.html` bebas error sintaks.
2. **Verifikasi Aset `tbs/`**:
   Pastikan terdapat tepat 50 file `tbs/01.webp`–`tbs/50.webp` yang cocok dengan `BOTB_SHARED.TBS_IMGS` di [`shared.js`](../shared.js).
3. **Commit & Push**:
   ```powershell
   git add .
   git commit -m "upgrade: security, reliability, webp, pwa, and admin controls"
   git push origin main
   ```
4. **Cek Live URL**:
   - Verifikasi `https://botb26.vercel.app/` dan `https://botb26.vercel.app/admin` memuat dengan HTTP 200 tanpa error di DevTools Console.
   - Uji login `/admin` menggunakan password `itonly` dan pastikan Service Worker (`/sw.js`) aktif di tab **DevTools → Application**.

---

## 3. Troubleshooting di Lapangan

| Gejala | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **Toast "Jalankan docs/SUPABASE_MIGRATION.sql..." saat klik Jeda Timer** | Skrip SQL migrasi belum dijalankan di Supabase. | Jalankan [`docs/SUPABASE_MIGRATION.sql`](./SUPABASE_MIGRATION.sql) satu kali di Supabase SQL Editor. |
| **Layar peserta tidak berpindah saat Admin klik fase** | Koneksi WebSocket Realtime terputus atau jaringan lambat. | Cek indikator koneksi di header peserta (`Realtime` hijau). Jika `Offline`, periksa Wi-Fi lalu refresh (`F5`) — progres slot tetap aman dipulihkan dari `localStorage` dan server. |
| **Submit akhir peserta sempat gagal karena Wi-Fi penuh** | Lonjakan trafik jaringan saat 15+ tim submit bersamaan. | Biarkan beberapa detik: sistem otomatis menjalankan `rpcWithRetry` hingga 4 kali (*exponential backoff*). Indikator status akan berubah dari `Retry…` kembali ke `Realtime` setelah berhasil. |
| **Audio "Jawaban Benar" tidak berbunyi** | Kebijakan *autoplay* browser atau audio di-mute. | Klik tombol **Tes Suara** di Lobby (atau ikon speaker di header kanan atas) sebelum lomba dimulai. |
| **Error "Password admin salah"** | Password yang dimasukkan berbeda dengan `itonly`. | Masukkan password admin **`itonly`** pada halaman `/admin`. |
| **Gambar Sawit Recall kurang jelas di layar HP** | Ukuran thumbnail grid kecil di perangkat mobile. | Di Fase Hafal, klik foto untuk **Lightbox Zoom (`1×`–`4×`)**. Di Fase Recall, klik ikon **`🔍`** di pojok kanan atas foto/slot. |
