import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class MockData {
  MockData._();

  // --------------------------------------------------
  // NOTIFIERS
  // --------------------------------------------------

  static final ValueNotifier<int> reportsNotifier = ValueNotifier<int>(0);

  static final ValueNotifier<int> usersNotifier = ValueNotifier<int>(0);

  static void _notifyReportsChanged() {
    reportsNotifier.value++;
  }

  static void _notifyUsersChanged() {
    usersNotifier.value++;
  }

  // --------------------------------------------------
  // USERS
  // --------------------------------------------------

  static final List<UserModel> users = [
    // ADMIN TEST ACCOUNT
    const UserModel(
      name: 'Find It Admin',
      email: 'admin@findit.test',
      password: 'Admin123!',
      role: UserRole.admin,
    ),

    // STUDENT ACCOUNTS
    const UserModel(
      name: 'Yousef',
      email: 'yousef@students.riphah.edu.pk',
      password: '123456',
    ),
    const UserModel(
      name: 'Ahmad',
      email: 'ahmad@students.riphah.edu.pk',
      password: '123456',
    ),
    const UserModel(
      name: 'Sara',
      email: 'sara@students.riphah.edu.pk',
      password: '123456',
    ),
  ];

  static String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  static UserModel? getUserByEmail(String email) {
    final normalizedEmail = _normalizeEmail(email);

    for (final user in users) {
      if (_normalizeEmail(user.email) == normalizedEmail) {
        return user;
      }
    }

    return null;
  }

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  static UserModel? login(String email, String password) {
    final normalizedEmail = _normalizeEmail(email);

    if (normalizedEmail.isEmpty || password.isEmpty) {
      return null;
    }

    for (final user in users) {
      if (_normalizeEmail(user.email) == normalizedEmail &&
          user.password == password &&
          user.isActive) {
        return user;
      }
    }

    return null;
  }

  // --------------------------------------------------
  // REGISTER - STUDENTS ONLY
  // --------------------------------------------------

  static UserModel? createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = _normalizeEmail(email);

    if (cleanName.isEmpty ||
        password.length < 6 ||
        !cleanEmail.endsWith('@students.riphah.edu.pk')) {
      return null;
    }

    if (getUserByEmail(cleanEmail) != null) {
      return null;
    }

    // Every new account is a STUDENT.
    // Registration cannot create an ADMIN account.
    final user = UserModel(
      name: cleanName,
      email: cleanEmail,
      password: password,
      role: UserRole.student,
      isActive: true,
    );

    users.add(user);
    _notifyUsersChanged();

    return user;
  }

  // --------------------------------------------------
  // ADMIN - STUDENT MANAGEMENT
  // --------------------------------------------------

  static List<UserModel> getStudents() {
    return users.where((user) => user.role == UserRole.student).toList();
  }

  static bool adminSetUserActive({
    required String email,
    required bool isActive,
  }) {
    final normalizedEmail = _normalizeEmail(email);

    final index = users.indexWhere(
      (user) =>
          _normalizeEmail(user.email) == normalizedEmail &&
          user.role == UserRole.student,
    );

    if (index == -1) {
      return false;
    }

    users[index] = users[index].copyWith(isActive: isActive);

    _notifyUsersChanged();

    return true;
  }

  // --------------------------------------------------
  // REPORTS - MOCK DATA
  // --------------------------------------------------

  static final List<Map<String, dynamic>> reports = [
    {
      'id': '1',
      'title': 'Black Wallet',
      'type': 'LOST',
      'category': 'Personal Items',
      'location': 'Main Library',
      'date': '2026-10-20',
      'time': '10:30 AM',
      'description': 'A black wallet was lost in the main library.',
      'emoji': '👛',
      'ownerEmail': 'yousef@students.riphah.edu.pk',
      'reportedBy': 'Yousef',
      'reportStatus': 'Active',
      'claimedByEmails': <String>[],
      'foundByEmails': <String>[],
      'handedOverToEmail': null,
    },
    {
      'id': '2',
      'title': 'Blue Notebook',
      'type': 'FOUND',
      'category': 'Books & Stationery',
      'location': 'Engineering Building',
      'date': '2026-10-21',
      'time': '11:00 AM',
      'description': 'A blue notebook was found near a classroom.',
      'emoji': '📘',
      'ownerEmail': 'ahmad@students.riphah.edu.pk',
      'reportedBy': 'Ahmad',
      'reportStatus': 'Active',
      'claimedByEmails': <String>[],
      'foundByEmails': <String>[],
      'handedOverToEmail': null,
    },
    {
      'id': '3',
      'title': 'Wireless Headphones',
      'type': 'LOST',
      'category': 'Electronics',
      'location': 'University Cafeteria',
      'date': '2026-10-22',
      'time': '01:15 PM',
      'description': 'Wireless headphones were lost in the cafeteria.',
      'emoji': '🎧',
      'ownerEmail': 'sara@students.riphah.edu.pk',
      'reportedBy': 'Sara',
      'reportStatus': 'Active',
      'claimedByEmails': <String>[],
      'foundByEmails': <String>[],
      'handedOverToEmail': null,
    },
    {
      'id': '4',
      'title': 'Student ID Card',
      'type': 'FOUND',
      'category': 'ID Cards',
      'location': 'Main Entrance',
      'date': '2026-10-23',
      'time': '09:00 AM',
      'description': 'A student ID card was found at the main entrance.',
      'emoji': '🪪',
      'ownerEmail': 'yousef@students.riphah.edu.pk',
      'reportedBy': 'Yousef',
      'reportStatus': 'Active',
      'claimedByEmails': <String>[],
      'foundByEmails': <String>[],
      'handedOverToEmail': null,
    },
  ];

  static int _nextReportId = 5;

  static String _newReportId() {
    return (_nextReportId++).toString();
  }

  // --------------------------------------------------
  // GET REPORTS
  // --------------------------------------------------

  static Map<String, dynamic>? getReportById(String reportId) {
    for (final report in reports) {
      if (report['id'].toString() == reportId.toString()) {
        return report;
      }
    }

    return null;
  }

  static List<Map<String, dynamic>> getReportsByOwner(String ownerEmail) {
    final normalizedEmail = _normalizeEmail(ownerEmail);

    return reports.where((report) {
      return _normalizeEmail((report['ownerEmail'] ?? '').toString()) ==
          normalizedEmail;
    }).toList();
  }

  static List<Map<String, dynamic>> getReportsByType(String type) {
    final normalizedType = type.toUpperCase();

    final visibleReports = reports.where((report) {
      return report['reportStatus'] != 'Hidden' &&
          report['reportStatus'] != 'Rejected';
    });

    if (normalizedType == 'ALL') {
      return visibleReports.toList();
    }

    return visibleReports.where((report) {
      return (report['type'] ?? '').toString().toUpperCase() == normalizedType;
    }).toList();
  }

  // All reports for Admin Dashboard.
  static List<Map<String, dynamic>> getAllReportsForAdmin() {
    return List<Map<String, dynamic>>.from(reports);
  }

  // --------------------------------------------------
  // CREATE REPORTS
  // --------------------------------------------------

  static Map<String, dynamic>? _createReport({
    required String title,
    required String type,
    required String category,
    required String location,
    required String date,
    required String time,
    required String description,
    required String emoji,
    required String ownerEmail,
  }) {
    final user = getUserByEmail(ownerEmail);

    if (user == null ||
        user.role != UserRole.student ||
        !user.isActive ||
        title.trim().isEmpty ||
        category.trim().isEmpty ||
        location.trim().isEmpty ||
        description.trim().isEmpty) {
      return null;
    }

    final report = <String, dynamic>{
      'id': _newReportId(),
      'title': title.trim(),
      'type': type.toUpperCase(),
      'category': category.trim(),
      'location': location.trim(),
      'date': date.trim(),
      'time': time.trim(),
      'description': description.trim(),
      'emoji': emoji,
      'ownerEmail': _normalizeEmail(ownerEmail),
      'reportedBy': user.name,
      'reportStatus': 'Active',
      'claimedByEmails': <String>[],
      'foundByEmails': <String>[],
      'handedOverToEmail': null,
    };

    reports.add(report);
    _notifyReportsChanged();

    return report;
  }

  static Map<String, dynamic>? reportLost({
    required String title,
    required String category,
    required String location,
    required String date,
    required String time,
    required String description,
    required String emoji,
    required String ownerEmail,
  }) {
    return _createReport(
      title: title,
      type: 'LOST',
      category: category,
      location: location,
      date: date,
      time: time,
      description: description,
      emoji: emoji,
      ownerEmail: ownerEmail,
    );
  }

  static Map<String, dynamic>? reportFound({
    required String title,
    required String category,
    required String location,
    required String date,
    required String time,
    required String description,
    required String emoji,
    required String ownerEmail,
  }) {
    return _createReport(
      title: title,
      type: 'FOUND',
      category: category,
      location: location,
      date: date,
      time: time,
      description: description,
      emoji: emoji,
      ownerEmail: ownerEmail,
    );
  }

  // --------------------------------------------------
  // STUDENT - EDIT OWN REPORT
  // --------------------------------------------------

  static bool updateReport({
    required String reportId,
    required String currentUserEmail,
    required String title,
    required String description,
    required String location,
    required String category,
  }) {
    final report = getReportById(reportId);
    final user = getUserByEmail(currentUserEmail);

    if (report == null ||
        user == null ||
        user.role != UserRole.student ||
        !user.isActive) {
      return false;
    }

    final ownerEmail = _normalizeEmail((report['ownerEmail'] ?? '').toString());

    if (ownerEmail != _normalizeEmail(currentUserEmail)) {
      return false;
    }

    if (report['reportStatus'] == 'Hidden' ||
        report['reportStatus'] == 'Rejected') {
      return false;
    }

    if (title.trim().isEmpty ||
        description.trim().isEmpty ||
        location.trim().isEmpty ||
        category.trim().isEmpty) {
      return false;
    }

    report['title'] = title.trim();
    report['description'] = description.trim();
    report['location'] = location.trim();
    report['category'] = category.trim();

    _notifyReportsChanged();

    return true;
  }

  // --------------------------------------------------
  // STUDENT - DELETE OWN REPORT
  // --------------------------------------------------

  static bool deleteReport({
    required String reportId,
    required String currentUserEmail,
  }) {
    final user = getUserByEmail(currentUserEmail);

    if (user == null || user.role != UserRole.student || !user.isActive) {
      return false;
    }

    final index = reports.indexWhere(
      (report) => report['id'].toString() == reportId.toString(),
    );

    if (index == -1) {
      return false;
    }

    final ownerEmail = _normalizeEmail(
      (reports[index]['ownerEmail'] ?? '').toString(),
    );

    if (ownerEmail != _normalizeEmail(currentUserEmail)) {
      return false;
    }

    reports.removeAt(index);
    _notifyReportsChanged();

    return true;
  }

  // --------------------------------------------------
  // ADMIN - UPDATE ANY REPORT STATUS
  // --------------------------------------------------

  static bool adminUpdateReportStatus({
    required String reportId,
    required String newStatus,
  }) {
    final report = getReportById(reportId);

    if (report == null) {
      return false;
    }

    const allowedStatuses = [
      'Active',
      'Returned',
      'Handed Over',
      'Hidden',
      'Rejected',
    ];

    if (!allowedStatuses.contains(newStatus)) {
      return false;
    }

    report['reportStatus'] = newStatus;

    _notifyReportsChanged();

    return true;
  }

  // --------------------------------------------------
  // ADMIN - DELETE ANY REPORT
  // --------------------------------------------------

  static bool adminDeleteReport(String reportId) {
    final index = reports.indexWhere(
      (report) => report['id'].toString() == reportId.toString(),
    );

    if (index == -1) {
      return false;
    }

    reports.removeAt(index);

    _notifyReportsChanged();

    return true;
  }

  // --------------------------------------------------
  // LOST ITEM - MARK AS RETURNED
  // --------------------------------------------------

  static bool markLostItemReturned({
    required String reportId,
    required String currentUserEmail,
  }) {
    final report = getReportById(reportId);
    final user = getUserByEmail(currentUserEmail);

    if (report == null ||
        user == null ||
        user.role != UserRole.student ||
        !user.isActive ||
        report['type'] != 'LOST') {
      return false;
    }

    if (_normalizeEmail((report['ownerEmail'] ?? '').toString()) !=
        _normalizeEmail(currentUserEmail)) {
      return false;
    }

    report['reportStatus'] = 'Returned';

    _notifyReportsChanged();

    return true;
  }

  // --------------------------------------------------
  // FOUND ITEM - CLAIM AN ITEM
  // --------------------------------------------------

  static bool claimFoundItem({
    required String reportId,
    required String currentUserEmail,
  }) {
    final report = getReportById(reportId);
    final user = getUserByEmail(currentUserEmail);

    if (report == null ||
        user == null ||
        user.role != UserRole.student ||
        !user.isActive ||
        report['type'] != 'FOUND' ||
        report['reportStatus'] != 'Active') {
      return false;
    }

    final email = _normalizeEmail(currentUserEmail);

    final ownerEmail = _normalizeEmail((report['ownerEmail'] ?? '').toString());

    if (email.isEmpty || email == ownerEmail) {
      return false;
    }

    final claimedEmails = getClaimedEmails(reportId);

    if (claimedEmails.contains(email)) {
      return false;
    }

    claimedEmails.add(email);

    _notifyReportsChanged();

    return true;
  }

  static List<String> getClaimedEmails(String reportId) {
    final report = getReportById(reportId);

    if (report == null) {
      return <String>[];
    }

    final existing = report['claimedByEmails'];

    if (existing is List<String>) {
      return existing;
    }

    if (existing is List) {
      final converted = existing.map((e) => e.toString()).toList();

      report['claimedByEmails'] = converted;

      return converted;
    }

    final newList = <String>[];

    report['claimedByEmails'] = newList;

    return newList;
  }

  // --------------------------------------------------
  // FOUND ITEM - MARK AS HANDED OVER
  // --------------------------------------------------

  static bool markFoundItemHandedOver({
    required String reportId,
    required String currentUserEmail,
    required String recipientEmail,
  }) {
    final report = getReportById(reportId);
    final user = getUserByEmail(currentUserEmail);

    if (report == null ||
        user == null ||
        user.role != UserRole.student ||
        !user.isActive ||
        report['type'] != 'FOUND' ||
        report['reportStatus'] != 'Active') {
      return false;
    }

    final ownerEmail = _normalizeEmail((report['ownerEmail'] ?? '').toString());

    final currentEmail = _normalizeEmail(currentUserEmail);
    final recipient = _normalizeEmail(recipientEmail);

    if (ownerEmail != currentEmail ||
        recipient.isEmpty ||
        recipient == ownerEmail) {
      return false;
    }

    final recipientUser = getUserByEmail(recipient);

    if (recipientUser == null || !recipientUser.isActive) {
      return false;
    }

    final claimedEmails = getClaimedEmails(reportId);

    if (!claimedEmails.contains(recipient)) {
      return false;
    }

    report['reportStatus'] = 'Handed Over';
    report['handedOverToEmail'] = recipient;

    _notifyReportsChanged();

    return true;
  }
}
