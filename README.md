# Leave By

Aplikasi mobile (Flutter) yang membantu orang menentukan **kapan harus berangkat** dan **moda apa yang dipakai** untuk mencapai bandara atau stasiun tepat waktu.

## 1. Deskripsi masalah

Orang yang harus tiba di bandara atau stasiun dengan waktu mepet sulit memutuskan kapan berangkat dan memakai moda apa. Setiap pilihan punya kelemahan:

- **TransJakarta**: murah, tetapi sering perlu beberapa kali transit sehingga waktu tempuhnya sulit diperkirakan.
- **KRL**: memungkinkan, tetapi perlu sambungan ke Kereta Bandara yang jadwalnya tetap dan tiketnya harus dipesan.
- **Taksi online**: fleksibel, tetapi waktu mendapat driver tidak pasti dan tarifnya mahal.

Akibatnya orang berangkat terlalu cepat (membuang waktu) atau terlalu lambat (tertinggal).

## 2. Profil target pengguna

Komuter atau pelancong di Jabodetabek yang punya batas waktu tiba (jadwal pesawat/kereta), tidak punya banyak pilihan moda, dan sedang repot sehingga butuh keputusan cepat, bukan sekadar peta rute.

## 3. Manfaat aplikasi

Pengguna memasukkan asal, tujuan, dan jam tiba yang dibutuhkan. Aplikasi menampilkan setiap opsi moda beserta **waktu berangkat paling lambat**, cadangan waktu, durasi, jumlah transit, dan biaya, lengkap dengan label tercepat, termurah, dan paling aman. Perjalanan yang sering dipakai bisa disimpan di perangkat.

## 4. Daftar fitur inti (realistis untuk 8 minggu)

1. Input asal, tujuan, dan jam tiba yang dibutuhkan (dengan validasi).
2. Daftar opsi rute per moda: durasi, jumlah transit, estimasi biaya.
3. Perhitungan waktu berangkat paling lambat per opsi, dengan buffer per moda dan pembulatan ke jadwal keberangkatan untuk moda berjadwal.
4. Label opsi: tercepat, termurah, paling aman.
5. Perjalanan Tersimpan: simpan, lihat, ubah, dan hapus perjalanan (di perangkat, atau di server untuk pengguna yang sudah masuk).
6. Akun: daftar, masuk, dan keluar, sehingga perjalanan tersimpan menjadi milik masing-masing pengguna.

## 5. Fitur yang tidak dikerjakan

Bisa menjadi fitur lanjutan jika ingin dikembangkan lebih lanjut

- Pemesanan tiket atau taksi dari dalam aplikasi
- Data lalu lintas dan posisi kendaraan real-time
- Notifikasi pengingat otomatis
- Pembayaran
- Backend, akun pengguna, dan sinkronisasi antar perangkat
- Cakupan di luar Jabodetabek

## 6. Kriteria aplikasi dinyatakan berhasil

- Untuk set skenario uji (rute ke Bandara Soekarno-Hatta dan stasiun besar), aplikasi menghasilkan rekomendasi dengan waktu berangkat yang masuk akal.
- Opsi yang mustahil dikejar tidak ditampilkan, dan pengguna melihat pesan yang jelas bila tidak ada opsi.
- Pengguna dapat memutuskan moda dan waktu berangkat dalam waktu kurang dari satu menit.
- Perjalanan yang disimpan masih ada setelah aplikasi ditutup dan dibuka kembali, dan CRUD-nya berfungsi.
- Pengguna hanya melihat perjalanannya sendiri, dan sesi masuk bertahan setelah aplikasi dibuka ulang.
- Aplikasi berjalan di emulator/perangkat tanpa crash dan setiap state utama punya widget test.

## Rencana 8 minggu

| Minggu | Fokus |
|---|---|
| 1 | Setup Flutter, jalankan starter (F5), README (P1), konsultasi jadwal dengan dosen |
| 2 | Spesifikasi (P2), generate arsitektur dengan AI (P3), routing dan prototype layar |
| 3 | Planner stabil (`flutter analyze` dan `flutter test` bersih), ganti data contoh dengan data riset |
| 4 | Fitur Perjalanan Tersimpan dengan state management dan enam state (P4) |
| 5 | Penyimpanan lokal, CRUD, dan persistence test (P5) |
| 6 | Dokumentasi: screenshot/video, `docs/ai-prompts.md`, catatan reviewer |
| 7 | Tugas baru (P6 dan seterusnya) dan perapian |
| 8 | Cadangan waktu, perbaikan, demo akhir |

## Cara menjalankan

Nama paket Flutter harus `leave_by` karena test memakai import `package:leave_by/...`.

```bash
flutter create --project-name leave_by --platforms=android .
flutter pub add flutter_riverpod:^2.6.1
flutter pub add shared_preferences
flutter pub add http
```

Tambahkan aset di `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/data/
```

Lalu:

```bash
flutter pub get
flutter run        # atau F5 di VS Code
flutter test
```

Riverpod sengaja dipin ke 2.x. Riverpod 3 mencoba ulang provider yang gagal secara otomatis, sehingga test error state memerlukan konfigurasi tambahan.

## Catatan data

`assets/data/routes.json` berisi **data contoh (placeholder)**: durasi, tarif, dan jadwal Kereta Bandara belum diambil dari sumber resmi. Ganti dengan data hasil riset sebelum dipakai untuk evaluasi, dan nyatakan sumbernya di laporan.

## Menjalankan backend (P6)

Backend ada di folder `backend/` (FastAPI, SQLite secara default). Pilih salah satu cara:

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate        # Windows PowerShell
pip install -r requirements.txt
uvicorn app.main:app --port 8765
```

atau dengan Docker:

```bash
cd backend
docker compose up --build
```

Port 8765 dipilih karena port 8000 diblokir di sebagian komputer Windows. Dengan Docker, port 8765 di komputer diarahkan ke port 8000 di kontainer.

Sejak ada login (P7), backend memakai tabel pengguna. Kalau kamu pernah menjalankan versi sebelumnya, **hapus dulu file `backend/leave_by.db`** (isinya hanya data uji) supaya tabel dibuat ulang, lalu jalankan `pip install -r requirements.txt` lagi. Kunci penanda tangan token dibaca dari variabel lingkungan `JWT_SECRET`; nilai bawaannya hanya untuk pengembangan dan harus diganti kalau backend dipasang di internet.

Cek: buka `http://localhost:8765/health` (harus `{"status":"ok"}`) dan `http://localhost:8765/docs` untuk dokumentasi interaktif. Test backend: `pip install -r requirements-dev.txt` lalu `python -m pytest`.

Menghubungkan aplikasi ke backend:

- **Windows desktop atau emulator/HP lewat USB:** jalankan `adb reverse tcp:8765 tcp:8765` (untuk perangkat Android), lalu `flutter run`. Alamat bawaan aplikasi adalah `http://localhost:8765`.
- **Alamat lain** (misalnya terowongan Cloudflare): `flutter run --dart-define=API_BASE_URL=https://alamat-kamu`.
- **Kembali ke penyimpanan lokal (demo P5):** `flutter run --dart-define=STORAGE=local`.

Untuk build rilis, pastikan `AndroidManifest.xml` utama memuat `<uses-permission android:name="android.permission.INTERNET"/>` (mode debug sudah memilikinya).

## Fitur lanjutan (P7) dan manfaatnya bagi pengguna

| Fitur | Manfaat bagi pengguna | Status |
|---|---|---|
| Autentikasi (daftar, masuk, keluar) | Perjalanan tersimpan menjadi milik pribadi dan tidak terlihat orang lain; tetap masuk setelah aplikasi ditutup | Ada, test lulus; belum dijalankan di perangkat |
| Lokasi | Asal terisi otomatis dari posisi saat ini, jadi pengguna yang terburu-buru tidak perlu mengetik | Belum |
| Notifikasi | Pengingat tepat pada waktu berangkat paling lambat, jadi pengguna tidak perlu memantau jam sendiri | Belum |

Catatan keamanan autentikasi: kata sandi disimpan di server sebagai hash scrypt (tidak pernah mentah), token berumur 7 hari, dan data setiap pengguna dipisahkan di server. Keterbatasan versi ini: token disimpan di penyimpanan lokal aplikasi tanpa enkripsi tambahan, belum ada pembatasan percobaan masuk, dan koneksi memakai HTTP biasa di jaringan lokal (untuk internet gunakan HTTPS, misalnya lewat terowongan Cloudflare).

## Status pengerjaan

| Bagian | Status |
|---|---|
| Kalkulator waktu berangkat, Planner, Perjalanan Tersimpan (P4, P5) | Ada, test lulus |
| Backend FastAPI dan integrasi API (P6) | Ada, test lulus |
| Autentikasi (P7) dan layout, keyboard, aksesibilitas, feedback (P8) | Ada, 125 test Flutter lulus |
| Logging backend dan aplikasi (P10) | Ditulis. 41 test backend lulus, test Flutter belum dijalankan |
| Skrip pembuat APK dan draf issue (P10) | Ditulis, belum dijalankan |
| Lokasi dan notifikasi (sisa fitur lanjutan P7) | Belum |
| Deployment online (P9) | Belum (belum ada server) |
| Demo P5 dan P6, screenshot P8 | Belum |
| Arsitektur hasil AI dan prototype layar (P3) | Belum |
| Bagian "ISI SENDIRI" di `docs/ai-prompts.md` | Belum |

## Panduan P8 dan empat screenshot untuk reviewer

Reviewer menilai saat aplikasi berjalan. Cara menghasilkan tiap bukti:

| No | Butir | Cara menunjukkan |
|---|---|---|
| 1 | Layout adaptif | Jalankan di Windows (`flutter run -d windows`), lalu ubah ukuran jendela. Lebar kurang dari 900 px: satu kolom. Lebar 900 px atau lebih: formulir di kiri, hasil rute di kanan. Screenshot planner dengan hasil pada dua ukuran (boleh digabung dalam satu gambar). Di Android: putar layar atau pakai emulator tablet |
| 2 | Keyboard-safe | Hanya bisa diperlihatkan di Android (HP atau emulator). Buka layar Daftar atau formulir perjalanan, ketuk kolom terbawah, dan screenshot saat keyboard terbuka dengan kolom tetap terlihat |
| 3 | Aksesibilitas dasar | Jalankan dengan `flutter run --dart-define=SEMANTICS_DEBUG=true` untuk menampilkan lapisan label semantik, atau di Android aktifkan TalkBack dan ukuran huruf terbesar. Screenshot layar dengan label atau teks besar |
| 4 | Feedback aksi | Screenshot indikator "Mencari rute…" saat mencari, atau pesan "Perjalanan dihapus." beserta tombol Urungkan, atau "Perjalanan tersimpan." |

Yang sudah diterapkan: tata letak dua kolom di layar lebar dan lebar konten dibatasi; semua formulir bisa digulir, menutup keyboard saat digeser, berpindah kolom dengan tombol Berikutnya, dan terkirim dengan tombol Selesai; semua tombol ikon berlabel (nama perjalanan ikut disebut), kartu rute dibaca sebagai satu kesatuan, pesan kesalahan dan hasil diumumkan ke pembaca layar, dan tampilan diuji pada teks 2x; setiap aksi memberi umpan balik (spinner, "Mencari rute…", "Ditemukan N opsi rute", pesan sukses, Urungkan setelah hapus, "Kamu sudah keluar").

Interpretasi "4 screenshot" di atas (satu per butir) sebaiknya dikonfirmasi ke dosen.

## Lokasi kode P8 (untuk reviewer)

- Layout adaptif: `lib/core/layout/breakpoints.dart`, `lib/features/planner/presentation/planner_screen.dart`, serta pembatasan lebar di `saved_trips_screen.dart`, `saved_trip_form_screen.dart`, dan layar masuk
- Keyboard-safe: area gulir, `scrollPadding`, `textInputAction` di semua formulir
- Aksesibilitas: `tooltip` dan `Semantics` di `saved_trip_tile.dart`, `route_option_card.dart`, dan `error_view.dart`; label pada indikator loading
- Feedback aksi: `planner_screen.dart`, `saved_trips_screen.dart` (Urungkan), `saved_trip_form_screen.dart`, layar masuk dan daftar
- Test: `test/ui/` (layout, keyboard, aksesibilitas termasuk pedoman target sentuh, dan feedback)

## Release candidate (P10)

### Logging

**Backend.** Setiap permintaan dicatat dengan metode, jalur, status, durasi, dan id permintaan (juga dikirim balik di header `X-Request-ID`, jadi satu keluhan pengguna bisa ditelusuri ke baris log yang tepat). Kejadian autentikasi (daftar, masuk berhasil, masuk gagal, token ditolak) dan kesalahan tidak tertangani (lengkap dengan jejak tumpukan, dan pengguna menerima JSON berisi `requestId`) juga dicatat. Log keluar ke layar dan ke berkas `backend/logs/leave_by.log` (berputar, 1 MB kali 3). Pengaturan: `LOG_LEVEL` (bawaan INFO) dan `LOG_FILE` (kosongkan untuk mematikan berkas). Saat server mulai, log memperingatkan bila `JWT_SECRET` masih nilai bawaan.

Yang **tidak** dicatat: kata sandi, token, badan permintaan, dan email utuh (disamarkan menjadi `d***@contoh.com`).

**Aplikasi.** Panggilan API (metode, jalur, status, durasi), aksi penting (masuk, keluar, simpan, hapus, pencarian), perpindahan layar, dan kesalahan Flutter yang tidak tertangani disimpan di memori (300 entri terakhir). Buka layar **Log Aplikasi** lewat ikon struk di bilah atas (juga tersedia di layar masuk), lalu segarkan, salin semua, atau hapus. Kata sandi dan token disamarkan sebelum disimpan.

Menelusuri masalah: ambil log dari layar Log Aplikasi, cari baris `-> 4xx` atau `-> 5xx`, lalu cari di `backend/logs/leave_by.log` jam yang sama.

### Berkas APK

```powershell
.\scripts\build-apk.ps1 -Local                                  # APK mandiri: tanpa login, data disimpan di perangkat
.\scripts\build-apk.ps1 -ApiBaseUrl https://alamat-server       # APK yang memakai server
```

Skrip menambahkan izin INTERNET dan nama aplikasi ke manifest Android, menjalankan `flutter test`, membangun APK rilis, lalu menaruh `dist\leave-by-rc1.apk` beserta checksum SHA256. Build pertama lama karena mengunduh Gradle. APK ditandatangani dengan kunci debug bawaan Flutter, cukup untuk pemasangan manual tetapi tidak untuk Play Store. Berkas dilampirkan pada **GitHub Release** (pra-rilis `v1.0.0-rc.1`), bukan di-commit ke repo.

Play Store tidak ditempuh: butuh akun pengembang berbayar, nama paket yang bukan `com.example`, kunci tanda tangan rilis, dan persyaratan pengujian dari Google.

### Issue

`docs/issues-draft.md` dan `docs/issues.json` berisi 17 draf issue (10 bug, 7 fitur) hasil tinjauan kode. Verifikasi sebelum dibuat. Pembuatan massal: `.\scripts\create-issues.ps1` (butuh GitHub CLI dan `gh auth login` lewat browser). Issue "logging" dan "APK" ditutup oleh pekerjaan ini lewat commit yang menulis `Fixes #nomor`.

