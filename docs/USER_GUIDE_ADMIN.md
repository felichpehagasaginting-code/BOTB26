# Panduan Admin & Panitia (`USER_GUIDE_ADMIN.md`)

Panduan lengkap penggunaan Dashboard Panitia [`admin.html`](../admin.html) (diakses melalui `/admin`).

---

## 1. Login & Manajemen Room

1. Buka `/admin`, masukkan **Kode Room** (default `BOTB26`) dan **PIN Panitia**.
2. Jika room belum ada di database, sistem otomatis membuat room baru dengan PIN tersebut.
3. Sesi login tersimpan di `sessionStorage` (`botb_admin`) sehingga tidak langsung logout saat refresh tab.
4. Header menyediakan tombol cepat **Proyektor Babak 2** (`/?view=math&room=...`), **Proyektor Babak 5** (`/?view=track&room=...`), **Panduan (`?`)**, **Tema**, dan **Keluar**.

---

## 2. Pendaftaran Tim & Distribusi Link

Di tab **Kontrol Sawit Recall (`#tabRoom`)**:
- **Tambah Satu Tim**: Ketik nama tim pada input lalu klik **+ Tambah** (atau tekan `Enter`).
- **Tambah Massal (`+ Banyak Tim`)**: Membuka `#bulkModal` untuk mendaftarkan banyak tim sekaligus (satu nama per baris), dilengkapi tombol preset **Isi 15 Tim (`Tim 1`–`Tim 15`)**.
- **Distribusi ke Peserta**:
  - **Salin Link**: Menyalin URL langsung (`/?room=KODE&team=TIM`).
  - **QR**: Membuka `#qrModal` berisi QR Code untuk di-scan peserta.
  - **Hapus (`✕`)**: Mengeluarkan/menonaktifkan tim dengan konfirmasi aman.

---

## 3. Kontrol Fase Real-Time

Setiap tombol kontrol di panel atas langsung mengubah status room di Postgres dan memindahkan layar seluruh tim peserta secara *real-time*:

| Tombol | Aksi |
| :--- | :--- |
| **1. Mulai Fase Hafal (25 mnt)** | Memindahkan seluruh peserta dari Lobby ke Fase Hafal (`mem`). |
| **2. Lanjut Recall (15 mnt)** | Memindahkan seluruh peserta ke Fase Recall (`recall`) 5 ronde. |
| **3. Akhiri Babak** | Mengakhiri babak (`done`) dan mengunci hasil akhir. |
| **+1 mnt** | Menambah waktu `60 detik` pada fase berjalan di semua perangkat peserta. |
| **Reset Room ke Lobby** | Mengembalikan room ke fase `lobby` dan mereset progres. |
| **Layar Proyektor** | Mengaktifkan `body.proj-mode` (menyembunyikan kontrol admin agar aman ditampilkan ke proyektor). |

---

## 4. Monitoring Live & Perbandingan Jawaban *Side-by-Side*

### Monitoring Klasemen Live
- Menampilkan peringkat tim berdasarkan **skor tertinggi** dan **waktu submit server tercepat** (`submitted_at`).
- Tersedia toggle **Grid 3-Kolom / Tampilan List** agar nyaman memantau hingga 15 tim sekaligus.
- Tersedia tombol **Salin**, **CSV** (ekspor `botb-<room>-sawit-recall.csv`), dan **Cetak** (`window.print()`).

### Perbandingan Jawaban *Side-by-Side* (`#detailModal`)
Klik tombol **Lihat Hasil** pada baris tim (status `SUBMITTED` atau progres berjalan) untuk membuka modal detail:
1. **Grid Ringkasan 50 Slot (`.rv-grid`)**: Hijau = Benar, Merah = Salah, Putus-putus = Kosong. Klik kotak mana saja untuk langsung melompat (*scroll & flash*) ke barisnya.
2. **Statistik & Filter (`#dtFilters`)**: Menampilkan hitungan `Total: 50`, `✓ Benar`, `✗ Salah`, `○ Kosong`, dengan filter cepat **`Semua (50)`**, **`Salah`**, **`Kosong`**, dan **`Benar`**.
3. **Tabel Side-by-Side (`#dtCompareList`)**:
   - **Kolom Kiri**: Jawaban Tim (thumbnail + nomor gambar yang dipilih tim).
   - **Kolom Tengah**: Status Indikator (`✓ Benar`, `✗ Salah — Tim pilih Gambar #X — seharusnya #Y`, atau `○ Kosong`).
   - **Kolom Kanan**: Kunci Urutan Benar sesuai dokumen resmi `GAMES SAWIT RECALL.docx` (`Docs #1`–`#50`).
4. **Zoom Preview (`#adminImgLb`)**: Klik thumbnail di kolom jawaban tim maupun kunci Docs untuk memperbesar gambar (`1×`–`4×`, *drag pan*, `Esc` tutup).

---

## 5. Multi-Room (15 Room) & Rekap Lintas Babak

- **Kontrol Terpadu & Daftar Room Paralel (`#tabRoom`)**:
  - Panel **Daftar Room Paralel (PIN Sama)** menyediakan tombol **+ Buat 15 Room (`ROOM-01..15`)** untuk membuat 15 room sekaligus dengan 1 tim per room menggunakan PIN yang sama, serta tombol **Pilih Room** untuk berpindah room aktif langsung di tab yang sama.
  - Gunakan toggle **Target Aksi (`Room Ini` / `Semua Room`)** pada panel kontrol utama untuk menjalankan Fase Hafal, Lanjut Recall, `+1 mnt`, Akhiri Babak, atau Reset ke Lobby ke satu room maupun seluruh room secara serentak.
- **Tab Rekap Lintas Babak (`#tabAll`)**:
  - Mengakumulasikan skor dari **Babak 2 (MPM)**, **Babak 4 (Sawit Recall)**, dan **Babak 5 (Number Track)** per tim secara otomatis.
