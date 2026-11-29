import '../core/api/api_client.dart';
import '../models/dashboard_statistics.dart';
import '../models/prediction_result.dart';
import '../models/user_account.dart';
import '../models/visitor_record.dart';

class VisitorRepository {
  const VisitorRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<VisitorRecord>> loadRecords() async {
    final response = await _apiClient.get('registros?limit=50');
    return (response['registros'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(VisitorRecord.fromJson)
        .toList();
  }

  Future<void> addRecord({required String fecha, required int hora, required int personas}) async {
    await _apiClient.post('registros', {'fecha': fecha, 'hora': hora, 'personas': personas});
  }

  Future<PredictionResult> predict({required String fecha, required int hora}) async {
    final response = await _apiClient.post('predicciones', {'fecha': fecha, 'hora': hora});
    return PredictionResult.fromJson(response['prediccion'] as Map<String, dynamic>? ?? {});
  }

  Future<DashboardStatistics> loadStatistics() async {
    final response = await _apiClient.get('estadisticas');
    return DashboardStatistics.fromJson(response);
  }

  Future<List<UserAccount>> loadUsers() async {
    final response = await _apiClient.get('usuarios');
    return (response['usuarios'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(UserAccount.fromJson)
        .toList();
  }

  Future<void> promote(String userId) async {
    await _apiClient.patch('usuarios/$userId/promote', {});
  }
}
