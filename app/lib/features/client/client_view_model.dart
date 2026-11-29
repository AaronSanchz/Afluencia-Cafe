import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../data/visitor_repository.dart';
import '../../models/prediction_result.dart';
import '../../models/visitor_record.dart';

class ClientViewModel extends ChangeNotifier {
  ClientViewModel(this._repository);
  final VisitorRepository _repository;

  List<VisitorRecord> records = [];
  PredictionResult? prediction;
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  String? successMessage;

  Future<void> loadRecords() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      records = await _repository.loadRecords();
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addRecord({required String fecha, required int hora, required int personas}) async {
    isSaving = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();
    try {
      await _repository.addRecord(fecha: fecha, hora: hora, personas: personas);
      successMessage = 'El conteo quedo guardado.';
      await loadRecords();
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> predict({required String fecha, required int hora}) async {
    isLoading = true;
    errorMessage = null;
    prediction = null;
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
