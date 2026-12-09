import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../state/app_scope.dart';

/// Halaman 5 — Ringkasan & Statistik / Pengaturan.
/// Statistik Sudah vs Belum Dibaca, switch bahasa ID/EN, switch dark mode,
/// dan profil mahasiswa.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.summarySettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
        children: [
          if (state.storageError != null) ...[
            Card(
              color: scheme.errorContainer,
              child: ListTile(
                leading: Icon(Icons.storage_rounded, color: scheme.onErrorContainer),
                title: Text(
                  l10n.storageWarning,
                  style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  state.storageError!,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            l10n.statistics,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _StatisticsCard(
            total: state.totalBooks,
            read: state.readCount,
            notRead: state.notReadCount,
            readLabel: l10n.readCount,
            notReadLabel: l10n.notReadCount,
            totalLabel: l10n.totalBooks,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.settings,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  secondary: Icon(
                    state.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(l10n.darkMode),
                  subtitle: Text(
                    state.isDarkMode ? '🌙' : '☀️',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: state.isDarkMode,
                  onChanged: (value) => state.setDarkMode(value),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.translate_rounded, color: scheme.primary),
                  title: Text(l10n.language),
                  subtitle: Text(
                    state.locale.languageCode == 'en' ? l10n.english : l10n.indonesian,
                  ),
                  trailing: _LanguageSwitcher(
                    locale: state.locale,
                    l10n: l10n,
                    onChanged: state.setLocale,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.language,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: _LanguageChoice(
                      label: l10n.indonesian,
                      flag: '🇮🇩',
                      selected: state.locale.languageCode == 'id',
                      onTap: () => state.setLocale(const Locale('id')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LanguageChoice(
                      label: l10n.english,
                      flag: '🇬🇧',
                      selected: state.locale.languageCode == 'en',
                      onTap: () => state.setLocale(const Locale('en')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.studentProfile,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _ProfileCard(l10n: l10n, databasePath: state.databasePath),
        ],
      ),
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({
    required this.total,
    required this.read,
    required this.notRead,
    required this.readLabel,
    required this.notReadLabel,
    required this.totalLabel,
  });

  final int total;
  final int read;
  final int notRead;
  final String readLabel;
  final String notReadLabel;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : read / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    label: readLabel,
                    value: read,
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBox(
                    label: notReadLabel,
                    value: notRead,
                    icon: Icons.schedule_rounded,
                    color: scheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  totalLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  '$total',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitcher extends StatelessWidget {
  const _LanguageSwitcher({
    required this.locale,
    required this.l10n,
    required this.onChanged,
  });

  final Locale locale;
  final AppLocalizations l10n;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: 'id', label: Text('ID')),
        ButtonSegment(value: 'en', label: Text('EN')),
      ],
      selected: {locale.languageCode == 'en' ? 'en' : 'id'},
      onSelectionChanged: (values) => onChanged(Locale(values.first)),
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({
    required this.label,
    required this.flag,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String flag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.l10n, required this.databasePath});

  final AppLocalizations l10n;
  final String databasePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primary,
                  child: Text(
                    AppConfig.studentName.trim().isEmpty
                        ? '?'
                        : AppConfig.studentName.trim().split(' ').map((e) => e[0]).take(2).join(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfig.studentName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.nim}: ${AppConfig.nim}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppConfig.studyProgram} • ${AppConfig.semester}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _ProfileRow(label: l10n.studyProgram, value: AppConfig.studyProgram),
            _ProfileRow(label: l10n.campus, value: '${AppConfig.faculty}, ${AppConfig.campus}'),
            _ProfileRow(label: l10n.semester, value: AppConfig.semester),
            _ProfileRow(label: l10n.nim, value: AppConfig.nim),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.storage_rounded, size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    databasePath,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
