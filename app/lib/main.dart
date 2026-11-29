import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app/afluencia_cafe_app.dart';
import 'core/api/api_client.dart';
import 'features/session/session_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // El token se conserva cifrado entre aperturas; la URL se elige al compilar.
  const secureStorage = FlutterSecureStorage();
  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:10000/api',
  );
  final apiClient = ApiClient(baseUrl: apiBaseUrl, storage: secureStorage);
  final sessionViewModel = SessionViewModel(apiClient, secureStorage);
  await sessionViewModel.restoreSession();

  runApp(AfluenciaCafeApp(sessionViewModel: sessionViewModel));
}
