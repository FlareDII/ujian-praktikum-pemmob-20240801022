import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'l10n/app_localizations.dart';
import 'models/book.dart';
import 'state/app_state.dart';
import 'state/app_scope.dart';
import 'theme/app_theme.dart';
import 'pages/add_book_page.dart';
import 'pages/detail_page.dart';
import 'pages/main_shell.dart';
import 'pages/splash_page.dart';

class PustakaApp extends StatelessWidget {
  const PustakaApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: Builder(
        builder: (context) {
          final appState = AppScope.of(context);
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: appState.themeMode,
            locale: appState.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: AppConfig.routeSplash,
            routes: {
              AppConfig.routeSplash: (_) => const SplashPage(),
              AppConfig.routeHome: (_) => const MainShell(),
              AppConfig.routeSettings: (_) => const MainShell(initialIndex: 1),
            },
            onGenerateRoute: (settings) {
              if (settings.name == AppConfig.routeAddBook) {
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => const AddBookPage(),
                );
              }
              if (settings.name == AppConfig.routeDetail) {
                final args = settings.arguments;
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => DetailPage(
                    bookId: args is int ? args : null,
                    book: args is Book ? args : null,
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
