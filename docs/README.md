# BOTB26 — Battle of the Brain

**BOTB26** adalah aplikasi web kompetisi interaktif berbasis browser untuk acara *Battle of the Brain*, yang terdiri dari halaman peserta/proyektor (`BOTB.html`) dan dashboard kontrol panitia real-time (`admin.html`).

---

## Ringkasan Fitur Utama

| Komponen | File Utama | Fungsi |
| :--- | :--- | :--- |
| **Aplikasi Peserta & Proyektor** | [`BOTB.html`](../BOTB.html) | Menu utama, Babak 2 (*Mental Palm Math*), Babak 4 (*Sawit Recall* real-time dengan zoom lightbox), dan Babak 5 (*Number Track*). |
| **Dashboard Admin / Panitia** | [`admin.html`](../admin.html) | Manajemen room & tim (hingga 15 room), kontrol fase real-time, klasemen live, perbandingan jawaban *side-by-side*, ekspor CSV/Print, dan rekap lintas babak. |
| **Konfigurasi Hosting** | [`vercel.json`](../vercel.json) | *URL rewrites* (`/` → `/BOTB.html`, `/admin` → `/admin.html`) dan header *immutable cache* untuk aset `/tbs/` dan `/audio/`. |
| **Aset Gambar TBS** | [`tbs/`](../tbs/) | 50 gambar Tandan Buah Segar (TBS) kelapa sawit sesuai urutan resmi `GAMES SAWIT RECALL.docx`. |
| **Aset Audio** | [`audio/jawaban-benar.mp3`](../audio/jawaban-benar.mp3) | Efek suara resmi "Jawaban Benar" untuk seluruh babak (dengan *fallback* Web Audio API). |

---

## Arsitektur Singkat

```mermaid
flowchart LR
    Admin["Panitia (/admin)"] -->|RPC & Realtime| SB[("Supabase\nPostgres + Realtime")]
    Player["Peserta & Proyektor (/)"] -->|Subscribe & Submit| SB
    Vercel["Vercel Static CDN"] -->|Serves HTML & Immutable Assets| Admin
    Vercel -->|Serves HTML & Immutable Assets| Player
```

---

## Daftar Dokumentasi

1. [**Arsitektur & Backend (`ARCHITECTURE.md`)**](./ARCHITECTURE.md) — Struktur aplikasi, tabel & RPC Supabase, sinkronisasi jam server, *localStorage recovery*, sistem transisi, dan konfigurasi `vercel.json`.
2. [**Panduan Peserta & Proyektor (`USER_GUIDE_PARTICIPANT.md`)**](./USER_GUIDE_PARTICIPANT.md) — Cara masuk room, aturan & shortcut keyboard Babak 2 (MPM), Babak 4 (Sawit Recall + Zoom Lightbox), dan Babak 5 (Number Track).
3. [**Panduan Admin & Panitia (`USER_GUIDE_ADMIN.md`)**](./USER_GUIDE_ADMIN.md) — Login PIN, pendaftaran tim massal/QR, kontrol fase live, mode Multi-Room (15 room), perbandingan jawaban *side-by-side*, dan rekap lintas babak.
4. [**Aset Media & Audio (`ASSETS_AND_MEDIA.md`)**](./ASSETS_AND_MEDIA.md) — Daftar urutan 50 gambar Sawit Recall, integrasi audio `jawaban-benar.mp3`, dan *cache policy*.
5. [**Deployment & Troubleshooting (`DEPLOYMENT_AND_TROUBLESHOOTING.md`)**](./DEPLOYMENT_AND_TROUBLESHOOTING.md) — Alur deploy Vercel, checklist verifikasi, dan solusi kendala umum di lapangan.
