import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ujian_praktikum/models/book.dart';

void main() {
  group('Model Book', () {
    test('fromJson membaca seluruh properti wajib', () {
      final book = Book.fromJson(<String, dynamic>{
        'id': 101,
        'title': 'Laskar Pelangi',
        'author': 'Andrea Hirata',
        'isRead': true,
        'latitude': -6.1754,
        'longitude': 106.8272,
      });

      expect(book.id, 101);
      expect(book.title, 'Laskar Pelangi');
      expect(book.author, 'Andrea Hirata');
      expect(book.isRead, isTrue);
      expect(book.latitude, closeTo(-6.1754, 0.000001));
      expect(book.longitude, closeTo(106.8272, 0.000001));
      expect(book.hasCoordinate, isTrue);
    });

    test('fromJson memakai nilai default untuk data API tanpa author/koordinat', () {
      final book = Book.fromJson(<String, dynamic>{
        'userId': 3,
        'id': 1,
        'title': 'sunt aut facere',
        'body': 'quia et suscipit',
      });

      expect(book.author, 'Penulis Demo 3');
      expect(book.isRead, isFalse);
      expect(book.latitude, 0.0);
      expect(book.longitude, 0.0);
      expect(book.hasCoordinate, isFalse);
    });

    test('toJson menghasilkan map lengkap dan bisa di-round-trip', () {
      const book = Book(
        id: 5,
        title: 'Bumi',
        author: 'Tere Liye',
        isRead: true,
        latitude: -6.914744,
        longitude: 107.60981,
      );

      final json = book.toJson();
      expect(json['id'], 5);
      expect(json['title'], 'Bumi');
      expect(json['author'], 'Tere Liye');
      expect(json['isRead'], isTrue);

      final restored = Book.fromJson(json);
      expect(restored.title, book.title);
      expect(restored.latitude, book.latitude);
    });

    test('toPostJson menyertakan NIM sebagai userId', () {
      const book = Book(id: 1, title: 'A', author: 'B', latitude: 1.0, longitude: 2.0);
      final payload = book.toPostJson(nimOverride: '20240801022');
      expect(payload['userId'], 20240801022);
      expect(payload['title'], 'A');
      expect(payload['latitude'], 1.0);
    });

    test('copyWith hanya mengubah properti yang diminta', () {
      const book = Book(id: 2, title: 'Laskar Pelangi', author: 'Andrea Hirata');
      final updated = book.copyWith(isRead: true);
      expect(updated.isRead, isTrue);
      expect(updated.title, book.title);
      expect(updated.id, book.id);
    });
  });
}
