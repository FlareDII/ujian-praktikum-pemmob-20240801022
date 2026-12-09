import 'package:flutter/material.dart';

class AppConfig {
  AppConfig._();

  /// --- IDENTITAS MAHASISWA -------------------------------------------------
  static const String nim = '20240801022';
  static const String studentName = 'Mohammad Rasya ferdiansyah';
  static const String studyProgram = 'Teknik Informatika';
  static const String faculty = 'Fakultas Ilmu Komputer';
  static const String campus = 'Universitas Esa Unggul';
  static const String semester = 'Semester 5';

  /// --- ATURAN NIM ----------------------------------------------------------
  static bool get isEvenNim {
    final lastDigit = int.tryParse(nim.isEmpty ? '0' : nim[nim.length - 1]);
    return (lastDigit ?? 0).isEven;
  }
  static int get catalogColumns => isEvenNim ? 2 : 1;

  /// --- REST API ------------------------------------------------------------
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String postsEndpoint = '$baseUrl/posts';
  static const int initialFetchLimit = 5;
  static const String deleteEndpoint = '$baseUrl/posts';
  static const String apiNim = nim;

  /// Judul & penulis buku sungguhan untuk melengkapi data awal dari API.
  ///
  /// jsonplaceholder hanya menyediakan `id`, `title` (lorem ipsum Latin) dan
  /// `userId`, tanpa kolom author. Agar katalog terlihat wajar, judul/penulis
  /// dari API diganti berurutan dengan daftar di bawah. Jumlah buku tetap
  /// mengikuti jumlah data yang dikembalikan API (`_limit=5`).
  /// Silakan ubah/tambah di sini sesuai koleksi Anda.
  static const List<(String, String)> seedBooks = <(String, String)>[
    ('Laskar Pelangi', 'Andrea Hirata'),
    ('Bumi Manusia', 'Pramoedya Ananta Toer'),
    ('Cantik Itu Luka', 'Eka Kurniawan'),
    ('Perahu Kertas', 'Dee Lestari'),
    ('Pulang', 'Leila S. Chudori'),
    ('Api Sejarah', 'Ahmad Mansur Suryanegara'),
    ('Negeri 5 Menara', 'Ahmad Fuadi'),
    ('Filosofi Teras', 'Henry Manampiring'),
  ];

  /// --- NAMA FILE LOCAL DATABASE -------------------------------------------
  static const String databaseFileName = 'books.json';

  /// --- NAMA ROUTE ----------------------------------------------------------
  static const String routeSplash = '/';
  static const String routeHome = '/home';
  static const String routeAddBook = '/add-book';
  static const String routeDetail = '/detail';
  static const String routeSettings = '/settings';

  /// --- TEMA ----------------------------------------------------------------
  static Color get seedColor => isEvenNim ? const Color(0xFF3F51B5) : const Color(0xFF00796B);
  static const String appName = 'PustakaKu';
  static const List<String> coverPalette = <String>[
    '#3F51B5', '#5C6BC0', '#7986CB', '#303F9F', '#1A237E', '#283593',
    '#6A1B9A', '#00897B', '#F4511E', '#8E24AA',
  ];

  static Color coverColorFor(int id) {
    final hex = coverPalette[id.abs() % coverPalette.length].replaceFirst('#', '0xFF');
    return Color(int.parse(hex));
  }
}
