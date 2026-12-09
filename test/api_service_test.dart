import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_ujian_praktikum/config/app_config.dart';
import 'package:flutter_ujian_praktikum/models/book.dart';
import 'package:flutter_ujian_praktikum/services/api_service.dart';

void main() {
  group('ApiService', () {
    test('fetchInitialBooks memetakan response GET menjadi 5 Book', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['_limit'], '5');
        final data = List.generate(
          5,
          (i) => {
            'userId': i + 1,
            'id': i + 1,
            'title': 'Judul ${i + 1}',
            'body': 'body',
          },
        );
        return http.Response(jsonEncode(data), 200,
            headers: {'content-type': 'application/json'});
      });

      final service = ApiService(client: client);
      final result = await service.fetchInitialBooks(limit: 5);

      expect(result.success, isTrue);
      expect(result.data, hasLength(5));
      // Judul & penulis diganti dengan daftar buku nyata (AppConfig.seedBooks).
      expect(result.data!.first.title, AppConfig.seedBooks.first.$1);
      expect(result.data!.first.author, AppConfig.seedBooks.first.$2);
      expect(result.data!.first.isRead, isFalse);
      expect(result.data!.first.latitude, 0.0);
      expect(result.data!.last.title, AppConfig.seedBooks[4].$1);
    });

    test('createBook mengirim POST dengan userId = NIM', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['userId'], 20240801022);
        expect(body['title'], 'Laskar Pelangi');
        return http.Response(jsonEncode({'id': 101, ...body}), 201);
      });

      final service = ApiService(client: client);
      final result = await service.createBook(
        const Book(
          id: 999,
          title: 'Laskar Pelangi',
          author: 'Andrea Hirata',
          latitude: -6.1754,
          longitude: 106.8272,
        ),
        nim: '20240801022',
      );

      expect(result.success, isTrue);
    });

    test('deleteBook mengembalikan sukses untuk status 200', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/posts/1');
        return http.Response('{}', 200);
      });

      final result = await ApiService(client: client).deleteBook(1);
      expect(result.success, isTrue);
    });

    test('deleteBook mengembalikan gagal untuk status error', () async {
      final client = MockClient((request) async => http.Response('', 500));
      final result = await ApiService(client: client).deleteBook(1);
      expect(result.success, isFalse);
    });
  });
}
