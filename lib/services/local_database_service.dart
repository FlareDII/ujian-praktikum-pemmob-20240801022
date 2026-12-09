import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

/// Penyimpanan lokal persisten.
///
/// - Android/iOS/desktop: file `books.json` di direktori dokumen (path_provider).
/// - Web: `localStorage` lewat shared_preferences (path_provider tidak tersedia
///   di web, sehingga tanpa fallback ini penyimpanan selalu gagal).
///
/// shared_preferences juga dipakai sebagai cadangan bila penulisan file gagal,
/// agar data pengguna tidak hilang.
class LocalDatabaseService {
  static const String _fileName = 'books.json';
  static const String _prefsKey = 'books_json_v1';

  /// Path/nama backend yang sedang dipakai (ditampilkan di halaman Pengaturan).
  Future<String> databasePath() async {
    if (kIsWeb) return 'localStorage: $_prefsKey';

    try {
      final file = await _file();
      return file.path;
    } catch (_) {
      return 'localStorage: $_prefsKey';
    }
  }

  /// `true` jika belum ada data tersimpan.
  Future<bool> isEmpty() async => (await loadBooks()).isEmpty;

  Future<List<Book>> loadBooks() async {
    // 1. Coba file lokal (mobile/desktop).
    if (!kIsWeb) {
      try {
        final file = await _file();
        if (await file.exists()) {
          final books = _decode(await file.readAsString());
          if (books.isNotEmpty) return books;
        }
      } catch (_) {
        // Lanjut ke cadangan shared_preferences.
      }
    }

    // 2. Cadangan / web: shared_preferences.
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return <Book>[];
      return _decode(raw);
    } catch (_) {
      return <Book>[];
    }
  }

  Future<void> saveBooks(List<Book> books) async {
    final payload = jsonEncode(books.map((b) => b.toJson()).toList());

    var savedSomewhere = false;

    // 1. File lokal (mobile/desktop).
    if (!kIsWeb) {
      try {
        final file = await _file();
        if (!await file.parent.exists()) {
          await file.parent.create(recursive: true);
        }
        await file.writeAsString(payload, flush: true);
        savedSomewhere = true;
      } catch (_) {
        // Gagal menulis file -> coba shared_preferences.
      }
    }

    // 2. Cadangan / web.
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, payload);
      savedSomewhere = true;
    } catch (_) {
      // Diabaikan; status akhir ditentukan oleh savedSomewhere.
    }

    if (!savedSomewhere) {
      throw const FileSystemException(
        'Tidak ada media penyimpanan yang tersedia',
      );
    }
  }

  Future<void> clear() async {
    if (!kIsWeb) {
      try {
        final file = await _file();
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Abaikan, lanjut hapus cadangan.
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } catch (_) {
      // Diabaikan.
    }
  }

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  List<Book> _decode(String content) {
    if (content.trim().isEmpty) return <Book>[];
    final decoded = jsonDecode(content);
    if (decoded is! List) return <Book>[];
    return decoded.whereType<Map<String, dynamic>>().map(Book.fromJson).toList();
  }
}
