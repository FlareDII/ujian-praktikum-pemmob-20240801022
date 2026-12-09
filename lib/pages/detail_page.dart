import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/book.dart';
import '../state/app_state.dart';
import '../state/app_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/snack.dart';

/// Halaman 4 — Detail Buku.
/// Menampilkan informasi lengkap, koordinat perolehan (LBS), dan tombol
/// ubah status baca.
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, this.bookId, this.book});

  final int? bookId;
  final Book? book;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isUpdating = false;

  Book? _resolveBook(AppState state) {
    final id = widget.bookId ?? widget.book?.id;
    if (id == null) return widget.book;
    return state.bookById(id) ?? widget.book;
  }

  Future<void> _toggleStatus(Book book) async {
    final l10n = context.l10n;
    final state = AppScope.read(context);
    setState(() => _isUpdating = true);
    final result = await state.toggleReadStatus(book.id);
    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (result.status == OperationStatus.success) {
      Snack.success(context, l10n.statusUpdated);
    } else if (result.status == OperationStatus.failureOffline) {
      Snack.info(context, l10n.statusUpdatedOffline);
    } else {
      Snack.error(context, l10n.statusUpdateFailed);
    }
  }

  Future<void> _delete(Book book) async {
    final l10n = context.l10n;
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await Snack.confirm(
      context,
      title: l10n.delete,
      message: l10n.deleteConfirm(book.title),
      confirmLabel: l10n.yesDelete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isUpdating = true);
    final result = await state.deleteBook(book.id);
    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (result.status == OperationStatus.success) {
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.bookDeleted)));
    } else if (result.status == OperationStatus.failureOffline) {
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.bookDeleteOffline)));
    } else {
      Snack.error(context, l10n.bookDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = _resolveBook(state);

    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.bookDetail)),
        body: Center(child: Text(l10n.emptyCatalog)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookDetail),
        actions: [
          IconButton(
            tooltip: l10n.delete,
            onPressed: _isUpdating ? null : () => _delete(book),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    height: 156,
                    child: BookCover(book: book, borderRadius: 16),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.person_outline_rounded,
                                size: 16, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                book.author,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ReadStatusBadge(
                          isRead: book.isRead,
                          label: book.isRead ? l10n.read : l10n.notRead,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '#${book.id}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _InfoSection(
                title: l10n.readingStatus,
                children: [
                  _InfoRow(
                    icon: book.isRead ? Icons.check_circle_rounded : Icons.schedule_rounded,
                    label: l10n.readingStatus,
                    value: book.isRead ? l10n.read : l10n.notRead,
                    valueColor: book.isRead ? const Color(0xFF2E7D32) : scheme.outline,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _InfoSection(
                title: l10n.bookInfo,
                children: [
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: l10n.author,
                    value: book.author,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.tag_rounded,
                    label: l10n.bookId,
                    value: '#${book.id}',
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _isUpdating ? null : () => _toggleStatus(book),
                icon: Icon(book.isRead ? Icons.undo_rounded : Icons.check_rounded),
                label: Text(book.isRead ? l10n.markAsNotRead : l10n.markAsRead),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () async {
                        await Navigator.of(context).pushNamed(AppConfig.routeAddBook);
                      },
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addAnotherBook),
              ),
            ],
          ),
          if (_isUpdating)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.35),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 14),
                          Text(l10n.updatingStatus),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13.5)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
