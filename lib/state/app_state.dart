import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/local_database_service.dart';
import '../services/preferences_service.dart';

/// Hasil operasi yang dipakai UI untuk menampilkan SnackBar.
enum OperationStatus {
  /// Request API berhasil dan data tersimpan.
  success,

  /// Request API gagal tetapi data lokal tetap diperbarui (mode offline).
  failureOffline,

  /// Operasi benar-benar gagal.
  failure,
}

class OperationResult {
  final OperationStatus status;
  /// Kunci terjemahan pesan (lihat AppLocalizations).
  final String messageKey;
  final Book? book;

  const OperationResult(this.status, this.messageKey, {this.book});
}

/// Sumber kebenaran (single source of truth) untuk daftar buku, tema, dan bahasa.
///
/// Alur sinkronisasi saat aplikasi dibuka ([initialize]):
///   1. Baca preferensi (tema & bahasa).
///   2. Muat `books.json` dari penyimpanan lokal.
///   3. Jika masih kosong -> GET 5 data dari REST API lalu simpan ke `books.json`.
class AppState extends ChangeNotifier {
  AppState({
    required this.apiService,
    required this.database,
    required this.preferences,
  });

  final ApiService apiService;
  final LocalDatabaseService database;
  final PreferencesService preferences;

  // ------------------------------------------------------------------ state
  List<Book> _books = <Book>[];
  List<Book> get books => List<Book>.unmodifiable(_books);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _storageError;
  String? get storageError => _storageError;

  /// true jika data belum ada sama sekali (kosong & gagal ambil API).
  bool get isCatalogEmptyAndFailed => _books.isEmpty && _errorMessage != null;

  bool _initialized = false;
  bool get initialized => _initialized;

  String _databasePath = '-';
  String get databasePath => _databasePath;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Locale _locale = const Locale('id');
  Locale get locale => _locale;

  int get totalBooks => _books.length;
  int get readCount => _books.where((b) => b.isRead).length;
  int get notReadCount => _books.where((b) => !b.isRead).length;

  /// ID lokal = timestamp agar unik. API memakai rentang id 1..100,
  /// sehingga data baru harus punya id berbeda.
  int get _nextLocalId {
    final now = DateTime.now().millisecondsSinceEpoch;
    final highestLocal = _books
        .map((b) => b.id)
        .where((id) => id > 1000)
        .fold<int>(1000, (max, id) => id > max ? id : max);
    return now > highestLocal ? now : highestLocal + 1;
  }

  Book? bookById(int id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  // ----------------------------------------------------------- initialization
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // 1. Preferensi tema & bahasa.
    final prefs = await preferences.load();
    _themeMode = prefs['isDarkMode'] == true ? ThemeMode.dark : ThemeMode.light;
    _locale = Locale(prefs['languageCode']?.toString() ?? 'id');
    notifyListeners();

    // 2 & 3. Muat data lokal, ambil dari API bila kosong.
    await loadBooks(forceRefresh: false);
  }

  Future<void> loadBooks({bool forceRefresh = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Muat data tersimpan terlebih dahulu.
      _books = await database.loadBooks();
      _databasePath = await database.databasePath();

      // Jika masih kosong, panggil API GET untuk 5 data awal.
      // Saat refresh manual, data API digabung (tidak menghapus buku lokal).
      if (_books.isEmpty || forceRefresh) {
        final result = await apiService.fetchInitialBooks(
          limit: AppConfig.initialFetchLimit,
        );
        if (result.success && result.data != null) {
          final fetched = result.data!;
          if (_books.isEmpty) {
            _books = fetched;
          } else {
            final existingIds = _books.map((b) => b.id).toSet();
            _books = <Book>[
              ..._books,
              ...fetched.where((b) => !existingIds.contains(b.id)),
            ];
          }
          await _persist();
        } else if (_books.isEmpty) {
          _errorMessage = 'Koneksi gagal. Periksa jaringan Anda.';
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  // ------------------------------------------------------------------ CRUD
  Future<OperationResult> addBook({
    required String title,
    required String author,
  }) async {
    final book = Book(
      id: _nextLocalId,
      title: title.trim(),
      author: author.trim(),
      isRead: false,
      latitude: 0.0,
      longitude: 0.0,
    );

    // POST ke REST API memakai NIM sebagai userId.
    // Bila jaringan gagal/lambat, buku tetap disimpan lokal ("offline mode")
    // agar pengguna tidak terjebak di loading; status API dapat disinkronkan
    // kembali saat refresh berikutnya.
    final response = await _guard(
      () => apiService.createBook(book, nim: AppConfig.apiNim),
    );

    _books = <Book>[book, ..._books];
    await _persist();
    notifyListeners();

    if (!response.success) {
      return const OperationResult(OperationStatus.failureOffline, 'bookAddOffline');
    }
    return OperationResult(OperationStatus.success, 'bookAdded', book: book);
  }

  Future<OperationResult> toggleReadStatus(int id) async {
    final index = _books.indexWhere((b) => b.id == id);
    if (index < 0) {
      return const OperationResult(OperationStatus.failure, 'statusUpdateFailed');
    }

    final updated = _books[index].copyWith(isRead: !_books[index].isRead);
    final response = await _guard(
      () => apiService.updateBook(updated, nim: AppConfig.apiNim),
    );

    _books = List<Book>.from(_books)..[index] = updated;
    await _persist();
    notifyListeners();

    if (!response.success) {
      return const OperationResult(OperationStatus.failureOffline, 'statusUpdatedOffline');
    }
    return const OperationResult(OperationStatus.success, 'statusUpdated');
  }

  Future<OperationResult> deleteBook(int id) async {
    if (!_books.any((b) => b.id == id)) {
      return const OperationResult(OperationStatus.failure, 'bookDeleteFailed');
    }

    final response = await _guard(() => apiService.deleteBook(id));

    _books = _books.where((b) => b.id != id).toList();
    await _persist();
    notifyListeners();

    if (!response.success) {
      return const OperationResult(OperationStatus.failureOffline, 'bookDeleteOffline');
    }
    return const OperationResult(OperationStatus.success, 'bookDeleted');
  }

  /// Menjalankan request API; exception/error jaringan diubah menjadi gagal.
  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() request) async {
    try {
      return await request();
    } catch (_) {
      return ApiResult<T>.fail('error');
    }
  }

  /// Simpan ke books.json. Kegagalan I/O tidak boleh membuat UI berputar terus,
  /// sehingga dicatat sebagai pesan error dan proses tetap diselesaikan.
  Future<void> _persist() async {
    try {
      await database.saveBooks(_books);
      _storageError = null;
    } catch (_) {
      _storageError = 'Gagal menyimpan ke penyimpanan lokal';
    }
  }

  // ------------------------------------------------------------ preferences
  Future<void> setDarkMode(bool value) async {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await preferences.save(<String, dynamic>{
      'isDarkMode': value,
      'languageCode': _locale.languageCode,
    });
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    await preferences.save(<String, dynamic>{
      'isDarkMode': isDarkMode,
      'languageCode': locale.languageCode,
    });
  }
}
