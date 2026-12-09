import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';

/// Tema & bahasa diambil langsung dari [AppState] lewat InheritedNotifier,
/// sehingga seluruh pohon widget ikut ter-rebuild saat preferensi berubah.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope belum dipasang di atas widget ini.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope belum dipasang di atas widget ini.');
    return scope!.notifier!;
  }
}

/// Pintasan terjemahan: `context.l10n.bookCatalog`.
extension L10nShortcut on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  AppState get appState => AppScope.of(this);

  ColorScheme get scheme => Theme.of(this).colorScheme;

  /// Tampilkan SnackBar pesan berdasarkan kunci terjemahan.
  void showMessage(String text, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(this);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? Theme.of(this).colorScheme.error : null,
          content: Text(text),
        ),
      );
  }

  /// Label NIM untuk header halaman.
  String get nimLabel => AppConfig.nim;
}
