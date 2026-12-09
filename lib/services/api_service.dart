import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/book.dart';

/// Hasil pemanggilan API yang membawa data sekaligus status keberhasilan.
class ApiResult<T> {
  final bool success;
  final T? data;
  final String? message;

  const ApiResult.ok(this.data) : success = true, message = null;
  const ApiResult.fail(this.message)
      : success = false,
        data = null;
}

/// Service komunikasi REST API jsonplaceholder.
///
/// Format permintaan dibuat sama seperti soal:
///   POST https://jsonplaceholder.typicode.com/posts
///   `{ "title": "...", "body": "...", "userId": <NIM> }`
///
/// Tambahan data author/latitude/longitude/isRead dikirim "best effort"
/// karena skema jsonplaceholder mengabaikan field di luar skema tsb.
class ApiService {
  ApiService({String? baseUrl, http.Client? client})
      : _baseUrl = baseUrl ?? 'https://jsonplaceholder.typicode.com',
        _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  /// Timeout singkat agar UI tidak menggantung lama saat jaringan lambat.
  static const Duration _timeout = Duration(seconds: 8);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_baseUrl$path').replace(queryParameters: query);

  /// GET 5 data awal. jsonplaceholder hanya punya `id`, `title` dan `userId`,
  /// sehingga judul/penulis diganti dengan daftar buku nyata di
  /// [AppConfig.seedBooks]; sisanya mengikuti ketentuan soal
  /// (isRead = false, koordinat 0.0, 0.0).
  Future<ApiResult<List<Book>>> fetchInitialBooks({int limit = 5}) async {
    try {
      final response = await _client
          .get(_uri('/posts', {'_limit': '$limit'}))
          .timeout(_timeout);

      if (response.statusCode != 200) {
        return ApiResult.fail('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return ApiResult.fail('Format response tidak valid');
      }

      final posts = decoded.whereType<Map<String, dynamic>>().toList();
      final seed = AppConfig.seedBooks;

      final books = <Book>[];
      for (var i = 0; i < posts.length; i++) {
        final json = posts[i];
        final template = seed.isEmpty ? null : seed[i % seed.length];
        final userId = _asInt(json['userId']);

        books.add(Book(
          id: _asInt(json['id']),
          title: template?.$1 ?? 'Buku Baru ${i + 1}',
          author: template?.$2 ?? 'Penulis Demo $userId',
          isRead: false,
          latitude: 0.0,
          longitude: 0.0,
        ));
      }
      return ApiResult.ok(books);
    } catch (e) {
      return ApiResult.fail(e.toString());
    }
  }

  /// POST buku baru. Mengembalikan id yang diberikan server (jsonplaceholder
  /// selalu mengembalikan id 101) atau null jika gagal.
  Future<ApiResult<Map<String, dynamic>>> createBook(Book book, {required String nim}) async {
    try {
      final payload = <String, dynamic>{
        'title': book.title,
        'author': book.author,
        'body': 'Buku koleksi ${book.title} oleh ${book.author}',
        'isRead': book.isRead,
        'latitude': book.latitude,
        'longitude': book.longitude,
        // Sesuai ketentuan: userId menyimpan NIM mahasiswa.
        'userId': int.tryParse(nim) ?? nim,
      };

      final response = await _client
          .post(
            _uri('/posts'),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
        return ApiResult.ok(decoded is Map<String, dynamic> ? decoded : <String, dynamic>{});
      }
      return ApiResult.fail('HTTP ${response.statusCode}');
    } catch (e) {
      return ApiResult.fail(e.toString());
    }
  }

  /// DELETE buku berdasarkan id.
  Future<ApiResult<void>> deleteBook(int id) async {
    try {
      final response = await _client.delete(_uri('/posts/$id')).timeout(_timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const ApiResult.ok(null);
      }
      return ApiResult.fail('HTTP ${response.statusCode}');
    } catch (e) {
      return ApiResult.fail(e.toString());
    }
  }

  /// PUT perubahan status baca (upaya sinkronisasi status ke server).
  Future<ApiResult<Map<String, dynamic>>> updateBook(Book book, {required String nim}) async {
    try {
      final payload = book.toJson()
        ..['userId'] = int.tryParse(nim) ?? nim
        ..['body'] = 'Status baca: ${book.isRead ? 'Sudah Dibaca' : 'Belum Dibaca'}';

      final response = await _client
          .put(
            _uri('/posts/${book.id}'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return ApiResult.ok(decoded is Map<String, dynamic> ? decoded : payload);
      }
      return ApiResult.fail('HTTP ${response.statusCode}');
    } catch (e) {
      return ApiResult.fail(e.toString());
    }
  }

  void dispose() => _client.close();

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
