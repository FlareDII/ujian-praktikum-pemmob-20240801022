// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Katalog Buku';

  @override
  String get bookCatalog => 'Katalog Buku';

  @override
  String get addBook => 'Tambah Buku';

  @override
  String get delete => 'Hapus';

  @override
  String get title => 'Judul';

  @override
  String get author => 'Penulis';

  @override
  String get readingStatus => 'Status Baca';

  @override
  String get notRead => 'Belum Dibaca';

  @override
  String get read => 'Sudah Dibaca';

  @override
  String get location => 'Lokasi';

  @override
  String get bookInfo => 'Informasi Buku';

  @override
  String get bookId => 'ID Buku';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterBookTitle => 'Masukkan judul buku';

  @override
  String get enterAuthorName => 'Masukkan nama penulis';

  @override
  String get enterApp => 'Masuk ke Aplikasi';

  @override
  String get bookCollection => 'Koleksi Buku Saya';

  @override
  String get summarySettings => 'Ringkasan & Pengaturan';

  @override
  String get bookDetail => 'Detail Buku';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get close => 'Tutup';

  @override
  String get titleRequired => 'Judul buku tidak boleh kosong';

  @override
  String get authorRequired => 'Nama penulis tidak boleh kosong';

  @override
  String get loading => 'Memuat...';

  @override
  String get loadingBooks => 'Memuat daftar buku...';

  @override
  String get savingBook => 'Menyimpan buku...';

  @override
  String get deletingBook => 'Menghapus buku...';

  @override
  String get updatingStatus => 'Memperbarui status...';

  @override
  String get bookAdded => 'Buku berhasil ditambahkan';

  @override
  String get bookAddOffline => 'Buku disimpan lokal (server tidak terjangkau)';

  @override
  String get bookAddFailed => 'Gagal menambahkan buku ke server';

  @override
  String get bookDeleted => 'Buku berhasil dihapus';

  @override
  String get bookDeleteOffline =>
      'Buku dihapus lokal (server tidak terjangkau)';

  @override
  String get bookDeleteFailed => 'Gagal menghapus buku dari server';

  @override
  String get statusUpdated => 'Status baca berhasil diperbarui';

  @override
  String get statusUpdatedOffline =>
      'Status diperbarui lokal (server tidak terjangkau)';

  @override
  String get statusUpdateFailed => 'Gagal memperbarui status baca di server';

  @override
  String get connectionError => 'Koneksi gagal. Periksa jaringan Anda.';

  @override
  String deleteConfirm(String title) {
    return 'Hapus \"$title\" dari koleksi?';
  }

  @override
  String get yesDelete => 'Ya, Hapus';

  @override
  String get emptyCatalog => 'Koleksi buku masih kosong';

  @override
  String get emptyCatalogHint => 'Tambahkan buku baru melalui tombol di bawah.';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get refresh => 'Muat Ulang';

  @override
  String get dataRefreshed => 'Daftar buku berhasil dimuat ulang';

  @override
  String get storageWarning => 'Penyimpanan Lokal Bermasalah';

  @override
  String get totalBooks => 'Total Buku';

  @override
  String get readCount => 'Sudah Dibaca';

  @override
  String get notReadCount => 'Belum Dibaca';

  @override
  String get statistics => 'Statistik Koleksi';

  @override
  String get settings => 'Pengaturan';

  @override
  String get language => 'Bahasa';

  @override
  String get indonesian => 'Indonesia';

  @override
  String get english => 'Inggris';

  @override
  String get studentProfile => 'Profil Mahasiswa';

  @override
  String get name => 'Nama';

  @override
  String get nim => 'NIM';

  @override
  String get studyProgram => 'Program Studi';

  @override
  String get campus => 'Kampus';

  @override
  String get semester => 'Semester';

  @override
  String coordinates(String lat, String lng) {
    return 'Latitude: $lat, Longitude: $lng';
  }

  @override
  String get markAsRead => 'Tandai Sudah Dibaca';

  @override
  String get markAsNotRead => 'Tandai Belum Dibaca';

  @override
  String get addAnotherBook => 'Tambah Buku Lagi';

  @override
  String get welcomeTagline =>
      'Catat koleksi buku milikmu dan pantau progres bacaanmu.';

  @override
  String get splashCaption => 'Ujian Praktikum Pemrograman Mobile';

  @override
  String get studentName => 'Nama Mahasiswa';

  @override
  String get knownAs => 'Dikenal Sebagai';

  @override
  String get identity => 'Identitas';
}
