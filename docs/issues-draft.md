# Draf issue untuk release candidate

Isi di bawah dibuat dari tinjauan kode. **Verifikasi tiap masalah** (baca file yang disebut atau jalankan aplikasi) sebelum membuat issue, dan hapus yang ternyata tidak terbukti.

Cara membuat: lewat `scripts/create-issues.ps1` (butuh GitHub CLI, `gh auth login` lewat browser), atau salin judul dan isi satu per satu di tab Issues.

| No | Jenis | Judul |
|---|---|---|
| 1 | bug | Rute selain Tebet ke Bandara menampilkan pesan yang menyesatkan |
| 2 | bug | Validasi jam tiba memakai waktu sekarang yang sudah usang |
| 3 | bug | Jam tiba tidak bisa diisi untuk hari berikutnya |
| 4 | bug | Jadwal Kereta Bandara hanya dicari pada hari yang sama dengan jam tiba |
| 5 | bug | Pengguna dikeluarkan tanpa penjelasan saat sesi berakhir |
| 6 | bug | Kesalahan validasi server (422) tampil sebagai kode, bukan penjelasan |
| 7 | bug | Kunci penanda tangan JWT bawaan tertanam di kode |
| 8 | bug | CORS terbuka untuk semua asal |
| 9 | bug | Tidak ada pembatasan percobaan masuk |
| 10 | bug | Menyimpan rute yang sama dua kali membuat entri ganda |
| 11 | fitur | Isi asal otomatis dari lokasi pengguna |
| 12 | fitur | Pengingat notifikasi pada waktu berangkat |
| 13 | fitur | Ganti data contoh dengan data riset dan tambah pasangan rute |
| 14 | fitur | Pemilih jam menggantikan input teks HH:mm |
| 15 | fitur | Tarik-untuk-segarkan dan paginasi pada daftar perjalanan tersimpan |
| 16 | fitur | Tambah logging saat aplikasi berjalan (release candidate) |
| 17 | fitur | Siapkan berkas APK release |

Total: 17 issue (10 bug, 7 fitur).

## 1. Rute selain Tebet ke Bandara menampilkan pesan yang menyesatkan
Label: bug

## Deskripsi
Data rute hanya memuat satu pasangan (Tebet ke Bandara Soekarno-Hatta), tetapi kedua dropdown menawarkan semua lokasi. Memilih pasangan lain, misalnya Bandara ke Tebet, menampilkan "Tidak ada opsi yang sempat dikejar. Coba jam tiba yang lebih longgar." padahal penyebabnya data rute belum ada.

## Bukti di kode
`assets/data/routes.json` (satu pasangan), `RouteRepository.findOptions` (menyaring asal dan tujuan), `PlannerScreen._buildResults` (satu pesan untuk semua hasil kosong).

## Hasil yang diharapkan
Pengguna melihat pesan berbeda untuk "rute belum tersedia" dan "tidak ada yang sempat dikejar".

## Usulan perbaikan
Kembalikan status dari repository, atau batasi dropdown tujuan ke pasangan yang punya data.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 2. Validasi jam tiba memakai waktu sekarang yang sudah usang
Label: bug

## Deskripsi
Waktu sekarang diambil sekali saat formulir dibangun, lalu dipakai oleh validator. Kalau layar dibiarkan terbuka, jam yang sudah lewat tetap dianggap valid sampai ada pembangunan ulang.

## Bukti di kode
`PlannerScreen._buildForm` menyimpan `now` dan `validator: (value) => Validators.arriveBy(value, now)`.

## Hasil yang diharapkan
Validator selalu memakai waktu saat tombol Cari Rute ditekan.

## Usulan perbaikan
Baca `clockProvider` di dalam validator, bukan saat membangun formulir.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 3. Jam tiba tidak bisa diisi untuk hari berikutnya
Label: bug

## Deskripsi
Jam tiba selalu dianggap hari ini dan jam yang sudah lewat ditolak. Pengguna yang ingin berangkat besok pagi tidak bisa merencanakannya.

## Bukti di kode
`Validators.parseTime` memakai tanggal hari ini dan `Validators.arriveBy` menolak waktu sebelum `now`.

## Hasil yang diharapkan
Pengguna bisa memilih tanggal atau hari berikutnya.

## Usulan perbaikan
Tambah pilihan tanggal (hari ini atau besok) pada formulir planner.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 4. Jadwal Kereta Bandara hanya dicari pada hari yang sama dengan jam tiba
Label: bug

## Deskripsi
Untuk moda berjadwal, kalkulator hanya menimbang jadwal pada tanggal jam tiba. Jam tiba dini hari (misalnya 00:30) membuang opsi Kereta Bandara walaupun ada keberangkatan malam sebelumnya.

## Bukti di kode
`DepartureCalculator._pickDeparture` membangun `midnight` dari tanggal `arriveBy`.

## Hasil yang diharapkan
Jadwal hari sebelumnya ikut dipertimbangkan.

## Usulan perbaikan
Gabungkan jadwal hari jam tiba dan hari sebelumnya, lalu ambil yang terakhir sebelum batas.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 5. Pengguna dikeluarkan tanpa penjelasan saat sesi berakhir
Label: bug

## Deskripsi
Ketika server menjawab 401 (token kedaluwarsa atau tidak sah), aplikasi mengosongkan sesi dan kembali ke layar masuk tanpa pesan. Pengguna tidak tahu mengapa harus masuk lagi.

## Bukti di kode
`RemoteSavedTripRepository._ensureSuccess` memanggil `onUnauthorized`; `App` memanggil `popUntil` ke layar awal; `LoginScreen` tidak menerima pesan apa pun.

## Hasil yang diharapkan
Layar masuk menampilkan pesan seperti "Sesi berakhir, silakan masuk lagi".

## Usulan perbaikan
Simpan alasan keluar di state autentikasi dan tampilkan di layar masuk.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 6. Kesalahan validasi server (422) tampil sebagai kode, bukan penjelasan
Label: bug

## Deskripsi
Server menjawab 422 dengan `detail` berupa daftar. Aplikasi hanya mengenali `detail` bertipe teks, sehingga pengguna melihat "Server mengembalikan kesalahan (kode 422)".

## Bukti di kode
`RemoteAuthRepository._detail` hanya mengambil `detail` bertipe String.

## Hasil yang diharapkan
Pesan kesalahan yang bisa dipahami, misalnya "Format email tidak valid".

## Usulan perbaikan
Baca `detail[0].msg` bila `detail` berupa daftar.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 7. Kunci penanda tangan JWT bawaan tertanam di kode
Label: bug, security

## Deskripsi
Bila variabel lingkungan `JWT_SECRET` tidak diisi, server memakai kunci bawaan yang tertulis di repositori publik. Siapa pun dapat memalsukan token yang diterima server.

## Bukti di kode
`backend/app/security.py` (`JWT_SECRET` dengan nilai bawaan). Release candidate hanya menambah peringatan di log saat server mulai.

## Hasil yang diharapkan
Server menolak berjalan di mode produksi tanpa `JWT_SECRET`.

## Usulan perbaikan
Tambah variabel `APP_ENV=production` yang mewajibkan `JWT_SECRET`, dan gagal saat startup bila kosong.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 8. CORS terbuka untuk semua asal
Label: bug, security

## Deskripsi
Server mengizinkan permintaan dari asal mana pun.

## Bukti di kode
`backend/app/main.py`: `allow_origins=["*"]`.

## Hasil yang diharapkan
Hanya asal aplikasi yang diizinkan.

## Usulan perbaikan
Baca daftar asal dari variabel lingkungan `CORS_ORIGINS`.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 9. Tidak ada pembatasan percobaan masuk
Label: bug, security

## Deskripsi
Endpoint masuk dapat dicoba tanpa batas sehingga rentan terhadap tebakan kata sandi.

## Bukti di kode
`backend/app/auth.py`, fungsi `login`, tidak membatasi percobaan per email atau per alamat.

## Hasil yang diharapkan
Percobaan berulang yang gagal diperlambat atau ditolak sementara (HTTP 429).

## Usulan perbaikan
Tambah pembatas laju per alamat dan per email, dan catat pemblokiran di log.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 10. Menyimpan rute yang sama dua kali membuat entri ganda
Label: bug

## Deskripsi
Setiap penyimpanan dari kartu hasil membuat id baru, jadi rute yang sama dapat tersimpan berkali-kali tanpa peringatan.

## Bukti di kode
`SavedTripFormScreen._submit` memakai `idGeneratorProvider` untuk perjalanan baru dan tidak memeriksa kesamaan asal, tujuan, dan jam tiba.

## Hasil yang diharapkan
Pengguna diberi tahu bahwa perjalanan serupa sudah ada.

## Usulan perbaikan
Periksa kesamaan sebelum menyimpan dan tawarkan membuka entri yang ada.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 11. Isi asal otomatis dari lokasi pengguna
Label: enhancement

## Deskripsi
Pengguna yang sedang terburu-buru harus memilih asal secara manual.

## Bukti di kode
Fitur lanjutan P7 yang belum dikerjakan.

## Hasil yang diharapkan
Tombol "Gunakan lokasi saya" memilih lokasi terdekat dari daftar, dengan penanganan izin ditolak dan layanan lokasi mati.

## Usulan perbaikan
Pakai paket lokasi dan tambahkan koordinat pada data rute.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 12. Pengingat notifikasi pada waktu berangkat
Label: enhancement

## Deskripsi
Pengguna harus memantau jam sendiri untuk tahu kapan berangkat.

## Bukti di kode
Fitur lanjutan P7 yang belum dikerjakan.

## Hasil yang diharapkan
Notifikasi muncul pada waktu berangkat paling lambat, dan dibatalkan saat perjalanan dihapus.

## Usulan perbaikan
Pakai notifikasi lokal, simpan pengingat, dan tangani izin notifikasi.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 13. Ganti data contoh dengan data riset dan tambah pasangan rute
Label: enhancement

## Deskripsi
Durasi, tarif, dan jadwal Kereta Bandara di `routes.json` adalah data contoh.

## Bukti di kode
`assets/data/routes.json`, README bagian Catatan data.

## Hasil yang diharapkan
Data bersumber dari jadwal resmi dengan sumber dicantumkan, dan memuat lebih dari satu pasangan rute.

## Usulan perbaikan
Kumpulkan data jadwal dan tarif, lalu tulis sumbernya di README.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 14. Pemilih jam menggantikan input teks HH:mm
Label: enhancement

## Deskripsi
Jam tiba diketik manual dalam format HH:mm sehingga mudah salah ketik.

## Bukti di kode
`PlannerScreen` dan `SavedTripFormScreen` memakai `TextFormField` dengan validasi format.

## Hasil yang diharapkan
Pengguna memilih jam lewat pemilih waktu.

## Usulan perbaikan
Gunakan `showTimePicker` dengan tetap menyediakan input teks sebagai alternatif.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 15. Tarik-untuk-segarkan dan paginasi pada daftar perjalanan tersimpan
Label: enhancement

## Deskripsi
Daftar dimuat sekali dan tidak punya cara menyegarkan selain membuka ulang layar. Server mengembalikan semua perjalanan sekaligus.

## Bukti di kode
`SavedTripsScreen` dan `GET /api/trips`.

## Hasil yang diharapkan
Pengguna dapat menarik daftar untuk menyegarkan, dan server mendukung paginasi.

## Usulan perbaikan
Tambah `RefreshIndicator` dan parameter halaman pada endpoint.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 16. Tambah logging saat aplikasi berjalan (release candidate)
Label: enhancement

## Deskripsi
Tanpa log, masalah yang terjadi saat aplikasi berjalan sulit dilacak.

## Bukti di kode
Tugas P10 (release candidate).

## Hasil yang diharapkan
Backend mencatat setiap permintaan beserta id permintaan dan kejadian autentikasi; aplikasi mencatat panggilan API, aksi penting, dan kesalahan, dengan layar Log Aplikasi.

## Usulan perbaikan
Sudah dikerjakan di release candidate ini. Tutup dengan commit yang menulis `Fixes #nomor`.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._

## 17. Siapkan berkas APK release
Label: enhancement

## Deskripsi
Aplikasi belum punya berkas pemasangan Android.

## Bukti di kode
Tugas P10 (release candidate).

## Hasil yang diharapkan
Skrip membuat `leave-by-rc1.apk` beserta checksum SHA256, dan APK dilampirkan pada GitHub Release pra-rilis.

## Usulan perbaikan
Sudah dikerjakan di release candidate ini (`scripts/build-apk.ps1`). Tutup dengan commit yang menulis `Fixes #nomor`.

_Ditemukan lewat tinjauan kode saat menyiapkan release candidate. Verifikasi dulu sebelum menutup._
