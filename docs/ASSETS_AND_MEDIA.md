# Aset Media, Gambar & Audio (`ASSETS_AND_MEDIA.md`)

Dokumentasi mengenai seluruh aset statis di repository (`tbs/` dan `audio/`) serta cara pemuatannya di aplikasi.

---

## 1. Aset Gambar Sawit Recall (`tbs/`)

Seluruh 50 gambar Tandan Buah Segar (TBS) diekstrak langsung mengikuti urutan XML `r:embed` dari dokumen resmi **`GAMES SAWIT RECALL.docx`** dan disinkronkan identik pada `SW_DEFAULT_TBS` di [`BOTB.html`](../BOTB.html) dan `TBS_IMGS` di [`admin.html`](../admin.html):

- **Jumlah Resmi**: `50` gambar (`tbs/01.jpeg` hingga `tbs/50.jpeg`).
- **Daftar Ekstensi Resmi (Index `#1`–`#50`)**:
  - `.png`: `#04`, `#06`, `#14`, `#19`, `#25`, `#30`, `#31`, `#36`, `#42`, `#47`.
  - `.jpeg`: seluruh nomor lainnya (`#01`–`#03`, `#05`, `#07`–`#13`, `#15`–`#18`, `#20`–`#24`, `#26`–`#29`, `#32`–`#35`, `#37`–`#41`, `#43`–`#46`, `#48`–`#50`).
- **Preloading**: `BOTB.html` melakukan *preload* `SW_DEFAULT_TBS` di latar belakang agar tampilan Fase Hafal & Fase Recall responsif.
- **Catatan Legacy**: Folder `tbs/` masih menyimpan 4 file ekstensi lama (`03.png`, `04.jpeg`, `06.jpeg`, `10.png`) yang tidak lagi dirujuk oleh `SW_DEFAULT_TBS` maupun `TBS_IMGS`.

---

## 2. Mesin Audio (`audio/` & Web Audio API)

- **File Audio Resmi**: [`audio/jawaban-benar.mp3`](../audio/jawaban-benar.mp3) (`30,890 bytes`) diputar oleh fungsi `playVoice()` / `announceCorrect()` setiap kali jawaban benar diumumkan di seluruh babak.
- **Fallback Sintesis**: Apabila pemutaran file MP3 gagal atau diblokir oleh kebijakan *autoplay* browser, engine `FX` di `BOTB.html` menyediakan efek suara sintesis Web Audio API (beep, bell, klik, menang) dan menampilkan banner visual `.bignote` (`JAWABAN BENAR`).
- **Unlock Autoplay**: Peserta disarankan menekan tombol **Test Audio** di Lobby Sawit Recall agar konteks audio browser aktif sebelum babak berjalan.

---

## 3. Kebijakan Cache (`vercel.json`)

Semua file di dalam `/tbs/*` dan `/audio/*` disajikan dengan header:

```text
Cache-Control: public, max-age=31536000, immutable
```

> [!TIP]
> Karena header bersifat `immutable` selama 1 tahun, jika di masa mendatang ada penggantian isi file gambar/audio dengan nama file yang sama, ubah nama file atau tambahkan query parameter versi (mis. `?v=2`) pada array di `BOTB.html` dan `admin.html`.
