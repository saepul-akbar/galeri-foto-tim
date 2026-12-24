# Galeri Foto Tim

Aplikasi Galeri Foto merupakan proyek kelompok mata kuliah Pemrograman Berorientasi Objek (PBO) menggunakan Flutter dan Supabase.

## Anggota Kelompok

| Anggota                                  | Tugas |
|------------------------------------------|---|
| Mahasiswa A M SAEPUL AKBAR               | Setup proyek Flutter dan repository GitHub |
| Mahasiswa B SUBEKHI ARDIANSYAH           | Setup database dan konfigurasi Supabase |
| Mahasiswa C MUHAMMAD AT SAAL AUFA YANUAR | Form, dokumentasi, dan README |

## Teknologi yang Digunakan

- Flutter
- Dart
- Supabase
- Git dan GitHub
- Paket `supabase_flutter`
- Paket `image_picker`

## Persiapan Proyek

1. Pastikan Flutter dan Android Studio sudah terpasang.
2. Clone repository GitHub.
3. Jalankan `flutter pub get` melalui terminal pada folder proyek.
4. Siapkan file konfigurasi `env.json` sesuai konfigurasi Supabase yang diberikan oleh anggota kelompok.

## Menjalankan Aplikasi

1. Buka proyek di Android Studio.
2. Pastikan file konfigurasi `env.json` tersedia sesuai implementasi proyek.
3. Jalankan aplikasi melalui perangkat Android atau emulator.

## Struktur Proyek

```text
lib/
├── models/
├── services/
└── pages/

supabase/
└── setup.sql
```

## Catatan

- File `env.json` berisi konfigurasi lokal dan tidak boleh diunggah ke repository.
- Gunakan `env.example.json` sebagai contoh konfigurasi tanpa informasi rahasia.
- Perubahan kode dikirim melalui branch dan Pull Request sebelum digabungkan ke branch `main`.
