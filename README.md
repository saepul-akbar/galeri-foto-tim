# Galeri Foto – Kelompok <7>

Aplikasi Flutter untuk mengelola foto (Studi Kasus 1, PBO DTI3019).

## Anggota

| Peran | NIM | Nama |
| --- |  | --- |
| A – Repo & Integrasi | 25090022 | M. Saepul Akbar |
| B – Data & Halaman Galeri | 25090017 | Subekhi Ardiansyah |
| C – Form & Dokumentasi | 25090031 | Muhammad At Saal Aufa Yanuar |

## Setup Supabase

1. Buat bucket Storage bernama `photos` dan pastikan opsi **Public** diaktifkan.
2. Jalankan skrip [`supabase/setup.sql`](supabase/setup.sql) di SQL Editor Supabase (termasuk policy `select`, `insert`, `update`, dan `delete`).

## Cara menjalankan

1. Jalankan `flutter pub get`.
2. Salin `env.example.json` menjadi `env.json`, lalu isi URL dan anon key Supabase.
3. Jalankan `flutter run --dart-define-from-file=env.json`.