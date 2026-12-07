# Aset Media, Gambar & Audio (`ASSETS_AND_MEDIA.md`)

Dokumentasi mengenai seluruh aset statis di repository (`tbs/`, `audio/`, dan `icon.svg`) serta kebijakan caching di Vercel dan Service Worker.

---

## 1. Aset Gambar Sawit Recall (`tbs/`)

Seluruh 50 gambar Tandan Buah Segar (TBS) diekstrak mengikuti urutan resmi **`GAMES SAWIT RECALL.docx`** dan didefinisikan satu kali di [`shared.js`](../shared.js) (`BOTB_SHARED.TBS_IMGS`), lalu digunakan bersama oleh [`BOTB.html`](../BOTB.html) dan [`admin.html`](../admin.html):

- **Jumlah & Format Resmi**: Tepat **50 file WebP** (`tbs/01.webp` hingga `tbs/50.webp`).
- **Optimasi Ukuran**: Dikonversi dari format awal `.jpeg`/`.png` (`4,06 MB`) ke **WebP** (`quality=82, method=6`) menjadi total **`1,59 MB`** (hemat **60,8%** bandwidth saat puluhan perangkat melakukan preload serentak di Wi-Fi acara).
- **Preloading & Migrasi Cache**:
  - `BOTB.html` melakukan *preload* seluruh 50 gambar di layar Lobby.
  - Apabila browser peserta masih menyimpan array foto lama berformat `.jpeg`/`.png` di `localStorage` (`botb_sw_photos_v1`), aplikasi otomatis membersihkannya agar langsung memuat aset `.webp` terbaru.

---

## 2. Mesin Audio (`audio/` & Web Audio API)

- **File Audio Resmi**: [`audio/jawaban-benar.mp3`](../audio/jawaban-benar.mp3) (`30,890 bytes`) diputar saat jawaban benar diumumkan di seluruh babak.
- **Fallback Sintesis**: Apabila pemutaran MP3 gagal atau diblokir kebijakan *autoplay* browser, engine `FX` di `BOTB.html` menyediakan efek suara sintesis Web Audio API (beep, bell, klik, menang) dan menampilkan banner visual `.bignote`.
- **Unlock Autoplay**: Peserta disarankan menekan tombol **Tes Suara** di Lobby Sawit Recall sebelum babak dimulai.

---

## 3. Ikon PWA & Kebijakan Cache

- **Ikon PWA**: [`icon.svg`](../icon.svg) digunakan oleh [`manifest.json`](../manifest.json) untuk ikon *Add to Home Screen*.
- **Header Cache (`vercel.json`)**:
  - `/tbs/(.*)` dan `/audio/(.*)` → `Cache-Control: public, max-age=31536000, immutable`
  - `/sw.js` → `Cache-Control: no-cache, no-store, must-revalidate`
- **Service Worker (`sw.js`)**: Menyimpan aset `/tbs/*.webp` dan `/audio/*` di `botb26-static-v1` (*Cache-First*) sehingga pemuatan ulang halaman berlangsung instan.

> [!TIP]
> Jika pada penyelenggaraan BOTB berikutnya isi gambar di `tbs/` diganti dengan nama file yang sama, naikkan nama cache di `sw.js` (mis. `botb26-static-v2`) atau tambahkan query parameter versi (mis. `?v=2`) pada `TBS_IMGS` di `shared.js`.
