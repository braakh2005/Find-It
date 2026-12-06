import 'package:flutter/foundation.dart';

import '../models/report_model.dart';
import '../services/api_service.dart';

class ReportRepository {
  // Convert API response data into a list of reports.
  List<ReportModel> _parseReports(dynamic data) {
    if (data is! List) return [];

    final reports = <ReportModel>[];

    for (final item in data) {
      if (item is! Map) continue;

      try {
        reports.add(
          ReportModel.fromMap(Map<String, dynamic>.from(item)),
        );
      } catch (e) {
        debugPrint('ReportRepository: skipped invalid report row: $e');
      }
    }

    return reports;
  }

  // Extract a list from common API response formats.
  dynamic _extractList(
      Map<String, dynamic> response, {
        String? listKey,
      }) {
    if (listKey != null && response[listKey] is List) {
      return response[listKey];
    }

    if (response['data'] is List) {
      return response['data'];
    }

    if (response['reports'] is List) {
      return response['reports'];
    }

    if (response['emails'] is List) {
      return response['emails'];
    }

    if (response['claims'] is List) {
      return response['claims'];
    }

    if (response['students'] is List) {
      return response['students'];
    }

    final data = response['data'];
    if (data is Map) {
      if (listKey != null && data[listKey] is List) {
        return data[listKey];
      }
      for (final key in ['data', 'reports', 'emails', 'claims', 'students']) {
        if (data[key] is List) return data[key];
      }
    }

    return const <dynamic>[];
  }

  // Extract a single object from common API response formats.
  Map<String, dynamic>? _extractObject(
      Map<String, dynamic> response, {
        required String objectKey,
      }) {
    dynamic value = response[objectKey];

    if (value == null) value = response['data'];

    if (value is Map) {
      // Some APIs wrap the object one level deeper in data.
      if (value[objectKey] is Map) {
        value = value[objectKey];
      }
      return Map<String, dynamic>.from(value as Map);
    }

    return null;
  }

  // Convert API response data into a list of maps.
  List<Map<String, dynamic>> _parseMaps(dynamic data) {
    if (data is! List) return [];

    final maps = <Map<String, dynamic>>[];
    for (final item in data) {
      if (item is Map) {
        maps.add(Map<String, dynamic>.from(item));
      }
    }
    return maps;
  }

  // Check whether an API request succeeded.
  bool _isSuccess(Map<String, dynamic> response) {
    return response['success'] == true;
  }

  // Get all visible reports.
  Future<List<ReportModel>> getAllReportsFromDatabase() async {
    final response = await ApiService.get('/reports');

    if (!_isSuccess(response)) {
      throw Exception(response['message'] ?? 'Failed to load reports');
    }

    return _parseReports(_extractList(response, listKey: 'reports'));
  }

  // Get reports belonging to a specific student.
  Future<List<ReportModel>> getReportsFromDatabaseByOwner(
      String ownerEmail,
      ) async {
    final email = Uri.encodeComponent(ownerEmail.trim());

    final response = await ApiService.get('/reports/owner/$email');

    if (!_isSuccess(response)) {
      throw Exception(response['message'] ?? 'Failed to load user reports');
    }

    return _parseReports(_extractList(response, listKey: 'reports'));
  }

  // Get one report by ID.
  Future<ReportModel?> getReportFromDatabaseById(String reportId) async {
    final id = int.tryParse(reportId);
    if (id == null) return null;

    final response = await ApiService.get('/reports/$id');

    if (!_isSuccess(response)) {
      debugPrint(
        'ReportRepository: get report failed: '
            '${response['message'] ?? response['statusCode']}',
      );
      return null;
    }

    final reportData = _extractObject(response, objectKey: 'report');
    if (reportData == null) {
      debugPrint(
        'ReportRepository: response did not contain report/data object.',
      );
      return null;
    }

    try {
      return ReportModel.fromMap(reportData);
    } catch (e) {
      debugPrint('ReportRepository: invalid report details: $e');
      return null;
    }
  }

  // Convert an API email list to strings.
  List<String> _parseEmails(dynamic data) {
    if (data is! List) return [];

    return data
        .map((item) {
      if (item is Map) {
        return (item['email'] ?? '').toString().trim();
      }
      return item.toString().trim();
    })
        .where((email) => email.isNotEmpty)
        .toList();
  }

  // Get emails of students who reported finding a lost item.
  Future<List<String>> getFoundByEmails(String reportId) async {
    final id = int.tryParse(reportId);
    if (id == null) return [];

    final response = await ApiService.get('/reports/$id/found-by');

    if (!_isSuccess(response)) return [];

    return _parseEmails(_extractList(response, listKey: 'emails'));
  }

  // Get emails of students who claimed a found item.
  Future<List<String>> getClaimedEmails(String reportId) async {
    final id = int.tryParse(reportId);
    if (id == null) return [];

    final response = await ApiService.get('/reports/$id/claimed-by');

    if (!_isSuccess(response)) return [];

    return _parseEmails(_extractList(response, listKey: 'emails'));
  }

  // Get a user's name using their email.
  Future<String> getUserNameByEmail(String email) async {
    final encodedEmail = Uri.encodeComponent(email.trim());

    final response = await ApiService.get(
      '/reports/user-name?email=$encodedEmail',
    );

    if (!_isSuccess(response)) return email;

    final data = response['data'] ?? response['user'] ?? response['name'];

    if (data is Map && data['name'] != null) {
      return data['name'].toString();
    }

    if (data is String && data.isNotEmpty) {
      return data;
    }

    return email;
  }

  // Register that a student found a lost item.
  Future<bool> markLostItemFound({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    final response = await ApiService.post(
      '/reports/$id/found-by',
      {
        'currentUserEmail': currentUserEmail.trim(),
      },
    );

    return _isSuccess(response);
  }

  // Mark a lost item as returned to its owner.
  Future<bool> markLostItemReturned({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    final response = await ApiService.patch(
      '/reports/$id/returned',
      {
        'currentUserEmail': currentUserEmail.trim(),
      },
    );

    return _isSuccess(response);
  }

  // Claim an item listed as found.
  Future<bool> claimFoundItem({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    final response = await ApiService.post(
      '/reports/$id/claim',
      {
        'currentUserEmail': currentUserEmail.trim(),
      },
    );

    return _isSuccess(response);
  }

  // Hand over a found item to the selected student.
  Future<bool> markFoundItemHandedOver({
    required String reportId,
    required String currentUserEmail,
    required String recipientEmail,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    final response = await ApiService.patch(
      '/reports/$id/handed-over',
      {
        'currentUserEmail': currentUserEmail.trim(),
        'recipientEmail': recipientEmail.trim(),
      },
    );

    return _isSuccess(response);
  }

  // Create a new report.
  Future<bool> createReport({
    required String title,
    required String type,
    required String category,
    required String location,
    required String date,
    required String time,
    required String description,
    required String ownerEmail,
    String? imagePath,
  }) async {
    if (title.trim().isEmpty ||
        category.trim().isEmpty ||
        location.trim().isEmpty ||
        date.trim().isEmpty ||
        description.trim().isEmpty ||
        !['LOST', 'FOUND'].contains(type.toUpperCase().trim())) {
      return false;
    }

    final response = await ApiService.post(
      '/reports',
      {
        'title': title.trim(),
        'type': type.toUpperCase().trim(),
        'category': category.trim(),
        'location': location.trim(),
        'date': date.trim(),
        'time': time.trim(),
        'description': description.trim(),
        'ownerEmail': ownerEmail.trim(),
        'imagePath': imagePath,
      },
    );

    return _isSuccess(response);
  }

  // Get all claims for the admin.
  Future<List<Map<String, dynamic>>> getAllClaimsFromDatabase({
    required String adminEmail,
  }) async {
    final email = Uri.encodeComponent(adminEmail.trim());

    final response = await ApiService.get(
      '/reports/admin/claims?adminEmail=$email',
    );

    if (!_isSuccess(response)) {
      return [];
    }

    return _parseMaps(_extractList(response, listKey: 'claims'));
  }

  // Approve or reject a pending claim.
  Future<bool> adminUpdateClaimStatus({
    required String adminEmail,
    required String claimId,
    required String newStatus,
  }) async {
    final id = int.tryParse(claimId);

    if (id == null || !['Approved', 'Rejected'].contains(newStatus)) {
      return false;
    }

    final response = await ApiService.patch(
      '/reports/admin/claims/$id',
      {
        'adminEmail': adminEmail.trim(),
        'newStatus': newStatus,
      },
    );

    return _isSuccess(response);
  }

  // Get all students for the admin.
  Future<List<Map<String, dynamic>>> getStudentsFromDatabase({
    required String adminEmail,
  }) async {
    final email = Uri.encodeComponent(adminEmail.trim());

    final response = await ApiService.get(
      '/reports/admin/students?adminEmail=$email',
    );

    if (!_isSuccess(response)) {
      return [];
    }

    final students = _parseMaps(_extractList(response, listKey: 'students'));

    return students.map((student) {
      final activeValue = student['is_active'] ?? student['isActive'];
      return {
        'id': student['id']?.toString() ?? '',
        'name': student['name']?.toString() ?? '',
        'email': student['email']?.toString() ?? '',
        'isActive': activeValue == true ||
            activeValue?.toString() == '1' ||
            activeValue?.toString().toLowerCase() == 'true',
      };
    }).toList();
  }

  // Activate or deactivate a student account.
  Future<bool> adminSetStudentActiveInDatabase({
    required String adminEmail,
    required String studentEmail,
    required bool isActive,
  }) async {
    final email = Uri.encodeComponent(studentEmail.trim());

    final response = await ApiService.patch(
      '/reports/admin/students/$email/status',
      {
        'adminEmail': adminEmail.trim(),
        'isActive': isActive,
      },
    );

    return _isSuccess(response);
  }

  // Update an existing report.
  Future<bool> updateReportInDatabase({
    required String reportId,
    required String currentUserEmail,
    required String title,
    required String description,
    required String location,
    required String category,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    if (title.trim().isEmpty ||
        description.trim().isEmpty ||
        location.trim().isEmpty ||
        category.trim().isEmpty) {
      return false;
    }

    final response = await ApiService.patch(
      '/reports/$id',
      {
        'currentUserEmail': currentUserEmail.trim(),
        'title': title.trim(),
        'description': description.trim(),
        'location': location.trim(),
        'category': category.trim(),
      },
    );

    return _isSuccess(response);
  }

  // Delete a report owned by the current student.
  Future<bool> deleteReportFromDatabase({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final id = int.tryParse(reportId);
    if (id == null) return false;

    final response = await ApiService.delete(
      '/reports/$id',
      {
        'currentUserEmail': currentUserEmail.trim(),
      },
    );

    return _isSuccess(response);
  }
}
