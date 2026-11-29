
import '../repositories/report_repository.dart';
import '../models/report_model.dart';

// Supplies report queries to the presentation layer.
class ReportController {
  ReportController({ReportRepository? repository})
      : _repository = repository ?? ReportRepository();

  final ReportRepository _repository;

  // جلب جميع التقارير من قاعدة البيانات.
  Future<List<ReportModel>> get reports {
    return _repository.getAllReportsFromDatabase();
  }

  // جلب تقرير محدد باستخدام رقمه.
  Future<ReportModel?> getReport(String id) {
    return _repository.getReportFromDatabaseById(id);
  }

  // جلب تقارير مستخدم محدد.
  Future<List<ReportModel>> getReportsByOwner(String email) {
    return _repository.getReportsFromDatabaseByOwner(email);
  }

  // جلب التقارير حسب النوع LOST أو FOUND.
  Future<List<ReportModel>> getReportsByType(String type) async {
    final allReports = await _repository.getAllReportsFromDatabase();

    return allReports.where((report) {
      return report.type.toUpperCase() == type.toUpperCase();
    }).toList();
  }
}
