import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../state/app_scope.dart';
import 'home_page.dart';
import 'settings_page.dart';

/// Navigator.push antar halaman + BottomNavigationBar (Katalog & Ringkasan).
/// Tombol tengah memakai Navigator.pushNamed ke route Tambah Buku.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex.clamp(0, 1);

  final List<Widget> _pages = const <Widget>[
    HomePage(),
    SettingsPage(),
  ];

  Future<void> _openAddBook() async {
    final result = await Navigator.of(context).pushNamed(AppConfig.routeAddBook);
    if (!mounted) return;
    final l10n = context.l10n;
    if (result == true) {
      setState(() => _index = 0);
      context.showMessage(l10n.bookAdded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Dengarkan perubahan agar badge jumlah buku ikut ter-update.
    AppScope.of(context);

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBook,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addBook),
        tooltip: l10n.addBook,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_rounded),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: l10n.bookCatalog,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_rounded),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l10n.summarySettings,
          ),
        ],
      ),
    );
  }
}
