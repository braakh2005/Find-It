import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';

/// Central access point for FindIt's report data.
class ReportRepository {
  List<Map<String, dynamic>> get allReports => MockData.reports;
  Map<String, dynamic>? getById(String id) => MockData.getReportById(id);
  List<Map<String, dynamic>> byOwner(String email) => MockData.getReportsByOwner(email);
  List<Map<String, dynamic>> byType(String type) => MockData.getReportsByType(type);
  ValueNotifier<int> get changes => MockData.reportsNotifier;
}
