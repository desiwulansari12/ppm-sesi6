# NusaInfo – Informasi Publik untuk Masyarakat

Aplikasi Flutter untuk menampilkan, melihat detail, dan membuat pengumuman publik
dengan memanfaatkan REST API [JSONPlaceholder](https://jsonplaceholder.typicode.com).

> **Transparan • Aktual • Untuk Semua**

## Fitur

- Daftar pengumuman (`GET /posts`) dengan pull-to-refresh
- Detail pengumuman beserta komentar (`GET /posts/{id}/comments`)
- Buat pengumuman baru dengan validasi form (`POST /posts`)
- Penanganan state: loading, error/offline (dengan tombol "Coba Lagi"), dan data kosong

## Teknologi

- Flutter & Dart
- Package [`http`](https://pub.dev/packages/http)
- Base URL: `https://jsonplaceholder.typicode.com`

## Struktur Folder

```
lib/
├── models/
│   └── post.dart              # Model Post & Comment (fromJson / toJson)
├── services/
│   └── post_service.dart      # getPosts, getComments, createPost
├── screens/
│   ├── home_screen.dart       # Daftar pengumuman
│   ├── detail_screen.dart     # Detail + komentar
│   └── add_post_screen.dart   # Form buat pengumuman
└── main.dart
```

## Cara Menjalankan

```bash
git clone https://github.com/<username>/nusa_info.git
cd nusa_info
flutter pub get
flutter run
```

## Screenshot

### 1. Halaman Utama (Daftar Pengumuman)
![Home Screen](screenshots/1-halaman-utama.jpg)

### 2. Halaman Detail Pengumuman & Komentar
![Detail Screen](screenshots/2-halaman-detail.jpg)

### 3. Halaman Buat Pengumuman
![Add Post Screen](screenshots/3-halaman-pengumuman.jpg)

### 4. Validasi Form Kosong
![Validasi Form](screenshots/4-formkosong.jpg)

### 5. Tampilan Error / Offline
![Error Offline](screenshots/5-error-offline.png)

### 6. SnackBar Sukses ("Pengumuman berhasil dibuat!")
![SnackBar Sukses](screenshots/6-snackbar.jpg)

## Catatan

- JSONPlaceholder hanya mensimulasikan `POST`; data baru tidak benar-benar tersimpan di server.
- API tidak menyediakan tanggal dan kode instansi, sehingga ditampilkan
  berdasarkan simulasi dari `id` dan `userId`.

## Identitas

| | |
|---|---|
| Nama | Desi wulansari |
| NIM | <20240040215> |
| Kelas | <TEKNIK INFORMATIKA - D> |