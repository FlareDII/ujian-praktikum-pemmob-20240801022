import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Preferensi ringan (tema & bahasa) disimpan sebagai `preferences.json`
/// agar pengaturan tetap tersimpan setelah aplikasi ditutup.
class PreferencesService {
  static const String _fileName = 'preferences.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  Future<Map<String, dynamic>> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return <String, dynamic>{};
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> save(Map<String, dynamic> values) async {
    try {
      final file = await _file();
      await file.writeAsString(jsonEncode(values), flush: true);
    } catch (_) {
      // Preferensi bukan data kritis: kegagalan penyimpanan diabaikan.
    }
  }
}
