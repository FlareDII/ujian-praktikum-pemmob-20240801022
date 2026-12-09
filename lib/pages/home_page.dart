import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../models/book.dart';
import '../state/app_state.dart';
import '../state/app_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/snack.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _deleting = false;

  Future<void> _openDetail(Book book) async {
    await Navigator.of(context).pushNamed(
      AppConfig.routeDetail,
      arguments: book.id,
    );
  }

  Future<void> _confirmDelete(Book book) async {
    final l10n = context.l10n;
    final state = AppScope.read(context);

    final confirmed = await Snack.confirm(
      context,
      title: l10n.delete,
      message: l10n.deleteConfirm(book.title),
      confirmLabel: l10n.yesDelete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);
    final result = await state.deleteBook(book.id);
    if (!mounted) return;
    setState(() => _deleting = false);

    if (result.status == OperationStatus.failure) {
      Snack.error(context, l10n.bookDeleteFailed);
    } else if (result.status == OperationStatus.failureOffline) {
      Snack.info(context, l10n.bookDeleteOffline);
    } else {
      Snack.success(context, l10n.bookDeleted);
    }
  }

  Future<void> _refresh() async {
    final l10n = context.l10n;
    final state = AppScope.read(context);
    await state.loadBooks(forceRefresh: true);
    if (!mounted) return;
    if (state.errorMessage != null) {
      Snack.error(context, l10n.connectionError);
    } else {
      Snack.success(context, l10n.dataRefreshed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = context.l10n;
    final books = state.books;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookCatalog),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: state.isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: l10n.summarySettings,
            onPressed: () => Navigator.of(context).pushNamed(AppConfig.routeSettings),
            icon: const Icon(Icons.settings_rounded),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: l10n.totalBooks,
                    value: '${state.totalBooks}',
                    icon: Icons.library_books_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStat(
                    label: l10n.readCount,
                    value: '${state.readCount}',
                    icon: Icons.check_circle_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStat(
                    label: l10n.notReadCount,
                    value: '${state.notReadCount}',
                    icon: Icons.schedule_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          if (state.isLoading && books.isEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.loadingBooks),
                ],
              ),
            )
          else if (books.isEmpty)
            _EmptyCatalog(
              l10n: l10n,
              onAdd: () => Navigator.of(context).pushNamed(AppConfig.routeAddBook),
              onRefresh: state.isLoading ? null : _refresh,
            )
          else
            RefreshIndicator(
              onRefresh: _refresh,
              child: _catalog(state.books, state.isLoading),
            ),
          if (_deleting || (state.isLoading && books.isNotEmpty))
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
                          Text(_deleting ? l10n.deletingBook : l10n.loading),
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

  Widget _catalog(List<Book> books, bool isLoading) {
    final columns = AppConfig.catalogColumns;
    final isGrid = columns > 1;

    final padding = const EdgeInsets.fromLTRB(16, 16, 16, 96);

    if (!isGrid) {
      final l10n = context.l10n;
      return ListView.separated(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: books.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final book = books[index];
          return _BookListTile(
            book: book,
            isReadLabel: l10n.read,
            notReadLabel: l10n.notRead,
            deleteLabel: l10n.delete,
            onTap: () => _openDetail(book),
            onDelete: () => _confirmDelete(book),
          );
        },
      );
    }

    return GridView.builder(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        // Tinggi tetap (bukan rasio) agar kartu tidak terlalu tinggi di layar lebar.
        mainAxisExtent: 248,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _BookGridCard(
          book: book,
          isReadLabel: context.l10n.read,
          notReadLabel: context.l10n.notRead,
          deleteLabel: context.l10n.delete,
          onTap: () => _openDetail(book),
          onDelete: () => _confirmDelete(book),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Widget pendukung katalog
// ---------------------------------------------------------------------------

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookGridCard extends StatelessWidget {
  const _BookGridCard({
    required this.book,
    required this.isReadLabel,
    required this.notReadLabel,
    required this.deleteLabel,
    required this.onTap,
    required this.onDelete,
  });

  final Book book;
  final String isReadLabel;
  final String notReadLabel;
  final String deleteLabel;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  BookCover(book: book, borderRadius: 0, showTitle: false),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: deleteLabel,
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        color: Colors.white,
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    right: 8,
                    child: ReadStatusBadge(
                      isRead: book.isRead,
                      label: book.isRead ? isReadLabel : notReadLabel,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookListTile extends StatelessWidget {
  const _BookListTile({
    required this.book,
    required this.isReadLabel,
    required this.notReadLabel,
    required this.deleteLabel,
    required this.onTap,
    required this.onDelete,
  });

  final Book book;
  final String isReadLabel;
  final String notReadLabel;
  final String deleteLabel;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 86,
                child: BookCover(book: book, showTitle: false),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ReadStatusBadge(
                      isRead: book.isRead,
                      label: book.isRead ? isReadLabel : notReadLabel,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: deleteLabel,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({
    required this.l10n,
    required this.onAdd,
    this.onRefresh,
  });

  final AppLocalizations l10n;
  final VoidCallback onAdd;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        Icon(Icons.menu_book_rounded, size: 96, color: context.scheme.outline),
        const SizedBox(height: 20),
        Text(
          l10n.emptyCatalog,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.emptyCatalogHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.scheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 24),
        Center(
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addBook),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ),
      ],
    );
  }
}
