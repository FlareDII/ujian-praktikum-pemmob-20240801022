import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../state/app_scope.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/snack.dart';

/// Halaman 3 — Tambah Buku Baru.
/// Form dengan validasi input, loading state, dan SnackBar.
/// (Fitur LBS/koordinat dihapus; buku baru memakai koordinat default 0.0, 0.0.)
class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final state = AppScope.read(context);

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) {
      final titleEmpty = _titleController.text.trim().isEmpty;
      Snack.error(context, titleEmpty ? l10n.titleRequired : l10n.authorRequired);
      return;
    }

    setState(() => _isSaving = true);
    OperationResult result;
    try {
      result = await state.addBook(
        title: _titleController.text,
        author: _authorController.text,
      );
    } catch (_) {
      result = const OperationResult(OperationStatus.failure, 'bookAddFailed');
    }
    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (result.status) {
      case OperationStatus.success:
        Navigator.of(context).pop(true);
      case OperationStatus.failureOffline:
        Navigator.of(context).pop(false);
        Snack.info(context, l10n.bookAddOffline);
      case OperationStatus.failure:
        Snack.error(context, l10n.bookAddFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.addBook)),
        body: Stack(
          children: [
            Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.edit_note_rounded, color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.addBook,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      labelText: l10n.title,
                      hintText: l10n.enterBookTitle,
                      prefixIcon: const Icon(Icons.book_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.titleRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _authorController,
                    textCapitalization: TextCapitalization.words,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onFieldSubmitted: (_) {
                      if (!_isSaving) _save();
                    },
                    decoration: InputDecoration(
                      labelText: l10n.author,
                      hintText: l10n.enterAuthorName,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.authorRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(l10n.save),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            ),
            if (_isSaving) LoadingOverlay(message: l10n.savingBook),
          ],
        ),
      ),
    );
  }
}
