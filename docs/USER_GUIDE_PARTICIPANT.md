# Panduan Peserta & Proyektor (`USER_GUIDE_PARTICIPANT.md`)

Panduan penggunaan aplikasi utama [`BOTB.html`](../BOTB.html) (dapat diakses di `/`) untuk **Peserta** maupun **Operator Proyektor**.

---

## 1. Navigasi Umum & Pengaturan

- **Header Atas**:
  - **Logo BOTB**: Kembali ke Menu Utama (memunculkan konfirmasi jika ada babak yang sedang berjalan).
  - **Tombol Tema (Bulan/Matahari)**: Beralih antara mode Terang (*Light*) dan Gelap (*Dark*).
  - **Tombol Audio**: Mengaktifkan/membisukan efek suara.
  - **Tombol Bantuan (`?`)**: Membuka modal *Panduan Cepat BOTB*.
- **Deep-Link Proyektor & Room**:
  - `/?view=math&room=KODE` → Langsung membuka Babak 2 (MPM).
  - `/?view=track&room=KODE` → Langsung membuka Babak 5 (Number Track).
  - `/?room=KODE&team=NAMA_TIM` → Langsung masuk ke Lobby tim pada Babak 4 (Sawit Recall).

---

## 2. Babak 2 — Mental Palm Math (MPM)

Digunakan pada layar proyektor/moderator dengan konfigurasi default:
- **Waktu per giliran**: `25 detik` (`CFG.mpmTurn`)
- **Jeda antar giliran**: `3 detik` (`CFG.mpmJeda`)
- **Batas sesi**: `45 menit` (`CFG.mpmSession`)

### Shortcut Keyboard MPM
| Tombol | Fungsi |
| :--- | :--- |
| `Enter` | Memulai/melanjutkan giliran saat siap. |
| `Spasi` | Jeda (*Pause*) / Lanjut (*Resume*) timer. |
| `Esc` | Menutup modal atau membatalkan aksi. |

---

## 3. Babak 4 — Sawit Recall (Peserta)

### A. Masuk ke Ruang Tunggu (Lobby)
1. Buka link tim yang dibagikan panitia atau scan **QR Code** (bisa juga pilih nama tim dari daftar pada portal room).
2. Di layar Lobby, klik tombol **Test Audio** untuk memastikan izin *autoplay* audio browser aktif sebelum lomba dimulai.
3. Tunggu panitia memulai fase — layar peserta akan berpindah otomatis secara *real-time*.

### B. Fase Hafal (`25 menit` default)
- Seluruh 50 gambar TBS ditampilkan berurutan (`#1`–`#50`) pada `#swMemGrid`.
- **Preview & Zoom Gambar**:
  - Klik tile gambar mana saja untuk membuka **Lightbox Preview (`#imgLb`)**.
  - Gunakan tombol `+` / `−` / `1×`, *scroll* mouse, atau **klik ganda** (`1×` ↔ `2.5×`) untuk memperbesar detail foto hingga `4×`.
  - Saat gambar diperbesar (`> 1×`), seret (*drag*) gambar untuk menggeser area pandang (*pan*).
  - Gunakan tombol `← Sebelumnya` / `Berikutnya →` (atau tombol panah keyboard `←` / `→`) untuk berpindah foto, dan `Esc` atau `✕` untuk menutup preview.

### C. Fase Recall (`15 menit` default, 5 Ronde × 10 Slot)
- Susun gambar acak di panel kanan (`#swPool`) ke slot `#1`–`#50` di panel kiri (`#swSlots`). Hanya 10 slot pada ronde aktif yang terbuka setiap ronde (`Ronde 1/5` s.d. `Ronde 5/5`).
- **Cara Mengisi & Menukar Slot**:
  1. **Klik-lalu-Klik**: Klik gambar di pool kanan, lalu klik slot tujuan di kiri.
  2. **Tukar Posisi**: Klik dua slot yang sudah terisi untuk menukar isi keduanya.
  3. **Drag & Drop**: Seret gambar langsung dari pool ke slot, antar slot, atau kembalikan dari slot ke pool.
  4. **Preview Zoom Non-Destruktif**: Klik ikon **`🔍`** di pojok kanan atas tile pool maupun slot terisi untuk memperbesar foto tanpa tidak sengaja memilih atau memindahkan gambar.
  5. **Kosongkan Ronde**: Mengembalikan seluruh 10 slot pada ronde aktif ke pool.
- Klik **Submit Ronde X** untuk menyimpan progres ronde ke server dan lanjut ke ronde berikutnya (waktu habis akan melakukan submit otomatis).

---

## 4. Babak 5 — Number Track

Digunakan pada layar proyektor/moderator (`3 menit` per soal, `CFG.ntPerQ`), dilengkapi soal cadangan (*tie-break*) jika terjadi skor seri.

### Shortcut Keyboard Number Track
| Tombol | Fungsi |
| :--- | :--- |
| `Spasi` | Membuka target angka / Jeda timer. |
| `1` – `4` | Memilih tim yang menekan bel (*buzzer*) terlebih dahulu. |
| `Enter` | Memeriksa / mengonfirmasi jawaban. |
| `Esc` | Membatalkan pilihan kotak. |
