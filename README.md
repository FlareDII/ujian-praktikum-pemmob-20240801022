# 📚 PustakaKu — Aplikasi Koleksi Buku

Aplikasi Flutter untuk mencatat koleksi buku yang dimiliki atau ingin dibaca,
dibuat untuk **Ujian Praktikum Pemrograman Mobile**.

---

## ✨ Fitur

| Fitur | Penerapan |
|---|---|
| **5 halaman inti** | Splash/Onboarding, Katalog, Tambah Buku, Detail Buku, Ringkasan & Pengaturan |
| **Navigasi** | `Navigator.pushNamed` (Named Routes), `Navigator.pushReplacementNamed`, `BottomNavigationBar`/`NavigationBar` |
| **REST API** | GET 5 data awal, POST buku baru, PUT status baca, DELETE buku |
| **Koordinat** | Fitur LBS dihapus; buku baru memakai koordinat default `(0.0, 0.0)` |
| **Database lokal** | Persisten ke `books.json` via `path_provider` |
| **Lokalisasi** | `app_id.arb` + `app_en.arb` (Generated Localization, default **ID**) |
| **UX** | Validasi input, indikator loading, SnackBar, konfirmasi hapus |
| **Tema** | `ThemeData` kustom (Indigo/Biru untuk NIM Genap) + switch Light/Dark |
| **Model** | `Book` dengan `id`, `title`, `author`, `isRead`, `latitude`, `longitude`, `fromJson()`, `toJson()` |

---

## 🗂️ Struktur Proyek

```
lib/
├── config/app_config.dart           # NIM, identitas, endpoint, aturan genap/ganjil
├── models/book.dart                 # Model Book + fromJson/toJson
├── services/
│   ├── api_service.dart             # GET / POST / PUT / DELETE jsonplaceholder
│   ├── local_database_service.dart  # books.json (path_provider) + cadangan shared_preferences
│   └── preferences_service.dart     # Simpan tema & bahasa
├── state/
│   ├── app_state.dart               # Sumber data utama (ChangeNotifier)
│   └── app_scope.dart               # InheritedNotifier + extension context.l10n
├── theme/app_theme.dart             # ThemeData light & dark
├── pages/
│   ├── splash_page.dart             # 1. Splash / Onboarding (NIM)
│   ├── main_shell.dart              # NavigationBar + FAB tambah buku
│   ├── home_page.dart               # 2. Katalog (GridView 2 kolom)
│   ├── add_book_page.dart           # 3. Tambah buku (form + validasi)
│   ├── detail_page.dart             # 4. Detail + ubah status baca
│   └── settings_page.dart           # 5. Statistik + bahasa + dark mode + profil
├── widgets/
│   ├── book_cover.dart              # Sampul & badge status
│   └── snack.dart                   # Helper SnackBar & dialog konfirmasi
├── l10n/app_id.arb, app_en.arb      # Terjemahan
├── app.dart                         # MaterialApp, tema, locale, routes
└── main.dart                        # Bootstrap + sinkronisasi awal
```

---

## ⚙️ Konfigurasi Penting

Semua pengaturan statis ada di **`lib/config/app_config.dart`**:

```dart
static const String nim = '20240801022';     // ← NIM Anda
static const String studentName = 'Mohammad Rasya ferdiansyah';
```

### Mengubah data buku awal (dari API)

Endpoint `jsonplaceholder.typicode.com/posts` hanya berisi teks dummy Latin
(*"sunt aut facere repellat..."*) dan tidak punya kolom `author`. Supaya katalog
terlihat wajar, judul & penulis diganti dengan daftar buku nyata di
`lib/config/app_config.dart`:

```dart
static const List<(String, String)> seedBooks = <(String, String)>[
  ('Laskar Pelangi', 'Andrea Hirata'),
  ('Bumi Manusia', 'Pramoedya Ananta Toer'),
  ...
];
```

Jumlah buku tetap mengikuti data API (5), sedangkan `isRead = false` dan
koordinat `(0.0, 0.0)` sesuai ketentuan soal.

> ⚠️ Data ini hanya terisi saat `books.json` masih kosong. Jika aplikasi sudah
> pernah dijalankan, hapus dulu `books.json` atau uninstall aplikasi agar
> daftar baru dimuat.

### Warna & layout otomatis mengikuti NIM

```dart
static bool get isEvenNim => ...;          // digit terakhir genap?
static int get catalogColumns => isEvenNim ? 2 : 1;   // 2 kolom GridView / 1 kolom ListView
static Color get seedColor => isEvenNim ? Color(0xFF3F51B5) : Color(0xFF00796B);
```

Judul & penulis memakai `AppConfig.seedBooks` (lihat bagian di atas);
`isRead = false` dan koordinat `(0.0, 0.0)` sesuai ketentuan soal. Jika daftar
`seedBooks` kosong, penulis jatuh ke `Penulis Demo {userId}`.

### Payload POST

```
POST https://jsonplaceholder.typicode.com/posts
{
  "title": "Laskar Pelangi",
  "author": "Andrea Hirata",
  "latitude": -6.1754,
  "longitude": 106.8272,
  "isRead": false,
  "body": "Buku koleksi ...",
  "userId": 20240801022     // ← NIM
}
```

---

## 🔄 Alur Sinkronisasi Data

1. Buka aplikasi → baca preferensi (tema & bahasa).
2. Muat `books.json` dari `getApplicationDocumentsDirectory()`.
3. Jika **kosong** → `GET /posts?_limit=5` → simpan ke `books.json`.
4. Tambah/ubah/hapus → request API dulu, lalu simpan ulang ke `books.json`.
   Data lokal hanya berubah bila request API berhasil (konsisten dengan alur sinkronisasi).

> Tambahan: jsonplaceholder tidak menyimpan data, sehingga id buku baru
> memakai timestamp agar unik dan bisa di-DELETE (`DELETE /posts/{id}`).

---

## 📍 Koordinat

- Fitur **LBS (geolocator) dihapus** sesuai permintaan.
- Buku baru disimpan dengan koordinat default `(0.0, 0.0)`.
- Properti `latitude` & `longitude` tetap ada di model `Book` dan payload POST.
- Izin lokasi Android/iOS sudah dihapus dari manifest & Info.plist.

---

## 💾 Penyimpanan Lokal

- Data utama: `books.json` di direktori dokumen aplikasi (`path_provider`).
- Cadangan otomatis: `shared_preferences` (`books_json_v1`).
- Di web, `path_provider` tidak tersedia, jadi otomatis memakai `localStorage`.
- Jika **kedua** media gagal, halaman Pengaturan menampilkan kartu
  *"Penyimpanan Lokal Bermasalah"* beserta penyebabnya.

---

## 🌐 Lokalisasi

- Bahasa awal: **Indonesia**.
- Ganti bahasa via tombol **ID / EN** (SegmentedButton) di halaman Pengaturan.
- Teks yang diterjemahkan mencakup minimal: *Book Catalog, Add Book, Delete, Title, Author,
  Reading Status, Not Read, Read, Location, Dark Mode, Enter book title, Enter author name*, dst.

File terjemahan: `lib/l10n/app_id.arb` & `lib/l10n/app_en.arb`.
Regenerasi (otomatis saat `flutter run` / manual):

```bash
flutter gen-l10n
```

---

## ▶️ Menjalankan

```bash
flutter pub get
flutter run
```

Build:

```bash
flutter build apk --debug
```

---

## 🧪 Test

```bash
flutter test        # 14 test: model Book, ApiService (MockClient), widget & navigasi
flutter analyze
```
