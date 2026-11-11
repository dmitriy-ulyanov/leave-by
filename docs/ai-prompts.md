# Prompt AI dan catatan pemeriksaan

Dosen meminta tiga hal untuk setiap tugas yang memakai AI: alat apa yang dipakai, prompt apa yang diberikan, dan bagian kode mana yang saya periksa atau perbaiki sendiri. Saya juga harus bisa menjelaskan kode yang saya kumpulkan.

Cara membaca file ini:
- Bagian **bertanda (FAKTA)** sudah terisi dari riwayat pekerjaan. Cek dan sesuaikan kalau ada yang tidak sesuai dengan yang benar-benar terjadi.
- Bagian **bertanda (ISI SENDIRI)** harus ditulis dengan kata-kata sendiri. Pertanyaan pemandunya ada di bawahnya.

## Alat AI yang dipakai (FAKTA)

Claude (Anthropic) lewat aplikasi chat, dalam satu percakapan panjang dari awal sampai sekarang.

## Cara saya memakai AI (ISI SENDIRI, boleh pakai kalimat ini kalau sesuai)

AI menulis draf kode, test, dan dokumen. Saya yang menentukan topik dan nama aplikasi, menyetujui rencana, menjalankan `flutter analyze` dan `flutter test` di komputer saya, mengirim hasilnya, dan membereskan masalah lingkungan di komputer saya sendiri. Kode baru dianggap selesai hanya setelah lulus di komputer saya.

## Prompt per tugas (FAKTA, ringkasan apa yang saya minta)

| Tugas | Ringkasan prompt saya |
|---|---|
| P1 dan P2 | Menempelkan teks tugas dan tautan repo awal, lalu mengganti topik menjadi aplikasi rekomendasi waktu dan moda berangkat ke bandara atau stasiun (dengan menjelaskan masalah TransJakarta, KRL, Kereta Bandara, taksi online). Meminta README (masalah, pengguna, manfaat, fitur) dan spesifikasi arsitektur bergaya prompt |
| P3 | Belum dikerjakan sesuai tugas (memberi dokumen P2 ke AI dan meminta arsitektur, prototype, routing). Prompt-nya sudah disiapkan di bagian P3 di bawah |
| P4 | Menyetujui rencana dua fitur ber-state-management: Planner dan Perjalanan Tersimpan |
| P5 | Menempelkan teks tugas dan menyetujui memakai fitur Perjalanan Tersimpan dengan penyimpanan lokal |
| P6 | Menempelkan teks tugas dan menyetujui backend FastAPI buatan sendiri |
| P7 | Menempelkan teks tugas dan menyetujui urutan fitur lanjutan: autentikasi, lokasi, notifikasi (baru autentikasi yang dikerjakan) |
| P8 | Menempelkan teks tugas (layout adaptif, keyboard-safe, aksesibilitas, feedback aksi; empat screenshot) |

Prompt lengkapnya ada di riwayat percakapan. Kalau dosen meminta, saya bisa menunjukkannya.

## Bagian yang saya periksa dan perbaiki sendiri (ISI SENDIRI)

Berikut hal-hal yang memang terjadi di komputer saya. Tulis ulang dengan kata-kata sendiri, hanya yang benar-benar saya lakukan.

- Menjalankan `flutter analyze` dan `flutter test` di setiap tahap dan mengirim hasilnya ke AI. Jumlah test yang lulus naik dari 15 menjadi 125.
- Menyiapkan lingkungan: memasang Flutter SDK (unduhan terputus, diulang dengan HTTP/1.1), memasang Android SDK 36 dan Build-Tools 28.0.3, memindahkan Android SDK ke `C:\AndroidSdk` karena jalurnya mengandung spasi.
- Menemukan bahwa port 8000 diblokir Windows (winerror 10013), lalu memakai port 8765.
- Menemukan bahwa `git push` gagal karena kredensial lama, menghapusnya, dan mencabut token GitHub yang sempat tampil di terminal.
- Menghapus `test/widget_test.dart` bawaan Flutter yang membuat test gagal.
- Merapikan tag Git sehingga menunjuk ke commit yang lulus semua test.
- Menentukan sendiri: nama aplikasi "Leave By", pilihan backend FastAPI, pilihan tiga fitur lanjutan, dan menunda demo.

Tambahkan satu atau dua hal lain yang saya temukan atau ubah sendiri, misalnya:
1. Apa satu kesalahan atau keanehan yang saya temukan di kode dari AI, dan bagaimana saya memperbaikinya?
2. Bagian mana yang awalnya saya tidak paham lalu saya tanyakan?

## Latihan: bisakah saya menjelaskan ini? (ISI SENDIRI, jawab dengan kata-kata sendiri)

Dosen berhak meminta saya menjelaskan kode. Jawab pertanyaan ini di buku catatan, lalu cek dengan membuka file yang disebut.

1. Bagaimana `DepartureCalculator` menghitung waktu berangkat paling lambat, dan apa bedanya untuk moda berjadwal dan tanpa jadwal? (`lib/features/planner/domain/departure_calculator.dart`)
2. Apa gunanya `SavedTripRepository` sebagai antarmuka, dan apa yang berubah ketika penyimpanan lokal diganti API? (`lib/features/saved_trips/data/`)
3. Apa arti `AsyncLoading`, `AsyncData`, dan `AsyncError`, dan bagaimana tombol Coba Lagi memuat ulang data? (`planner_notifier.dart`, `saved_trips_screen.dart`)
4. Bagaimana aplikasi mencegah pengguna menekan tombol kirim dua kali? (`saved_trip_form_notifier.dart`)
5. Bagaimana kata sandi disimpan di server, dan mengapa tidak disimpan apa adanya? (`backend/app/security.py`)
6. Bagaimana token dipakai setiap kali aplikasi memanggil API? (`remote_saved_trip_repository.dart`, `backend/app/auth.py`)
7. Mengapa respons server dibaca sebagai UTF-8 secara eksplisit? (`remote_saved_trip_repository.dart`)

## P3: Generate arsitektur dari dokumen P2

Alat AI: (isi)

Prompt:

```text
Read the attached specification (ARCHITECTURE.md) for the Flutter app "Leave By".
Generate the architecture for it with these parts:
1. Prototype: a description of each screen (Planner, Saved Trips list, Saved Trip form, Login, Register) as a mock UI.
2. Project structure: folders and files, following the structure in the specification.
3. Routing: how navigation between screens works and what app_routes.dart contains.
4. Reusable widgets: which widgets are shared and what each one does.
5. Models and repositories: fields and responsibilities.
Keep to the stack, code rules and entities in the specification. Do not add features that are not in it.
```

Hasil: (tempel ringkasan atau tautan ke file hasil)

Yang saya periksa atau ubah sendiri: (isi)

## Catatan untuk reviewer per tugas

- **P4 (state management):** `lib/features/planner/application/planner_notifier.dart`, `lib/features/saved_trips/application/`. Alur: widget memanggil method notifier, notifier mengubah state, widget membangun ulang lewat `ref.watch`. Test di `test/features/`.
- **P5 (penyimpanan lokal):** `lib/features/saved_trips/data/local_saved_trip_repository.dart`, model di `domain/saved_trip.dart`, test di `test/features/saved_trips/data/`.
- **P6 (API):** `lib/features/saved_trips/data/remote_saved_trip_repository.dart`, backend di `backend/app/main.py`, test di `test/features/saved_trips/data/`.
- **P7 (autentikasi):** `backend/app/auth.py`, `lib/features/auth/`.
- **P8 (UI):** lihat bagian "Lokasi kode P8" di `README.md`, test di `test/ui/`.
