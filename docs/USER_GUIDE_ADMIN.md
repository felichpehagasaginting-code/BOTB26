# Panduan Admin & Panitia (`USER_GUIDE_ADMIN.md`)

Panduan lengkap penggunaan Dashboard Panitia [`admin.html`](../admin.html) (diakses melalui `/admin`).

---

## 1. Login & Keamanan Sesi

1. Buka `/admin`, masukkan **Kode Room** (default `BOTB26`) dan **Password / PIN Panitia** (`itonly`).
2. Jika room belum ada di database, sistem otomatis membuat room baru.
3. Sesi login tersimpan di `sessionStorage` (`botb_admin`) sehingga tidak langsung logout saat tab di-refresh.
4. Header menyediakan indikator koneksi (`Realtime`), tombol **Panduan (`?`)**, **Proyektor Babak 2**, **Proyektor Babak 5**, **Tema**, dan **Keluar**.

> [!NOTE]
> Pastikan skrip [`docs/SUPABASE_MIGRATION.sql`](./SUPABASE_MIGRATION.sql) sudah dijalankan sekali di **Supabase SQL Editor** agar verifikasi PIN server-side (`itonly`), tombol **Jeda/Lanjutkan**, dan **Hapus Room** berjalan penuh via RPC.

---

## 2. Pendaftaran Tim & Distribusi Link

Di tab **Kontrol Sawit Recall (`#tabRoom`)**:
- **Tambah Satu Tim**: Ketik nama tim lalu klik **+ Tambah** (atau tekan `Enter`).
- **Tambah Massal (`+ Banyak Tim`)**: Daftarkan banyak tim sekaligus (satu nama per baris), dilengkapi preset **Isi Tim 1–15**.
- **Distribusi ke Peserta**:
  - **Salin Link**: Menyalin URL langsung (`/?room=KODE&team=TIM`).
  - **QR**: Membuka modal QR Code siap scan untuk perangkat peserta.
  - **Hapus (`✕`)**: Mengeluarkan/menonaktifkan tim dengan konfirmasi aman.

---

## 3. Kontrol Fase Terpadu (1 Room & Multi-Room)

Semua kontrol fase kini berada di satu panel terpadu di `#tabRoom`:

- **Target Aksi (`Room Ini` / `Semua Room`)**:
  - Pilih **`Room Ini`** untuk mengontrol room yang sedang aktif saja.
  - Pilih **`Semua Room`** untuk menjalankan aksi secara serentak ke seluruh room paralel (dengan modal konfirmasi pengaman).
- **Durasi Fase Fleksibel**:
  - Ubah angka menit pada input **Hafal** (default `25` mnt) dan **Recall** (default `15` mnt) kapan saja — ideal untuk sesi gladi resik atau penyesuaian jadwal di hari-H.

| Tombol | Aksi (Berlaku Sesuai Target Aksi) |
| :--- | :--- |
| **1. Mulai Fase Hafal** | Memindahkan peserta dari Lobby ke Fase Hafal (`mem`) sesuai durasi menit yang diisi. |
| **2. Lanjut Recall** | Memindahkan peserta ke Fase Recall (`recall`) 5 ronde sesuai durasi menit yang diisi. |
| **3. Akhiri Babak** | Mengakhiri babak (`done`) dan mengunci hasil akhir. |
| **Jeda / Lanjutkan** | Membekukan timer di seluruh perangkat peserta (`PAUSED`) dan melanjutkannya kembali dari sisa waktu yang sama. |
| **+1 mnt** | Menambah waktu `60 detik` pada fase berjalan. |
| **Reset ke Lobby** | Mengembalikan room ke fase `lobby` dan mengosongkan progres ronde. |
| **Layar Proyektor** | Mengaktifkan `body.proj-mode` (menyembunyikan kontrol admin agar rapi ditampilkan ke layar panggung). |

---

## 4. Manajemen Room Paralel

Panel *collapsible* **Daftar Room Paralel (PIN Sama)** berada tepat di bawah panel kontrol utama:
- **`+ Room Baru`**: Membuat dan langsung membuka 1 room baru tanpa perlu logout.
- **`+ Buat 15 Room (ROOM-01..15)`**: Membuat 15 room sekaligus lengkap dengan 1 tim default per room.
- **Kartu Room**: Menampilkan fase aktif, jumlah tim/siap/submit, tombol **Pilih Room** (langsung berpindah room di tab yang sama), **Salin Link**, dan tombol **`✕` (Hapus Room)** untuk membersihkan room sisa uji coba.

---

## 5. Monitoring Live & Perbandingan Jawaban *Side-by-Side*

- **Monitoring Klasemen Live**: Diurutkan otomatis berdasarkan **skor tertinggi** dan **waktu submit server tercepat** (`submitted_at`), mendukung toggle **Grid 3-Kolom**, pencarian, filter status, serta ekspor **Salin**, **CSV**, dan **Cetak**.
- **Perbandingan Jawaban *Side-by-Side* (`#detailModal`)**: Klik **Lihat Hasil** pada tim mana saja untuk melihat:
  1. **Grid 50 Slot** (Hijau = Benar, Merah = Salah, Putus-putus = Kosong) yang bisa diklik untuk melompat ke baris detail.
  2. **Statistik & Filter** (`Semua`, `Salah`, `Kosong`, `Benar`).
  3. **Tabel Side-by-Side** (Jawaban Tim vs Status Indikator vs Kunci Urutan Benar Docs) lengkap dengan **Zoom Preview (`1×`–`4×`)**.

---

## 6. Tab Rekap Lintas Babak (`#tabAll`)

- Mengakumulasikan skor dari **Babak 2 (MPM)**, **Babak 4 (Sawit Recall)**, dan **Babak 5 (Number Track)** secara otomatis per tim.
- Dilengkapi tombol **Salin**, **CSV** (`botb-<room>-rekap-lintas-babak.csv`), **Cetak**, dan **Muat Ulang** untuk kebutuhan berita acara penjurian.
