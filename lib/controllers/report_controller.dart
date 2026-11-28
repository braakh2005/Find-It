import 'package:flutter/foundation.dart';
import '../repositories/report_repository.dart';

/// Supplies report queries to the presentation layer.
class ReportController {
  ReportController({ReportRepository? repository})
      : _repository = repository ?? ReportRepository();

  final ReportRepository _repository;

  List<Map<String, dynamic>> get reports => _repository.allReports;
  ValueListenable<int> get reportsChanges => _repository.changes;
  Map<String, dynamic>? getReport(String id) => _repository.getById(id);
  List<Map<String, dynamic>> getReportsByOwner(String email) =>
      _repository.byOwner(email);
  List<Map<String, dynamic>> getReportsByType(String type) =>
      _repository.byType(type);
}
