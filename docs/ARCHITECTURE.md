# Arsitektur Sistem & Backend (`ARCHITECTURE.md`)

Dokumentasi teknis mengenai struktur frontend, modul bersama [`shared.js`](../shared.js), integrasi **Supabase**, keamanan & sanitasi, reliabilitas jaringan, PWA, serta routing **Vercel**.

---

## 1. Struktur Frontend (Zero-Build Architecture)

Aplikasi dibangun tanpa *build step* (Vanilla HTML, CSS, dan JavaScript ES6+) agar ringan, cepat di-deploy, dan mudah dipelihara:

- **[`shared.js`](../shared.js)** (`window.BOTB_SHARED`):
  - Menyimpan konfigurasi Supabase (`SB_URL`, `SB_KEY`), daftar 50 aset WebP (`TBS_IMGS`), palet warna tim (`COLORS`), dan fungsi sanitasi HTML `esc()` agar tidak ada duplikasi antar halaman.
- **[`BOTB.html`](../BOTB.html)**:
  - **Views (`.v`)**: `#v-menu` (Menu Utama), `#v-math` (Babak 3 — MPM), `#v-recall` (Babak 4 — Sawit Recall), dan `#v-track` (Babak 5 — Number Track).
  - **Sub-fase Sawit Recall (`showSw`)**: `#swSetup`, `#swHostDash`, `#swTeamLobby`, `#swMem`, `#swPlay`, `#swRes`, `#swRank`, ditambah `#swPauseBanner` saat timer dijeda panitia.
  - **Lightbox Gambar (`#imgLb`)**: Mendukung zoom `1×`–`4×`, *pointer drag pan*, navigasi `←`/`→`, dan tombol `🔍` (`.zbtn`) non-destruktif di `#swPool` dan `#swSlots`.
- **[`admin.html`](../admin.html)**:
  - **Views**: `#loginView` (autentikasi Kode Room + Password Admin) dan `#dashView`.
  - **Tabs (`#dashView`)**:
    - `#tabRoom` (Kontrol Sawit Recall terpadu dengan toggle **Target Aksi** `Room Ini` / `Semua Room`, input **Durasi Fase** kustom, tombol **Jeda / Lanjutkan**, serta panel *collapsible* **Daftar Room Paralel** dengan `+ Room Baru`, `+ Buat 15 Room`, dan `Hapus Room`).
    - `#tabAll` (Rekap Lintas Babak dengan ekspor `Salin`, `CSV`, dan `Cetak`).
  - **Review Jawaban (`#detailModal` + `#adminImgLb`)**: Perbandingan 50 slot *side-by-side* dengan filter status (`Semua`, `Salah`, `Kosong`, `Benar`) dan zoom gambar.

---

## 2. Keamanan & Sanitasi

- **Verifikasi Password Admin di Server**: Autentikasi admin (`itonly`) dan pengambilan daftar room menggunakan RPC `SECURITY DEFINER` (`admin_verify_or_create_room`, `admin_list_rooms`) dari [`SUPABASE_MIGRATION.sql`](./SUPABASE_MIGRATION.sql) sehingga kolom `host_pin` tidak dikirim ke browser klien. Input `#inPin` tidak lagi menyimpan nilai default terisi.
- **Proteksi XSS (`BOTB_SHARED.esc`)**: Seluruh nilai dinamis (`team_name`, `rm.code`, `team_color`, dsb.) yang disisipkan ke `innerHTML` di [`admin.html`](../admin.html) dan [`BOTB.html`](../BOTB.html) telah disanitasi.

---

## 3. Integrasi Backend Supabase

Project terhubung ke Supabase (`https://ceeguksohitnqksfksdw.supabase.co`) melalui `supabase-js` v2.

### Tabel Database

| Tabel | Peran Utama |
| :--- | :--- |
| `botb_rooms` | Menyimpan status room (`code`, `host_pin`, `phase`: `lobby`/`mem`/`recall`/`done`, `phase_ends_at`, serta kolom `is_paused` dan `paused_remaining_sec`). |
| `botb_submissions` | Menyimpan daftar tim resmi per room (`team_name`, `team_color`, `is_joined`, `is_active`), progres slot (`slots` array 50 elemen, `filled_count`, `current_round`, `round_scores`), skor total (`score`), dan waktu submit server (`submitted_at`). |
| `botb_round_results` | Menyimpan rekap skor lintas babak (`room_code`, `round_key`: `mpm`/`nt`, `team_name`, `score`) dari mode Proyektor Babak 3 & Babak 5. |

### Fungsi RPC Supabase

| RPC | Pemanggil | Fungsi |
| :--- | :--- | :--- |
| `get_botb_server_time` | `BOTB.html`, `admin.html` | Menghitung *offset* jam antara klien dan server Postgres agar countdown timer seragam di semua perangkat. |
| `admin_verify_or_create_room` | `admin.html` | Verifikasi password admin (`itonly`) di server dan membuat room jika belum ada tanpa mengekspos `host_pin`. |
| `admin_list_rooms` | `admin.html` | Mengambil daftar seluruh room panitia tanpa mengekspos `host_pin`. |
| `start_botb_phase` | `BOTB.html`, `admin.html` | Mengubah fase room (`mem`, `recall`, `done`) dengan durasi fleksibel (`p_duration_sec`). |
| `admin_pause_resume_room` | `admin.html` | Menjeda atau melanjutkan timer fase `mem`/`recall` secara tersinkronisasi di seluruh perangkat peserta. |
| `admin_extend_phase` | `admin.html` | Menambah durasi fase aktif (`+1 mnt`) ke 1 room atau seluruh room paralel. |
| `admin_reset_room` | `admin.html` | Mereset room kembali ke fase `lobby` dan membersihkan progres ronde. |
| `admin_delete_room` | `admin.html` | Menghapus room beserta seluruh submission dan rekap terkait secara aman. |
| `admin_register_team` / `admin_remove_team` | `admin.html` | Mendaftarkan dan menonaktifkan tim resmi. |
| `sync_botb_round_progress` | `BOTB.html` | Menyimpan progres per ronde Sawit Recall (dilengkapi `rpcWithRetry`). |
| `submit_botb_recall` | `BOTB.html` | Finalisasi submit 50 slot Sawit Recall ke server Postgres (dilengkapi `rpcWithRetry`). |

---

## 4. Reliabilitas Lapangan, Recovery, & PWA

- **Realtime + Polling Fallback**: Berlangganan channel `postgres_changes` pada `botb_rooms` dan `botb_submissions`, ditambah *polling fallback* (`3000ms` di peserta, `5000ms` di admin).
- **Auto-Retry Submit (`rpcWithRetry`)**: Di [`BOTB.html`](../BOTB.html), `submit_botb_recall` dan `sync_botb_round_progress` otomatis mencoba ulang hingga 4 kali dengan *exponential backoff* (`1s → 2s → 4s → 8s`) bila jaringan venue sempat terputus, disertai indikator status koneksi (`#pConnPill`).
- **Screen Wake Lock & `beforeunload` Guard**: Saat peserta berada di fase `mem`/`recall`, browser menjaga layar tetap menyala (`navigator.wakeLock.request('screen')`) dan menampilkan konfirmasi jika tab hendak ditutup.
- **Pemulihan Lokal (`localStorage`)**:
  - `botb_sw_recovery_v1`: Menyimpan state Sawit Recall aktif (`room`, `team`, `round`, `roundScores`, `slots`, `pool`).
  - `botb_proj_state_v1`: Menyimpan sesi berjalan Proyektor Babak 3 & Babak 5.
- **PWA (`manifest.json` + `sw.js`)**:
  - Mendukung mode *standalone* (*Add to Home Screen*) agar layar HP lebih lega.
  - Service Worker [`sw.js`](../sw.js) memakai strategi **Cache-First** untuk `/tbs/*.webp` & `/audio/*` dan **Network-First** untuk HTML/JS.

---

## 5. Routing & Caching (`vercel.json`)

Konfigurasi pada [`vercel.json`](../vercel.json):
- **Rewrites**: `/` → `/BOTB.html`, `/admin` → `/admin.html`.
- **Headers**:
  - `/tbs/(.*)` dan `/audio/(.*)` → `public, max-age=31536000, immutable`.
  - `/sw.js` → `no-cache, no-store, must-revalidate`.
