class Book {
  final int id;
  final String title;
  final String author;
  final bool isRead;
  final double latitude;
  final double longitude;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.isRead = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  /// `true` jika koordinat pernah diisi (buku dari API = 0.0, 0.0).
  bool get hasCoordinate => latitude != 0.0 || longitude != 0.0;

  /// Membuat objek dari JSON
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? 'Penulis Demo ${_toInt(json['userId'])}').toString(),
      isRead: _toBool(json['isRead']),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  /// Konversi ke JSON untuk disimpan ke file lokal / dikirim ke API.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'author': author,
      'isRead': isRead,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Payload POST ke jsonplaceholder (wajib menyertakan userId yang bernilai NIM).
  Map<String, dynamic> toPostJson({String? nimOverride}) {
    return <String, dynamic>{
      'title': title,
      'author': author,
      'latitude': latitude,
      'longitude': longitude,
      'isRead': isRead,
      'userId': int.tryParse(nimOverride ?? '') ?? _toInt(nimOverride),
    };
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    bool? isRead,
    double? latitude,
    double? longitude,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isRead: isRead ?? this.isRead,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  /// Parsing angka yang toleran (String, int, double, null).
  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  @override
  String toString() =>
      'Book(id: $id, title: $title, author: $author, isRead: $isRead, '
      'lat: $latitude, lng: $longitude)';
}
