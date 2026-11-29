import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../data/visitor_repository.dart';
import '../../models/dashboard_statistics.dart';
import '../../models/prediction_result.dart';
import '../../models/user_account.dart';

class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._repository);
  final VisitorRepository _repository;

  DashboardStatistics? statistics;
  List<UserAccount> users = [];
  PredictionResult? prediction;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  Future<void> loadDashboard() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final values = await Future.wait([_repository.loadStatistics(), _repository.loadUsers()]);
      statistics = values[0] as DashboardStatistics;
      users = values[1] as List<UserAccount>;
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> promote(UserAccount account) async {
    errorMessage = null;
    successMessage = null;
    try {
      await _repository.promote(account.id);
      successMessage = '${account.nombre} ahora tiene rol de administrador.';
      await loadDashboard();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    notifyListeners();
  }

  Future<void> predict({required String fecha, required int hora}) async {
    isLoading = true;
    prediction = null;
    errorMessage = null;
    notifyListeners();
    try {
      prediction = await _repository.predict(fecha: fecha, hora: hora);
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
