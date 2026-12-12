# Panduan Peserta & Proyektor (`USER_GUIDE_PARTICIPANT.md`)

Panduan penggunaan aplikasi utama [`BOTB.html`](../BOTB.html) (diakses di `/`) untuk **Peserta** maupun **Operator Proyektor**.

---

## 1. Navigasi Umum, PWA, & Perlindungan Sesi

- **Header Atas**:
  - **Logo BOTB**: Kembali ke Menu Utama (memunculkan konfirmasi jika ada babak berjalan).
  - **Status Koneksi (`Realtime` / `Polling` / `Offline`)**: Muncul otomatis saat masuk room agar peserta langsung tahu bila koneksi Wi-Fi terputus.
  - **Tombol Bantuan (`?`)**, **Admin**, **Tema (Terang/Gelap)**, dan **Audio (Mute/Unmute)**.
- **Mode Layar Penuh (PWA)**: Peserta di ponsel/tablet dapat memilih **Add to Home Screen / Install App** dari menu browser agar tampilan bebas *address bar* dan aset 50 foto tersimpan di cache lokal.
- **Proteksi Layar & Tab Aktif**:
  - Selama Fase Hafal dan Fase Recall berlangsung, **Screen Wake Lock** aktif otomatis untuk mencegah layar perangkat terkunci sendiri (*auto-sleep*).
  - Peringatan penutupan tab (`beforeunload`) mencegah peserta tidak sengaja menutup browser di tengah pengerjaan.
- **Deep-Link Proyektor & Room**:
  - `/?view=math&room=KODE` → Langsung membuka Babak 3 (MPM).
  - `/?view=track&room=KODE` → Langsung membuka Babak 5 (Number Track).
  - `/?room=KODE&team=NAMA_TIM` → Langsung masuk ke Lobby tim pada Babak 4 (Sawit Recall).

---

## 2. Babak 3 — Mathematic Puzzle Memories (MPM)

Digunakan pada layar proyektor/moderator dengan konfigurasi default:
- **Waktu per giliran**: `25 detik` (`CFG.mpmTurn`)
- **Jeda antar giliran**: `3 detik` (`CFG.mpmJeda`)
- **Batas sesi**: `45 menit` (`CFG.mpmSession`)

| Shortcut | Fungsi |
| :--- | :--- |
| `Enter` | Memulai/melanjutkan giliran saat siap. |
| `Spasi` | Jeda (*Pause*) / Lanjut (*Resume*) timer. |
| `Esc` | Menutup modal atau membatalkan aksi. |

---

## 3. Babak 4 — Sawit Recall (Peserta)

### A. Masuk ke Ruang Tunggu (Lobby)
1. Buka link tim yang dibagikan panitia atau scan **QR Code** (atau pilih nama tim dari daftar pada portal room).
2. Di layar Lobby, tunggu indikator preload mencapai **`50/50 foto TBS siap di cache!`** dan klik **Tes Suara** untuk mengaktifkan izin audio browser.
3. Tunggu panitia memulai fase — layar peserta berpindah otomatis secara *real-time*.

### B. Fase Hafal (`25 menit` default)
- Seluruh 50 gambar TBS (WebP) ditampilkan berurutan (`#1`–`#50`) pada `#swMemGrid`.
- Jika panitia menekan **Jeda Timer**, banner kuning *"Timer sedang dijeda oleh panitia"* akan tampil dan waktu berhenti sementara hingga dilanjutkan.
- **Preview & Zoom Gambar**:
  - Klik tile gambar mana saja untuk membuka **Lightbox Preview (`#imgLb`)** (`1×`–`4×`, *drag pan*, klik ganda `1×` ↔ `2.5×`, panah `←`/`→`, `Esc` tutup).

### C. Fase Recall (`15 menit` default, 5 Ronde × 10 Slot)
- Susun gambar acak di panel kanan (`#swPool`) ke slot `#1`–`#50` di panel kiri (`#swSlots`). Hanya 10 slot pada ronde aktif yang terbuka setiap ronde (`Ronde 1/5` s.d. `Ronde 5/5`).
- **Cara Mengisi & Menukar Slot**:
  1. **Klik-lalu-Klik**: Klik gambar di pool kanan, lalu klik slot tujuan di kiri.
  2. **Tukar Posisi**: Klik dua slot terisi untuk menukar isi keduanya.
  3. **Drag & Drop**: Seret gambar dari pool ke slot, antar slot, atau kembali ke pool.
  4. **Preview Zoom Non-Destruktif (`🔍`)**: Klik ikon `🔍` di pojok kanan atas tile untuk memperbesar foto tanpa memindahkan gambar.
  5. **Kosongkan Ronde**: Mengembalikan seluruh 10 slot pada ronde aktif ke pool.
- **Submit & Auto-Retry**: Saat klik **Submit Ronde X** atau submit akhir, sistem otomatis mencoba ulang hingga 4 kali bila koneksi venue sempat tersendat, sambil tetap mengamankan progres di `localStorage`.

---

## 4. Babak 5 — Number Track

Digunakan pada layar proyektor/moderator (`3 menit` per soal, `CFG.ntPerQ`), dilengkapi soal cadangan (*tie-break*) jika terjadi skor seri.

| Shortcut | Fungsi |
| :--- | :--- |
| `Spasi` | Membuka target angka / Jeda timer. |
| `1` – `4` | Memilih tim yang menekan bel (*buzzer*) terlebih dahulu. |
| `Enter` | Memeriksa / mengonfirmasi jawaban. |
| `Esc` | Membatalkan pilihan kotak. |
