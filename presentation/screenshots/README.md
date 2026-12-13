# Spot Nugas — screenshot presentasi

Tanggal percobaan: 18 November 2026 (Asia/Jakarta).

## Hasil aktual

**0 screenshot berhasil diambil.** Semua nama PNG di bawah merupakan target yang belum dibuat, bukan bukti capture. Tidak ada gambar, venue, tooltip, atau log sintetis.

AVD `SpotNugas_API_34` tersedia, tetapi perintah `emulator -avd SpotNugas_API_34 -no-snapshot-save` berhenti dengan:

```text
FATAL        | Your device does not have enough disk space to run avd: `SpotNugas_API_34`.
```

Pemeriksaan `df -h` menunjukkan sekitar 795 MiB ruang tersedia pada volume Data. `adb devices -l` tidak menampilkan perangkat; runtime device ID belum dapat ditentukan. Konfigurasi `.secrets/geoapify.dev.json` dipastikan ada tanpa membaca atau mencetak isinya. Aplikasi tidak diluncurkan dan konfigurasi APK terpasang belum dapat diverifikasi. GPS dan font scale tidak diubah. Tidak ada data emulator yang dihapus, operasi Firebase/Firestore, perubahan source aplikasi, commit, atau push.

## Persiapan untuk reproduksi

1. Sediakan ruang disk yang cukup, tanpa menghapus data emulator. Percobaan ini tidak melakukan pembersihan disk.
2. Jalankan AVD yang sama, tanpa wipe/reset: `emulator -avd SpotNugas_API_34 -no-snapshot-save`.
3. Tunggu boot, lalu jalankan `adb devices -l`. Gunakan ID aktual yang berstatus `device` pada seluruh perintah berikut, menggantikan `<DEVICE_ID>`.
4. Jalankan `adb -s <DEVICE_ID> emu geo fix 106.8295 -6.2297` (urutan longitude, latitude).
5. Dari root proyek jalankan `flutter run -d <DEVICE_ID> --dart-define-from-file=.secrets/geoapify.dev.json`. Jangan mencetak konfigurasi atau log mentah yang mengandung kredensial.
6. Masuk sebagai tamu, berikan izin lokasi bila diminta, dan tunggu venue Geoapify nyata selesai dimuat. Jangan gunakan daftar dummy sebagai bukti.
7. Untuk capture layar aplikasi gunakan `adb -s <DEVICE_ID> exec-out screencap -p > presentation/screenshots/<nama>.png`.

## Target capture

### 01_beranda_spot_nugas.png

- Status: **NOT CAPTURED** — emulator gagal boot.
- Fitur: Beranda dengan label lokasi dan cafe Geoapify nyata.
- Prinsip UX: konteks lokasi dan kejelasan informasi.
- Presentasi: Nashira, pengenalan fitur pencarian tempat nugas berbasis lokasi; Adrian, demo aplikasi.
- Reproduksi: selesaikan persiapan, buka Beranda, tunggu loading selesai, pastikan label lokasi dan cafe nyata terlihat, lalu capture dengan nama ini.

### 02_dialog_guest_review.png

- Status: **NOT CAPTURED** — emulator gagal boot.
- Fitur: dialog penuh “Akses Terbatas Tamu”.
- Prinsip UX: judul responsif, teks membungkus, konten dapat digulir.
- Presentasi: Nashira, Accessibility UX; Adrian, penjelasan implementasi dan demo.
- Reproduksi: dalam mode tamu buka detail cafe nyata, buka bagian review, tekan “Tulis Review”; pastikan judul, pesan, dan kedua tombol terlihat, lalu capture.
- Bukti source: `lib/screens/place_detail_screen.dart:79` membuka dialog; guard tamu di baris 91; `Expanded` pada baris 1467, judul pada 1469, `softWrap` pada 1475, dan `SingleChildScrollView` pada 1480.

### 02b_dialog_large_text.png (opsional)

- Status: **NOT CAPTURED** — emulator gagal boot.
- Fitur/prinsip: dialog tamu dengan font Android besar untuk menilai keterbacaan dan responsivitas.
- Presentasi: Nashira dan Adrian.
- Reproduksi: catat nilai asli `adb -s <DEVICE_ID> shell settings get system font_scale`; set `font_scale` ke `1.5` melalui `adb -s <DEVICE_ID> shell settings put system font_scale 1.5`; buka ulang dialog tamu, capture tampilan asli, lalu pulihkan nilai awal (hapus setting override bila semula `null`). Pastikan ukuran font pulih. Jangan melakukan scaling gambar.
- Source: sama dengan screenshot 02. Tidak ada setting font yang diubah pada percobaan ini.

### 03_tooltip_lokasi.png

- Status: **NOT CAPTURED** — emulator gagal boot; peta alternatif juga belum tersedia.
- Fitur: Jelajah dengan map tiles, marker nyata, dan tooltip “Lokasi Saya”.
- Prinsip UX: label penjelas kontrol ikon.
- Presentasi: Nashira, Accessibility UX; Adrian, demo long press.
- Reproduksi: buka Jelajah, tunggu tiles dan marker Geoapify muncul, tekan lama kontrol lokasi, segera capture saat tooltip terlihat. Bila overlay sulit ditangkap, capture peta nyata dan ubah status menjadi PARTIAL dengan keterangan tooltip tidak tertangkap.
- Bukti source: `lib/screens/explore_map_screen.dart:581` memasok teks “Lokasi Saya”; widget `Tooltip` di baris 620 dan `message` di 621.

### 04_list_pencarian_cafe.png

- Status: **NOT CAPTURED** — emulator gagal boot.
- Fitur: beberapa kartu venue nyata pada halaman pencarian.
- Prinsip UX: daftar hasil yang terbaca dan implementasi pembuatan item sesuai kebutuhan.
- Presentasi: Zizi, Performance UX; Adrian, hubungan kode dan UI.
- Reproduksi: dari Beranda ketuk kolom pencarian, gunakan kata kunci yang menghasilkan beberapa cafe nyata, tunggu loading selesai, tutup keyboard, lalu capture daftar yang terbaca.
- Bukti source: navigasi pencarian `lib/screens/home_screen.dart:453`; `lib/screens/search_results_screen.dart:382` memakai `ListView.builder`, dengan `itemCount` pada 385 dan `itemBuilder` pada 386.
- Screenshot hanya menunjukkan UI daftar. Bukti lazy item construction berasal dari source, bukan screenshot atau pengukuran performa.

### 05_geoapify_cache_hit.png

- Status: **NOT CAPTURED** — aplikasi debug tidak berjalan; tidak ada cache hit runtime yang teramati.
- Fitur: console debug asli dengan log cache hit Geoapify.
- Prinsip UX: penggunaan ulang respons untuk mengurangi request berulang; screenshot log hanya bukti jalur cache yang teramati, bukan benchmark latensi.
- Presentasi: Zizi, caching dan kesimpulan; Adrian, penjelasan kode dan demonstrasi request berulang.
- Reproduksi: pada satu proses debug, picu pemuatan tempat terdekat, kemudian ulangi request dengan koordinat dan parameter identik dalam lima menit. Jangan restart proses karena cache berada di memori. Periksa log aktual sebelum menganggap navigasi ulang menghasilkan cache hit. Tampilkan hanya baris relevan yang aman pada terminal nyata, lalu ambil screenshot jendela terminal melalui fitur capture OS. Jangan merender ulang teks log menjadi gambar; jangan menyertakan API key, token, atau data pribadi.
- Bukti source: `lib/datasources/geoapify_places_data_source.dart:72` TTL lima menit; key request pada 113–114; pemeriksaan cache pada 116–117; log `Cache hit` pada 120. Jalur pencarian lain pada 194–196 mengembalikan cache tanpa log tersebut; tidak semua cache hit menghasilkan pesan console.

## Verifikasi dan pembagian presenter

- PNG yang tersedia: tidak ada. Pemeriksaan visual, dimensi, keterbacaan, dan kebersihan informasi sensitif belum dapat dilakukan karena tidak ada capture.
- Nashira: pelajari target 01, 02, 02b, dan 03 serta source Accessibility di atas.
- Zizi: pelajari target 04 dan 05 serta source list dan cache. Jangan menyebut capture atau cache hit runtime sudah berhasil.
- Adrian: demonstrasikan alur 01–05 dan source terkait setelah emulator dapat berjalan.
- Nomor baris diverifikasi dari source proyek pada tanggal percobaan. `git diff --quiet -- lib android ios` selesai dengan exit 0 setelah pemeriksaan: source Flutter dan platform tidak dimodifikasi.

Pekerjaan berhenti pada dokumentasi hambatan. Capture perlu dijalankan kembali setelah ruang disk tersedia.
