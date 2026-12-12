# BOTB26 — Battle of the Brain

**BOTB26** adalah aplikasi web kompetisi interaktif berbasis browser (PWA-ready) untuk acara *Battle of the Brain*, terdiri dari aplikasi peserta & proyektor ([`BOTB.html`](../BOTB.html)) serta dashboard kontrol panitia real-time ([`admin.html`](../admin.html)).

---

## Ringkasan Fitur & Komponen

| Komponen | File Utama | Fungsi |
| :--- | :--- | :--- |
| **Aplikasi Peserta & Proyektor** | [`BOTB.html`](../BOTB.html) | Menu utama, Babak 3 (*Mathematic Puzzle Memories*), Babak 4 (*Sawit Recall* real-time dengan zoom lightbox, Wake Lock, auto-retry submit, & sinkronisasi jeda timer), serta Babak 5 (*Number Track*). |
| **Dashboard Admin / Panitia** | [`admin.html`](../admin.html) | Autentikasi server-side (`itonly`), kontrol terpadu 1 room / multi-room, durasi fase kustom, Jeda/Lanjutkan timer, `+ Room Baru` / `Hapus Room`, klasemen live, perbandingan jawaban *side-by-side*, serta ekspor CSV/Print (Babak 4 & Rekap Lintas Babak). |
| **Konfigurasi Bersama** | [`shared.js`](../shared.js) | Satu sumber kebenaran (*single source of truth*) untuk konfigurasi Supabase, 50 path gambar WebP (`TBS_IMGS`), palet warna tim, dan fungsi sanitasi XSS `esc()`. |
| **PWA & Caching Offline** | [`manifest.json`](../manifest.json), [`sw.js`](../sw.js), [`icon.svg`](../icon.svg) | Mendukung instalasi mode layar penuh (*standalone*) dan caching *Cache-First* untuk aset `/tbs/` & `/audio/`. |
| **Konfigurasi Hosting** | [`vercel.json`](../vercel.json) | *URL rewrites* (`/` → `/BOTB.html`, `/admin` → `/admin.html`) dan header `Cache-Control` optimal untuk aset statis & Service Worker. |
| **Aset Gambar TBS** | [`tbs/`](../tbs/) | 50 gambar Tandan Buah Segar (TBS) format **WebP** (`01.webp`–`50.webp`, total `1,59 MB`) sesuai urutan resmi `GAMES SAWIT RECALL.docx`. |
| **Aset Audio** | [`audio/jawaban-benar.mp3`](../audio/jawaban-benar.mp3) | Efek suara resmi "Jawaban Benar" untuk seluruh babak (dengan *fallback* Web Audio API). |

---

## Arsitektur Singkat

```mermaid
flowchart LR
    Admin["Panitia (/admin)"] -->|RPC & Realtime| SB[("Supabase\nPostgres + Realtime")]
    Player["Peserta & Proyektor (/)"] -->|Subscribe, Wake Lock & Auto-Retry| SB
    Vercel["Vercel Static CDN"] -->|HTML, shared.js, PWA, WebP| Admin
    Vercel -->|HTML, shared.js, PWA, WebP| Player
```

---

## Daftar Dokumentasi

1. [**Arsitektur & Backend (`ARCHITECTURE.md`)**](./ARCHITECTURE.md) — Struktur *single-file* + `shared.js`, tabel & RPC Supabase, keamanan PIN server-side, sanitasi XSS, Wake Lock, Auto-Retry, PWA, dan konfigurasi `vercel.json`.
2. [**Migrasi SQL Supabase (`SUPABASE_MIGRATION.sql`)**](./SUPABASE_MIGRATION.sql) — Skrip SQL idempoten untuk mengaktifkan RPC autentikasi (`itonly`), Pause/Resume Timer, dan Hapus Room.
3. [**Panduan Admin & Panitia (`USER_GUIDE_ADMIN.md`)**](./USER_GUIDE_ADMIN.md) — Login (`itonly`), pendaftaran tim/QR, kontrol fase terpadu (1 room / semua room), durasi kustom, Jeda/Lanjutkan, manajemen room, perbandingan jawaban *side-by-side*, dan ekspor Rekap Lintas Babak.
4. [**Panduan Peserta & Proyektor (`USER_GUIDE_PARTICIPANT.md`)**](./USER_GUIDE_PARTICIPANT.md) — Cara masuk room, mode PWA layar penuh, Wake Lock, status koneksi, aturan & shortcut keyboard Babak 3, Babak 4, dan Babak 5.
5. [**Aset Media & Audio (`ASSETS_AND_MEDIA.md`)**](./ASSETS_AND_MEDIA.md) — Daftar 50 aset gambar WebP Sawit Recall, integrasi audio `jawaban-benar.mp3`, dan kebijakan cache Vercel + Service Worker.
6. [**Deployment & Troubleshooting (`DEPLOYMENT_AND_TROUBLESHOOTING.md`)**](./DEPLOYMENT_AND_TROUBLESHOOTING.md) — Alur deploy Vercel, langkah migrasi SQL, checklist verifikasi, dan solusi kendala di lapangan.
