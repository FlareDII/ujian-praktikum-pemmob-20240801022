import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ujian_praktikum/app.dart';
import 'package:flutter_ujian_praktikum/config/app_config.dart';
import 'package:flutter_ujian_praktikum/models/book.dart';
import 'package:flutter_ujian_praktikum/services/local_database_service.dart';
import 'package:flutter_ujian_praktikum/services/preferences_service.dart';
import 'package:flutter_ujian_praktikum/state/app_state.dart';
import 'package:flutter_ujian_praktikum/services/api_service.dart';

class _FakeApiService extends ApiService {
  _FakeApiService() : super(baseUrl: 'https://example.invalid');

  @override
  Future<ApiResult<List<Book>>> fetchInitialBooks({int limit = 5}) async {
    return const ApiResult.ok(<Book>[
      Book(id: 1, title: 'Laskar Pelangi', author: 'Andrea Hirata'),
      Book(id: 2, title: 'Bumi Manusia', author: 'Pramoedya Ananta Toer', isRead: true),
    ]);
  }
}

class _FakeDatabase extends LocalDatabaseService {
  List<Book> stored = <Book>[];

  @override
  Future<List<Book>> loadBooks() async => stored;

  @override
  Future<void> saveBooks(List<Book> books) async => stored = books;

  @override
  Future<String> databasePath() async => 'C:/fake/books.json';
}

class _FakePreferences extends PreferencesService {
  @override
  Future<Map<String, dynamic>> load() async => <String, dynamic>{};

  @override
  Future<void> save(Map<String, dynamic> values) async {}
}

void main() {
  Future<AppState> pumpApp(WidgetTester tester) async {
    final state = AppState(
      apiService: _FakeApiService(),
      database: _FakeDatabase(),
      preferences: _FakePreferences(),
    );
    await state.initialize();
    await tester.pumpWidget(PustakaApp(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('Splash menampilkan NIM dan tombol masuk', (tester) async {
    await pumpApp(tester);

    expect(find.text(AppConfig.nim), findsWidgets);
    expect(find.text('Masuk ke Aplikasi'), findsOneWidget);

    await tester.tap(find.text('Masuk ke Aplikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Katalog Buku'), findsWidgets);
    expect(find.text('Laskar Pelangi'), findsOneWidget);
    expect(find.text('Andrea Hirata'), findsOneWidget);
    expect(find.text('Belum Dibaca'), findsWidgets);
  });

  testWidgets('Katalog memakai GridView 2 kolom untuk NIM genap', (tester) async {
    expect(AppConfig.isEvenNim, isTrue);
    await pumpApp(tester);
    await tester.tap(find.text('Masuk ke Aplikasi'));
    await tester.pumpAndSettle();

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 2);
  });

  testWidgets('Bahasa bisa diganti ke Inggris di halaman pengaturan', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Masuk ke Aplikasi'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_rounded).first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Book Catalog'), findsWidgets);

    await tester.tap(find.text('ID'));
    await tester.pumpAndSettle();
    expect(find.text('Mode Gelap'), findsOneWidget);
  });

  testWidgets('Form tambah buku menolak input kosong', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Masuk ke Aplikasi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Buku').first);
    await tester.pumpAndSettle();

    expect(find.text('Ambil Titik Koordinat Lokasi'), findsNothing);
    expect(find.text('Mengambil lokasi...'), findsNothing);

    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Judul buku tidak boleh kosong'), findsWidgets);
  });

  testWidgets('Halaman detail menampilkan informasi buku dan status', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Masuk ke Aplikasi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Laskar Pelangi').first);
    await tester.pumpAndSettle();

    expect(find.text('Detail Buku'), findsOneWidget);
    expect(find.text('Informasi Buku'), findsOneWidget);
    expect(find.text('Tandai Sudah Dibaca'), findsOneWidget);
  });
}
