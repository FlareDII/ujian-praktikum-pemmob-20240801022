import 'package:flutter/material.dart';

/// Utility SnackBar agar pesan UX konsisten di seluruh halaman.
class Snack {
  Snack._();

  static void success(BuildContext context, String message) {
    _show(context, message, isError: false);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, isError: true);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, isError: null);
  }

  static void _show(BuildContext context, String message, {required bool? isError}) {
    if (!context.mounted) return;
    final scheme = Theme.of(context).colorScheme;
    final icon = isError == null
        ? Icons.info_outline_rounded
        : isError
            ? Icons.error_outline_rounded
            : Icons.check_circle_outline_rounded;
    final color = isError == true ? scheme.error : Colors.lightGreenAccent.shade200;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  /// Dialog konfirmasi; mengembalikan `true` bila pengguna menekan tombol konfirmasi.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
