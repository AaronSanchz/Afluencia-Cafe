import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../data/auth_repository.dart';
import '../../data/visitor_repository.dart';
import '../../models/app_user.dart';

/// Mantiene la cuenta activa y las dependencias que usan las vistas por rol.
class SessionViewModel extends ChangeNotifier {
  SessionViewModel(ApiClient apiClient, this._storage)
      : _authRepository = AuthRepository(apiClient),
        visitors = VisitorRepository(apiClient);

  final FlutterSecureStorage _storage;
  final AuthRepository _authRepository;
  final VisitorRepository visitors;
  AppUser? user;
  bool isRestoring = true;
  bool isBusy = false;
  String? errorMessage;

  Future<void> restoreSession() async {
    try {
      final token = await _storage.read(key: 'token_sesion');
      if (token != null && token.isNotEmpty) user = await _authRepository.currentUser();
    } catch (_) {
      await _storage.delete(key: 'token_sesion');
      user = null;
    } finally {
      isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> login(String correo, String contrasena) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();
    try {
      final (token, loggedUser) = await _authRepository.login(correo, contrasena);
      await _storage.write(key: 'token_sesion', value: token);
      user = loggedUser;
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token_sesion');
    user = null;
    errorMessage = null;
    notifyListeners();
  }
}
