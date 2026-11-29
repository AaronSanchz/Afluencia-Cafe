import '../core/api/api_client.dart';
import '../models/app_user.dart';

class AuthRepository {
  const AuthRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<(String, AppUser)> login(String correo, String contrasena) async {
    final response = await _apiClient.post('auth/login', {
      'correo': correo,
      'contrasena': contrasena,
    });
    final userJson = response['usuario'] as Map<String, dynamic>? ?? {};
    return ((response['token'] ?? '').toString(), AppUser.fromJson(userJson));
  }

  Future<AppUser> currentUser() async {
    final response = await _apiClient.get('auth/me');
    return AppUser.fromJson(response['usuario'] as Map<String, dynamic>? ?? {});
  }
}
