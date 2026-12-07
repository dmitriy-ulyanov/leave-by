# Presentasi proyek akhir: Leave By

Dokumen kerja untuk presentasi. Bagian bertanda **(ISI SENDIRI)** harus diisi dari kejadian nyata. Jangan menulis hasil UAT atau demo yang belum benar-benar dilakukan.

## 1. Masalah dan pengguna sasaran

- **Masalah:** orang yang harus tiba di bandara atau stasiun dengan waktu mepet sulit memutuskan kapan berangkat dan memakai moda apa. TransJakarta murah tetapi sering banyak transit. KRL dan Kereta Bandara punya jadwal tetap dan tiket harus dipesan. Taksi online fleksibel tetapi waktu tunggu driver dan harganya tidak pasti.
- **Pengguna sasaran:** komuter atau pelancong di Jabodetabek yang punya batas waktu tiba (jadwal pesawat atau kereta).
- **Bagaimana aplikasi membantu:** menghitung waktu berangkat paling lambat untuk tiap moda (jam tiba dikurangi durasi dan buffer), memberi label tercepat, termurah, dan paling aman, serta menyimpan perjalanan yang sering dipakai.

## 2. Fitur yang selesai dibanding target awal

| Fitur | Status |
|---|---|
| Input asal, tujuan, jam tiba dengan validasi | Selesai |
| Opsi rute per moda dengan waktu berangkat paling lambat dan label | Selesai (data contoh, satu pasangan rute) |
| Perjalanan tersimpan (tambah, lihat, ubah, hapus, urungkan hapus) | Selesai (penyimpanan lokal dan server) |
| Akun: daftar, masuk, keluar | Selesai |
| Logging aplikasi dan server | Selesai |
| Layout adaptif, keyboard-safe, aksesibilitas dasar, umpan balik aksi | Selesai (diuji otomatis) |
| CI/CD (test otomatis, build, deploy web, APK) | Selesai ditulis, perlu dijalankan di GitHub |
| Fitur lokasi dan notifikasi | Belum |
| Data jadwal dan tarif hasil riset | Belum (masih contoh) |
| Online di server sendiri | Belum |

Jumlah test otomatis: sekitar 180 (141 Flutter dan 41 backend) menurut paket P10. Perbarui angkanya dari ringkasan CI.

## 3. Arsitektur aplikasi

```mermaid
flowchart LR
    U["Pengguna"] --> L["Layar Flutter<br/>UI dan validasi"]
    L --> N["Notifier Riverpod<br/>loading, error, retry"]
    N --> R["Repository<br/>pintu data"]
    N --> K["Kalkulator<br/>waktu berangkat"]
    R --> A["API FastAPI<br/>JWT dan validasi"]
    A --> D[("SQLite<br/>users, trips")]
    R --> S["Simpanan lokal<br/>sesi dan mode lokal"]
    R --> J["routes.json<br/>data rute contoh"]
```

Penjelasan singkat:

- Lapisan dipisah (layar, notifier, repository), sehingga penyimpanan bisa diganti dari lokal ke API tanpa mengubah layar.
- Semua panggilan API melewati logging di aplikasi, dan server mencatat setiap permintaan dengan id permintaan.
- Kata sandi disimpan di server sebagai hash scrypt. Token berlaku 7 hari.

## 4. Demo langsung

Alur utama:

1. Daftar atau masuk.
2. Pilih asal Tebet dan tujuan Bandara Soekarno-Hatta, isi jam tiba beberapa jam ke depan (jam yang sudah lewat ditolak).
3. Cari rute, tunjukkan kartu hasil dan labelnya.
4. Simpan salah satu opsi, buka daftar tersimpan.
5. Ubah, hapus, lalu tekan Urungkan.

Kondisi gagal (pilih satu):

- Isi jam tiba `25:99`: muncul "Format jam harus HH:mm".
- Matikan backend lalu muat ulang daftar: muncul pesan kesalahan dengan tombol Coba Lagi. Nyalakan backend lagi, tekan Coba Lagi.

Persiapan: latih dua kali, rekam video cadangan, siapkan akun yang sudah terdaftar. Jalur cadangan bila backend bermasalah: mode lokal (`--dart-define=STORAGE=local`).

## 5. Pengujian dan UAT

Pengujian otomatis: unit test dan widget test Flutter, test backend, dan test aksesibilitas, semuanya dijalankan di CI.

**UAT (ISI SENDIRI).** Penguji sebaiknya orang yang cocok dengan profil pengguna.

| Penguji (inisial, peran) | Perangkat | Skenario | Hasil (lulus atau gagal) | Catatan |
|---|---|---|---|---|
| | | Daftar dan masuk | | |
| | | Cari rute yang valid | | |
| | | Simpan, ubah, hapus perjalanan | | |
| | | Input tidak valid | | |
| | | Masuk dengan kata sandi salah | | |

Satu temuan penting dan tindak lanjutnya (ISI SENDIRI):

- Temuan:
- Tindak lanjut (issue dan commit yang memperbaikinya):
- Bila masih terbuka, dampak bagi pengguna:

## Temuan bug, perbaikan, dan fitur kecil

- **Temuan bug:** draf issue di `docs/issues-draft.md`, ditambah temuan UAT.
- **Perbaikan:** kerjakan di cabang `v1.0_dev` dengan test, dan tutup issue lewat commit `Fixes #nomor`.
- **Fitur kecil yang dipertimbangkan:** pemilih jam, peringatan perjalanan ganda, tarik-untuk-segarkan pada daftar tersimpan.

## Daftar periksa sebelum presentasi

- [ ] Aplikasi dan backend berjalan, demo sudah dilatih
- [ ] Video demo cadangan tersimpan
- [ ] UAT dilakukan dengan penguji nyata dan hasilnya tercatat
- [ ] Minimal satu bug diperbaiki dengan test, dan issue-nya tertutup
- [ ] Angka jumlah test diperbarui dari CI
- [ ] Bagian yang belum selesai (lokasi, notifikasi, server) disampaikan terus terang
