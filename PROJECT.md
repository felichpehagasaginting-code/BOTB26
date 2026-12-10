# Project context (isi per project; AI wajib baca)
Tujuan: Platform lomba interaktif Battle of the Brains 2026 (Sawit Recall — babak hafalan 50 gambar TBS & recall, serta rekap lintas babak) dengan panel peserta (`BOTB.html`) dan panel panitia (`admin.html`) berbasis sinkronisasi realtime Supabase.
Stack dan versi: Vanilla HTML5/CSS3/ES6+ JavaScript (tanpa bundler), Supabase (Postgres + Realtime + RPC), PWA (`manifest.json`, `sw.js`), Vercel static hosting (`vercel.json`), Python 3 (`scripts/check.py`).
Command: install=tidak ada (static) | dev=static server / vercel dev | lint=python scripts/check.py --all | test=python scripts/check.py --all | build=tidak ada (static)
Struktur folder penting:
- `BOTB.html`: Halaman peserta (Sawit Recall, Wake Lock, retry RPC, Service Worker).
- `admin.html`: Panel panitia (kontrol room tunggal & multi-room, pause/resume, ekspor CSV/Print, auth server-side).
- `shared.js`: Utilitas bersama antara `BOTB.html` dan `admin.html` (termasuk sanitasi XSS `esc()`).
- `tbs/`: 50 aset gambar TBS format WebP (`01.webp`–`50.webp`).
- `audio/`: Efek suara (`jawaban-benar.mp3`).
- `docs/`: Dokumentasi lengkap (`ARCHITECTURE.md`, panduan admin & peserta, `SUPABASE_MIGRATION.sql`, dan `docs/templates/`).
- `.agents/`, `.claude/`, `.githooks/`, `.github/workflows/`, `scripts/`: Integrasi `felich-dev-kit` (skills, pre-commit hook, CI, secret scan).
Keputusan penting (dan alasannya):
- Vanilla HTML/JS + shared.js tanpa build step agar deploy statis di Vercel cepat dan minim dependensi.
- Autentikasi admin diverifikasi server-side via Supabase RPC (bukan PIN hardcoded di client).
- Aset gambar memakai WebP (`01.webp`–`50.webp`) + cache Service Worker (`sw.js`) agar hemat bandwidth dan tahan gangguan jaringan saat lomba.
- Kontrol room tunggal & multi-room disatukan di `admin.html` untuk menghindari duplikasi logika.
Jangan disentuh:
- Penamaan & urutan `tbs/01.webp`–`50.webp` (terikat ke ID soal di database).
- `docs/SUPABASE_MIGRATION.sql` yang sudah diterapkan di Supabase produksi (perubahan skema harus lewat migrasi terkoordinasi dan konfirmasi user).
- Original `felich-dev-kit` di luar repo ini.
