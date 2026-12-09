import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_service.dart';
import 'services/local_database_service.dart';
import 'services/preferences_service.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final state = AppState(
    apiService: ApiService(),
    database: LocalDatabaseService(),
    preferences: PreferencesService(),
  );

  state.initialize();

  runApp(PustakaApp(state: state));
}