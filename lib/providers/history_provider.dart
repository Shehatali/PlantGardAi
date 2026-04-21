import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/database_helper.dart';

class HistoryProvider with ChangeNotifier {
  List<Map<String, dynamic>> _historyList = [];

  List<Map<String, dynamic>> get historyList => _historyList;

  HistoryProvider() {
    loadHistory();
  }

  Future<void> loadHistory() async {
    _historyList = await DatabaseHelper.instance.queryAllRows();
    notifyListeners();
  }

  Future<void> saveDiagnosis(String imagePath, String diseaseName, String confidence, String treatment) async {
    final Map<String, dynamic> row = {
      DatabaseHelper.columnImagePath: imagePath,
      DatabaseHelper.columnDiseaseName: diseaseName,
      DatabaseHelper.columnConfidence: confidence,
      DatabaseHelper.columnTreatmentPlan: treatment,
      DatabaseHelper.columnTimestamp: DateTime.now().toIso8601String(),
    };
    await DatabaseHelper.instance.insert(row);
    await loadHistory();
  }

  Future<void> deletePrediction(int id, String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Continue if file block error triggers
    }
    await DatabaseHelper.instance.delete(id);
    await loadHistory();
  }
}
