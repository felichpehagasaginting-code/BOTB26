# Deployment & Troubleshooting (`DEPLOYMENT_AND_TROUBLESHOOTING.md`)

Panduan proses deployment ke **Vercel** serta langkah penanganan kendala umum saat perlombaan berlangsung.

---

## 1. Alur Deployment (GitHub → Vercel)

Repository terhubung ke GitHub (`felichpehagasaginting-code/BOTB26`, branch `main`) dengan auto-deploy ke **Vercel** (`https://botb26.vercel.app`).

### Checklist Sebelum Push
1. **Validasi Sintaks JavaScript**:
   Pastikan blok `<script>` di `BOTB.html` dan `admin.html` bebas dari error sintaks sebelum melakukan commit/push.
2. **Verifikasi Aset `tbs/` & `audio/`**:
   Pastikan seluruh 50 path pada `SW_DEFAULT_TBS` (`BOTB.html`) dan `TBS_IMGS` (`admin.html`) cocok 100% dan file fisik tersedia di `tbs/`.
3. **Commit & Push**:
   ```powershell
   git add .
   git commit -m "deskripsi perubahan"
   git push origin main
   ```
4. **Cek Live URL**:
   Verifikasi `https://botb26.vercel.app/` dan `https://botb26.vercel.app/admin` memuat dengan HTTP 200 tanpa error di DevTools Console.

---

## 2. Troubleshooting di Lapangan

| Gejala | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **Layar peserta tidak berpindah saat Admin klik fase** | Koneksi WebSocket Realtime terputus atau jaringan lambat. | Pastikan status koneksi menampilkan `Realtime` (hijau). Peserta dapat menekan refresh (`F5`) — aplikasi otomatis menyinkronkan fase aktif dari server dan memulihkan slot dari `localStorage`. |
| **Audio "Jawaban Benar" tidak berbunyi** | Kebijakan *autoplay* browser memblokir audio sebelum ada interaksi pengguna, atau tombol Audio di header dalam kondisi mute. | Klik tombol **Test Audio** di Lobby (atau klik ikon speaker di header kanan atas) sekali sebelum lomba dimulai. |
| **Browser peserta ter-refresh di tengah Fase Recall** | Refresh tidak sengaja atau tab tertidur di mobile. | Buka kembali link tim yang sama; progres ronde dan slot yang sudah diisi akan otomatis dipulihkan dari `botb_sw_recovery_v1` (`localStorage`) dan data server. |
| **Error "PIN panitia salah untuk room X"** | Room sudah dibuat sebelumnya dengan PIN berbeda. | Gunakan PIN awal saat room tersebut pertama kali dibuat, atau buat Kode Room baru. |
| **Gambar Sawit Recall kurang jelas di layar kecil** | Thumbnail grid berukuran kecil pada layar laptop/tablet. | Di Fase Hafal, klik langsung foto untuk membuka **Lightbox Zoom (`1×`–`4×`)**. Di Fase Recall, klik ikon **`🔍`** di pojok kanan atas foto/slot. |
