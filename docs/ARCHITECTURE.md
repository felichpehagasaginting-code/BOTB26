# Arsitektur Sistem & Backend (`ARCHITECTURE.md`)

Dokumentasi teknis mengenai struktur frontend, integrasi **Supabase**, sinkronisasi waktu, pemulihan data lokal, sistem transisi UI, dan routing **Vercel**.

---

## 1. Struktur Frontend (Single-File Architecture)

Aplikasi dibangun tanpa *build step* (Vanilla HTML, CSS, dan JavaScript ES6+) agar ringan, cepat di-deploy, dan mudah dimodifikasi:

- **[`BOTB.html`](../BOTB.html)**:
  - **Views (`.v`)**: `#v-menu` (Menu Utama), `#v-math` (Babak 2 — MPM), `#v-recall` (Babak 4 — Sawit Recall), dan `#v-track` (Babak 5 — Number Track).
  - **Sub-fase Sawit Recall (`showSw`)**: `#swSetup`, `#swHostDash`, `#swTeamLobby`, `#swMem`, `#swPlay`, `#swRes`, `#swRank`.
  - **Lightbox Gambar (`#imgLb`)**: Mendukung zoom `1×`–`4×`, *pointer drag pan*, navigasi `←`/`→`, dan tombol `🔍` (`.zbtn`) non-destruktif di `#swPool` dan `#swSlots`.
- **[`admin.html`](../admin.html)**:
  - **Views**: `#loginView` (autentikasi Kode Room + PIN Panitia) dan `#dashView`.
  - **Tabs (`#dashView`)**: `#tabRoom` (Kontrol Sawit Recall terpadu dengan *Target Aksi* Room Ini / Semua Room serta panel Daftar Room Paralel) dan `#tabAll` (Rekap Lintas Babak).
  - **Review Jawaban (`#detailModal` + `#adminImgLb`)**: Perbandingan 50 slot *side-by-side* dengan filter status (`Semua`, `Salah`, `Kosong`, `Benar`) dan zoom gambar.

---

## 2. Sistem Transisi & Aksesibilitas

Seluruh perpindahan menu, sub-fase, tab, modal, dan toast menggunakan properti *compositor-friendly* (`transform` dan `opacity`) dengan kurva `cubic-bezier(0.22, 1, 0.36, 1)`:

- **View & Panel (`revealPanel`)**: Kelas `.anim-in` menjalankan `@keyframes viewIn` (`260ms` fade + `translate3d(0, 10px, 0) → 0`). Pada `#v-menu`, kartu game diberi *stagger* `45ms`.
- **Modal (`openModal` / `closeModal`)**: Mengatur atribut `hidden` dan kelas `.open` menggunakan *double `requestAnimationFrame`* agar transisi `scale(0.95) → 1` dan `opacity` berjalan mulus saat buka maupun tutup.
- **Toast (`toast`)**: Animasi *slide-up* dan *fade* via kelas `.show`.
- **Aksesibilitas (`prefers-reduced-motion`)**: Kedua file menyertakan `@media (prefers-reduced-motion: reduce)` yang menonaktifkan animasi/transisi dan mempercepat *timeout* penutupan modal menjadi `0ms`.

---

## 3. Integrasi Backend Supabase

Project terhubung ke Supabase (`https://ceeguksohitnqksfksdw.supabase.co`) melalui `supabase-js` v2.

### Tabel Database

| Tabel | Peran Utama |
| :--- | :--- |
| `botb_rooms` | Menyimpan status room (`code`, `host_pin`, `phase`: `lobby` / `mem` / `recall` / `done`, serta timestamp `phase_end_at`). |
| `botb_submissions` | Menyimpan daftar tim resmi per room (`team_name`, `team_color`, `is_joined`, `is_active`), progres slot (`slots` array 50 elemen, `filled_count`, `current_round`, `round_scores`), skor total (`score`), dan waktu submit server (`submitted_at`). |
| `botb_round_results` | Menyimpan rekap skor lintas babak (`room_code`, `round_key`: `mpm`/`nt`, `team_name`, `score`) dari mode Proyektor Babak 2 & Babak 5. |

### Fungsi RPC Supabase

| RPC | Pemanggil | Fungsi |
| :--- | :--- | :--- |
| `get_botb_server_time` | `BOTB.html`, `admin.html` | Menghitung *offset* jam antara klien dan server Postgres (`state.offset`) agar countdown timer seragam di semua perangkat. |
| `start_botb_phase` | `BOTB.html`, `admin.html` | Mengubah fase room (`mem`, `recall`, `done`) dengan durasi tertentu (`p_duration_sec`) yang divalidasi oleh `p_pin`. |
| `admin_extend_phase` | `admin.html` | Menambah durasi fase aktif (`p_add_sec: 60` untuk `+1 mnt`) ke seluruh device peserta. |
| `admin_reset_room` | `admin.html` | Mereset room kembali ke fase `lobby` dan membersihkan progres ronde. |
| `admin_register_team` | `admin.html` | Mendaftarkan tim resmi beserta warna penanda (`p_team_color`). |
| `admin_remove_team` | `admin.html` | Menghapus/menonaktifkan tim dari room aktif. |
| `sync_botb_round_progress` | `BOTB.html` | Menyimpan progres per ronde Sawit Recall (`p_round`, `p_round_scores`, `p_slots`, `p_filled_count`, `p_score`). |
| `submit_botb_recall` | `BOTB.html` | Finalisasi submit 50 slot Sawit Recall peserta ke server Postgres (`submitted_at` dicatat server untuk *tie-break*). |

### Realtime & Polling Fallback
- Kedua halaman berlangganan channel `postgres_changes` pada `botb_rooms` dan `botb_submissions` (serta `botb_round_results` di `admin.html`).
- `admin.html` menjalankan *polling fallback* setiap `5000ms` (`state.pollIv`) agar klasemen tetap mutakhir meskipun koneksi WebSocket sempat terputus.

---

## 4. Pemulihan Lokal (`localStorage`)

Untuk mencegah kehilangan progres jika browser peserta atau proyektor ter-refresh tidak sengaja:
- `botb_sw_recovery_v1`: Menyimpan state Sawit Recall aktif (`room`, `team`, `round`, `roundScores`, `slots`, `pool`).
- `botb_proj_state_v1`: Menyimpan sesi berjalan Proyektor untuk Babak 2 (`math`) dan Babak 5 (`nt`), lengkap dengan tombol **Lanjutkan Sesi** / **Hapus**.

---

## 5. Routing & Caching (`vercel.json`)

Konfigurasi pada [`vercel.json`](../vercel.json):
- **Rewrites**:
  - `/` → `/BOTB.html`
  - `/admin` → `/admin.html`
- **Cache-Control**:
  - `/tbs/(.*)` dan `/audio/(.*)` di-cache dengan `public, max-age=31536000, immutable` agar pemuatan 50 gambar TBS dan file audio berlangsung instan di perangkat peserta.
