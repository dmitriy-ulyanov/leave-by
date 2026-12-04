# 01. Identifikasi risiko: sesi login disimpan tanpa enkripsi

Risiko yang dipilih: **penyimpanan sensitif** (dari pilihan izin perangkat, penyimpanan sensitif, log).

## Ringkasan

Pada fitur login, token sesi, id, email, dan nama pengguna disimpan tanpa enkripsi di penyimpanan lokal aplikasi. Pemicunya adalah akses ke perangkat atau, di versi web, skrip yang berjalan di halaman. Yang terpapar adalah email dan nama, serta akses ke API sebagai pengguna selama 7 hari (baca, ubah, hapus perjalanan). Keluar akun tidak mencabut token di server.

## Rincian

| Unsur | Isi |
|---|---|
| Fitur | Autentikasi: sesi login yang tersimpan supaya pengguna tetap masuk setelah aplikasi ditutup |
| Lokasi di kode | `lib/features/auth/data/session_store.dart` (`SharedPrefsSessionStore`), `lib/features/auth/data/auth_json.dart` |
| Yang disimpan | Kunci `auth_session` berisi JSON: token JWT, id pengguna, email, nama. Ditulis apa adanya lewat `prefs.setString(...)` |
| Pemicu | 1. Orang yang menguasai perangkat atau cadangannya membaca berkas penyimpanan aplikasi. 2. Di versi web, kode apa pun yang berjalan di halaman (misalnya XSS atau ekstensi browser berbahaya) membaca `localStorage`. 3. Perangkat dipakai bergantian tanpa keluar akun |
| Data terpapar | Email dan nama pengguna |
| Akses terpapar | Token berlaku 7 hari (`JWT_EXPIRE_DAYS` di `backend/app/security.py`). Pemegang token dapat memanggil `GET /api/trips`, `PUT /api/trips/{id}`, `DELETE /api/trips/{id}`, dan `GET /api/auth/me` sebagai pengguna |
| Yang membatasi dampak | Kata sandi tidak disimpan di perangkat. Tidak ada endpoint untuk mengganti kata sandi atau email, jadi akun tidak bisa direbut permanen |
| Yang memperburuk | Keluar akun hanya menghapus salinan lokal (`AuthNotifier.signOut` memanggil `store.clear()`). Server tidak punya pencabutan token, jadi token yang sudah bocor tetap sah sampai kedaluwarsa |
| Penilaian | Kemungkinan sedang (umumnya butuh akses ke perangkat atau halaman). Dampak sedang (data perjalanan dan identitas, bukan data keuangan) |

## Mengapa bukan dua pilihan lain

- **Izin perangkat:** saat ini aplikasi hanya meminta izin INTERNET. Lokasi dan notifikasi belum dibuat, jadi risikonya belum nyata.
- **Log:** kata sandi, token, dan email sudah disamarkan dan diuji (`test/core/logging/`, `backend/tests/test_logging.py`). Risiko tersisa kecil: layar Log Aplikasi dapat menyalin log ke papan klip.

## Cara membuktikan

- Versi web: buka DevTools browser, tab Application, Local Storage. Kunci sesi terlihat sebagai teks biasa.
- Windows: setelah masuk, cari berkas `shared_preferences.json` di folder `%APPDATA%`. Isinya sama.
- Android: periksa apakah `android:allowBackup` aktif di `android/app/src/main/AndroidManifest.xml` (belum diverifikasi).

## Status

Belum dimitigasi. Temuan ini dicatat sebagai issue berlabel `security`.
