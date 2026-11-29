import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Reune la comunicacion HTTP y agrega el token en las rutas protegidas.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this._storage,
    http.Client? client,
  })  : _baseUrl = baseUrl.replaceFirst(RegExp(r'/$'), ''),
        _client = client ?? http.Client();

  final String _baseUrl;
  final FlutterSecureStorage _storage;
  final http.Client _client;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);
  Future<Map<String, dynamic>> post(String path, Map<String, Object?> body) =>
      _send('POST', path, body: body);
  Future<Map<String, dynamic>> patch(String path, Map<String, Object?> body) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final normalizedPath = path.replaceFirst(RegExp(r'^/+'), '');
    final uri = Uri.parse('$_baseUrl/$normalizedPath');
    final token = await _storage.read(key: 'token_sesion');
    final headers = <String, String>{'Content-Type': 'application/json; charset=utf-8'};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(const Duration(seconds: 20));
          break;
        case 'POST':
          response = await _client.post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 20));
          break;
        case 'PATCH':
          response = await _client.patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 20));
          break;
        default:
          throw StateError('Metodo HTTP no admitido: $method');
      }
    } catch (_) {
      throw const ApiException(
        'No se pudo conectar con la API. Revisa la URL y que el servidor este activo.',
      );
    }

    final decoded = _decode(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        decoded['mensaje']?.toString() ?? 'La solicitud no pudo completarse.',
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  Map<String, dynamic> _decode(List<int> bytes) {
    if (bytes.isEmpty) return <String, dynamic>{};
    try {
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, dynamic>) return value;
    } catch (_) {
      // Una respuesta no JSON se convierte en un error legible para la vista.
    }
    return <String, dynamic>{};
  }
}
