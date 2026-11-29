
import '../db/database_service.dart';
import '../models/report_model.dart';

class ReportRepository {
  String _safe(String value) {
    return value.replaceAll("'", "''").trim();
  }

  Future<int?> _getUserId(
      dynamic conn,
      String email,
      ) async {
    final safeEmail = _safe(email.toLowerCase());

    final result = await conn.execute(
      '''
      SELECT id
      FROM users
      WHERE LOWER(email) = '$safeEmail'
      LIMIT 1
      ''',
    );

    if (result.rows.isEmpty) return null;

    return int.tryParse(
      result.rows.first.assoc()['id'].toString(),
    );
  }

  // جلب كل التقارير الظاهرة.
  Future<List<ReportModel>> getAllReportsFromDatabase() async {
    final conn = await DatabaseService.getConnection();

    try {
      final result = await conn.execute(
        '''
        SELECT
          r.id,
          r.title,
          r.type,
          r.category_id,
          c.name AS category,
          r.location,
          r.report_date,
          r.report_time,
          r.description,
          r.emoji,
          r.image_url,
          r.owner_id,
          u.name AS owner_name,
          u.email AS owner_email,
          r.status
        FROM reports r
        INNER JOIN categories c ON r.category_id = c.id
        INNER JOIN users u ON r.owner_id = u.id
        WHERE r.status NOT IN ('Hidden', 'Rejected')
        ORDER BY r.created_at DESC
        ''',
      );

      return result.rows.map((row) {
        return ReportModel.fromMap(
          Map<String, dynamic>.from(row.assoc()),
        );
      }).toList();
    } finally {
      await conn.close();
    }
  }

  // جلب تقارير مستخدم محدد.
  Future<List<ReportModel>> getReportsFromDatabaseByOwner(
      String ownerEmail,
      ) async {
    final conn = await DatabaseService.getConnection();

    try {
      final email = _safe(ownerEmail.toLowerCase());

      final result = await conn.execute(
        '''
        SELECT
          r.id,
          r.title,
          r.type,
          r.category_id,
          c.name AS category,
          r.location,
          r.report_date,
          r.report_time,
          r.description,
          r.emoji,
          r.image_url,
          r.owner_id,
          u.name AS owner_name,
          u.email AS owner_email,
          r.status
        FROM reports r
        INNER JOIN categories c ON r.category_id = c.id
        INNER JOIN users u ON r.owner_id = u.id
        WHERE LOWER(u.email) = '$email'
        ORDER BY r.created_at DESC
        ''',
      );

      return result.rows.map((row) {
        return ReportModel.fromMap(
          Map<String, dynamic>.from(row.assoc()),
        );
      }).toList();
    } finally {
      await conn.close();
    }
  }

  // جلب تقرير واحد حسب رقمه.
  Future<ReportModel?> getReportFromDatabaseById(
      String reportId,
      ) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);

      if (id == null) return null;

      final result = await conn.execute(
        '''
        SELECT
          r.id,
          r.title,
          r.type,
          r.category_id,
          c.name AS category,
          r.location,
          r.report_date,
          r.report_time,
          r.description,
          r.emoji,
          r.image_url,
          r.owner_id,
          u.name AS owner_name,
          u.email AS owner_email,
          r.status
        FROM reports r
        INNER JOIN categories c ON r.category_id = c.id
        INNER JOIN users u ON r.owner_id = u.id
        WHERE r.id = $id
        LIMIT 1
        ''',
      );

      if (result.rows.isEmpty) return null;

      return ReportModel.fromMap(
        Map<String, dynamic>.from(result.rows.first.assoc()),
      );
    } finally {
      await conn.close();
    }
  }

  // جلب أسماء وإيميلات الأشخاص الذين وجدوا العنصر المفقود.
  Future<List<String>> getFoundByEmails(String reportId) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return [];

      final result = await conn.execute(
        '''
        SELECT u.email
        FROM claims cl
        INNER JOIN users u ON cl.student_id = u.id
        WHERE cl.report_id = $id
          AND cl.claim_type = 'FOUND'
          AND cl.claim_status != 'Rejected'
        ORDER BY cl.created_at ASC
        ''',
      );

      return result.rows
          .map((row) => row.assoc()['email'].toString())
          .toList();
    } finally {
      await conn.close();
    }
  }

  // جلب إيميلات الأشخاص الذين طالبوا بعنصر موجود.
  Future<List<String>> getClaimedEmails(String reportId) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return [];

      final result = await conn.execute(
        '''
        SELECT u.email
        FROM claims cl
        INNER JOIN users u ON cl.student_id = u.id
        WHERE cl.report_id = $id
          AND cl.claim_type = 'CLAIM'
          AND cl.claim_status IN ('Pending', 'Approved', 'Completed')
        ORDER BY cl.created_at ASC
        ''',
      );

      return result.rows
          .map((row) => row.assoc()['email'].toString())
          .toList();
    } finally {
      await conn.close();
    }
  }

  // جلب اسم المستخدم من إيميله.
  Future<String> getUserNameByEmail(String email) async {
    final conn = await DatabaseService.getConnection();

    try {
      final safeEmail = _safe(email.toLowerCase());

      final result = await conn.execute(
        '''
        SELECT name
        FROM users
        WHERE LOWER(email) = '$safeEmail'
        LIMIT 1
        ''',
      );

      if (result.rows.isEmpty) return email;

      return result.rows.first.assoc()['name'].toString();
    } finally {
      await conn.close();
    }
  }

  // تسجيل أن مستخدمًا وجد عنصرًا مفقودًا.
  Future<bool> markLostItemFound({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final userId = await _getUserId(conn, currentUserEmail);
      if (userId == null) return false;

      final reportResult = await conn.execute(
        '''
        SELECT owner_id, type, status
        FROM reports
        WHERE id = $id
        LIMIT 1
        ''',
      );

      if (reportResult.rows.isEmpty) return false;

      final report = reportResult.rows.first.assoc();

      if (report['type'] != 'LOST' ||
          report['status'] != 'Active' ||
          report['owner_id'].toString() == userId.toString()) {
        return false;
      }

      final existing = await conn.execute(
        '''
        SELECT id
        FROM claims
        WHERE report_id = $id
          AND student_id = $userId
          AND claim_type = 'FOUND'
          AND claim_status != 'Rejected'
        LIMIT 1
        ''',
      );

      if (existing.rows.isNotEmpty) return false;

      await conn.execute(
        '''
        INSERT INTO claims
          (report_id, student_id, claim_type, claim_status)
        VALUES
          ($id, $userId, 'FOUND', 'Pending')
        ''',
      );

      return true;
    } finally {
      await conn.close();
    }
  }

  // صاحب البلاغ يحدد أن العنصر المفقود عاد إليه.
  Future<bool> markLostItemReturned({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final userId = await _getUserId(conn, currentUserEmail);
      if (userId == null) return false;

      await conn.execute(
        '''
        UPDATE reports
        SET status = 'Returned'
        WHERE id = $id
          AND owner_id = $userId
          AND type = 'LOST'
          AND status = 'Active'
        ''',
      );

      final result = await conn.execute(
        '''
        SELECT id
        FROM reports
        WHERE id = $id
          AND owner_id = $userId
          AND status = 'Returned'
        LIMIT 1
        ''',
      );

      return result.rows.isNotEmpty;
    } finally {
      await conn.close();
    }
  }

  // طالب يطالب بعنصر موجود في قائمة FOUND.
  Future<bool> claimFoundItem({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final userId = await _getUserId(conn, currentUserEmail);
      if (userId == null) return false;

      final reportResult = await conn.execute(
        '''
        SELECT owner_id, type, status
        FROM reports
        WHERE id = $id
        LIMIT 1
        ''',
      );

      if (reportResult.rows.isEmpty) return false;

      final report = reportResult.rows.first.assoc();

      if (report['type'] != 'FOUND' ||
          report['status'] != 'Active' ||
          report['owner_id'].toString() == userId.toString()) {
        return false;
      }

      final existing = await conn.execute(
        '''
        SELECT id
        FROM claims
        WHERE report_id = $id
          AND student_id = $userId
          AND claim_type = 'CLAIM'
          AND claim_status != 'Rejected'
        LIMIT 1
        ''',
      );

      if (existing.rows.isNotEmpty) return false;

      await conn.execute(
        '''
        INSERT INTO claims
          (report_id, student_id, claim_type, claim_status)
        VALUES
          ($id, $userId, 'CLAIM', 'Pending')
        ''',
      );

      return true;
    } finally {
      await conn.close();
    }
  }

  // صاحب العنصر يسلمه إلى الشخص الذي اختاره.
  Future<bool> markFoundItemHandedOver({
    required String reportId,
    required String currentUserEmail,
    required String recipientEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final ownerId = await _getUserId(conn, currentUserEmail);
      final recipientId = await _getUserId(conn, recipientEmail);

      if (ownerId == null || recipientId == null) return false;

      final reportResult = await conn.execute(
        '''
        SELECT id
        FROM reports
        WHERE id = $id
          AND owner_id = $ownerId
          AND type = 'FOUND'
          AND status = 'Active'
        LIMIT 1
        ''',
      );

      if (reportResult.rows.isEmpty) return false;

      final claimResult = await conn.execute(
        '''
        SELECT id
        FROM claims
        WHERE report_id = $id
          AND student_id = $recipientId
          AND claim_type = 'CLAIM'
          AND claim_status IN ('Pending', 'Approved')
        LIMIT 1
        ''',
      );

      if (claimResult.rows.isEmpty) return false;

      await conn.execute(
        '''
        UPDATE reports
        SET status = 'Handed Over',
            handed_over_to = $recipientId
        WHERE id = $id
          AND owner_id = $ownerId
        ''',
      );

      await conn.execute(
        '''
        UPDATE claims
        SET claim_status = 'Completed'
        WHERE report_id = $id
          AND student_id = $recipientId
          AND claim_type = 'CLAIM'
        ''',
      );

      await conn.execute(
        '''
        UPDATE claims
        SET claim_status = 'Rejected'
        WHERE report_id = $id
          AND student_id != $recipientId
          AND claim_type = 'CLAIM'
          AND claim_status IN ('Pending', 'Approved')
        ''',
      );

      return true;
    } finally {
      await conn.close();
    }
  }

  // إنشاء تقرير جديد في قاعدة البيانات.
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
    final conn = await DatabaseService.getConnection();

    try {
      final cleanTitle = _safe(title);
      final cleanType = type.toUpperCase().trim();
      final cleanCategory = _safe(category);
      final cleanLocation = _safe(location);
      final cleanDate = _safe(date);
      final cleanTime = _safe(time);
      final cleanDescription = _safe(description);
      final cleanEmail = _safe(ownerEmail.toLowerCase());

      final cleanImagePath =
      imagePath == null || imagePath.trim().isEmpty
          ? null
          : _safe(imagePath);

      if (cleanTitle.isEmpty ||
          cleanCategory.isEmpty ||
          cleanLocation.isEmpty ||
          cleanDate.isEmpty ||
          cleanDescription.isEmpty ||
          !['LOST', 'FOUND'].contains(cleanType)) {
        return false;
      }

      // التأكد من أن المستخدم طالب وحسابه نشط.
      final userResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$cleanEmail'
          AND role = 'student'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (userResult.rows.isEmpty) return false;

      final ownerId = int.tryParse(
        userResult.rows.first.assoc()['id'].toString(),
      );

      if (ownerId == null) return false;

      // الحصول على رقم التصنيف ورمزه.
      final categoryResult = await conn.execute(
        '''
        SELECT id, emoji
        FROM categories
        WHERE name = '$cleanCategory'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (categoryResult.rows.isEmpty) return false;

      final categoryData = categoryResult.rows.first.assoc();

      final categoryId = int.tryParse(
        categoryData['id'].toString(),
      );

      final emoji = _safe(
        categoryData['emoji']?.toString() ?? '📦',
      );

      if (categoryId == null) return false;

      // تجهيز قيمة مسار الصورة أو NULL.
      final imageValue = cleanImagePath == null
          ? 'NULL'
          : "'$cleanImagePath'";

      // حفظ التقرير مع مسار الصورة.
      await conn.execute(
        '''
        INSERT INTO reports (
          title,
          type,
          category_id,
          location,
          report_date,
          report_time,
          description,
          emoji,
          image_url,
          owner_id,
          status
        )
        VALUES (
          '$cleanTitle',
          '$cleanType',
          $categoryId,
          '$cleanLocation',
          '$cleanDate',
          '$cleanTime',
          '$cleanDescription',
          '$emoji',
          $imageValue,
          $ownerId,
          'Active'
        )
        ''',
      );

      return true;
    } finally {
      await conn.close();
    }
  }

  // جلب جميع طلبات المطالبة للأدمن.
  Future<List<Map<String, dynamic>>> getAllClaimsFromDatabase({
    required String adminEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final email = _safe(adminEmail.toLowerCase());

      // التأكد من أن المستخدم أدمن وحسابه نشط.
      final adminResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$email'
          AND role = 'admin'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (adminResult.rows.isEmpty) return [];

      final result = await conn.execute(
          '''
        SELECT
          cl.id AS claim_id,
          cl.report_id,
          cl.student_id,
          cl.claim_type,
          cl.claim_status,
          cl.created_at,
          r.title AS report_title,
          r.type AS report_type,
          r.status AS report_status,
          u.name AS student_name,
          u.email AS student_email
        FROM claims cl
        INNER JOIN reports r ON cl.report_id = r.id
        INNER JOIN users u ON cl.student_id = u.id
        ORDER BY
          CASE cl.claim_status
            WHEN 'Pending' THEN 0
            ELSE 1
          END,
          cl.created_at DESC
        '''
      );

      return result.rows.map((row) {
        return Map<String, dynamic>.from(row.assoc());
      }).toList();
    } finally {
      await conn.close();
    }
  }

  // موافقة الأدمن أو رفضه لطلب المطالبة.
  Future<bool> adminUpdateClaimStatus({
    required String adminEmail,
    required String claimId,
    required String newStatus,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(claimId);
      if (id == null) return false;

      if (!['Approved', 'Rejected'].contains(newStatus)) {
        return false;
      }

      final email = _safe(adminEmail.toLowerCase());

      final adminResult = await conn.execute(
          '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$email'
          AND role = 'admin'
          AND is_active = 1
        LIMIT 1
        '''
      );

      if (adminResult.rows.isEmpty) return false;

      await conn.execute(
          '''
        UPDATE claims
        SET claim_status = '$newStatus'
        WHERE id = $id
          AND claim_status = 'Pending'
        '''
      );

      final check = await conn.execute(
          '''
        SELECT id
        FROM claims
        WHERE id = $id
          AND claim_status = '$newStatus'
        LIMIT 1
        '''
      );

      return check.rows.isNotEmpty;
    } finally {
      await conn.close();
    }
  }

  // جلب جميع الطلاب للأدمن.
  Future<List<Map<String, dynamic>>> getStudentsFromDatabase({
    required String adminEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final email = _safe(adminEmail.toLowerCase());

      // التأكد من أن المستخدم أدمن وحسابه نشط.
      final adminResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$email'
          AND role = 'admin'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (adminResult.rows.isEmpty) return [];

      // جلب الطلاب فقط.
      final result = await conn.execute(
        '''
        SELECT id, name, email, is_active
        FROM users
        WHERE role = 'student'
        ORDER BY name ASC
        ''',
      );

      return result.rows.map((row) {
        final student = row.assoc();

        return {
          'id': student['id'].toString(),
          'name': student['name']?.toString() ?? '',
          'email': student['email']?.toString() ?? '',
          'isActive': student['is_active'].toString() == '1',
        };
      }).toList();
    } finally {
      await conn.close();
    }
  }

  // تفعيل أو تعطيل حساب طالب بواسطة الأدمن.
  Future<bool> adminSetStudentActiveInDatabase({
    required String adminEmail,
    required String studentEmail,
    required bool isActive,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final admin = _safe(adminEmail.toLowerCase());
      final student = _safe(studentEmail.toLowerCase());

      // التأكد من صلاحية الأدمن.
      final adminResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$admin'
          AND role = 'admin'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (adminResult.rows.isEmpty) return false;

      // تحديث حالة حساب الطالب فقط.
      await conn.execute(
        '''
        UPDATE users
        SET is_active = ${isActive ? 1 : 0}
        WHERE LOWER(email) = '$student'
          AND role = 'student'
        ''',
      );

      // التأكد من نجاح التحديث.
      final check = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$student'
          AND role = 'student'
          AND is_active = ${isActive ? 1 : 0}
        LIMIT 1
        ''',
      );

      return check.rows.isNotEmpty;
    } finally {
      await conn.close();
    }
  }

  // تعديل تقرير موجود في قاعدة البيانات.
  Future<bool> updateReportInDatabase({
    required String reportId,
    required String currentUserEmail,
    required String title,
    required String description,
    required String location,
    required String category,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final email = _safe(currentUserEmail.toLowerCase());
      final cleanTitle = _safe(title);
      final cleanDescription = _safe(description);
      final cleanLocation = _safe(location);
      final cleanCategory = _safe(category);

      if (cleanTitle.isEmpty ||
          cleanDescription.isEmpty ||
          cleanLocation.isEmpty ||
          cleanCategory.isEmpty) {
        return false;
      }

      // التحقق من أن التقرير تابع للمستخدم.
      final ownerResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$email'
          AND role = 'student'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (ownerResult.rows.isEmpty) return false;

      final ownerId = int.tryParse(
        ownerResult.rows.first.assoc()['id'].toString(),
      );

      if (ownerId == null) return false;

      // الحصول على رقم التصنيف.
      final categoryResult = await conn.execute(
        '''
        SELECT id
        FROM categories
        WHERE name = '$cleanCategory'
          AND is_active = 1
        LIMIT 1
        ''',
      );

      if (categoryResult.rows.isEmpty) return false;

      final categoryId = int.tryParse(
        categoryResult.rows.first.assoc()['id'].toString(),
      );

      if (categoryId == null) return false;

      // تحديث التقرير الخاص بالمستخدم فقط.
      await conn.execute(
        '''
        UPDATE reports
        SET title = '$cleanTitle',
            description = '$cleanDescription',
            location = '$cleanLocation',
            category_id = $categoryId
        WHERE id = $id
          AND owner_id = $ownerId
          AND status = 'Active'
        ''',
      );

      final check = await conn.execute(
        '''
        SELECT id
        FROM reports
        WHERE id = $id
          AND owner_id = $ownerId
          AND title = '$cleanTitle'
          AND status = 'Active'
        LIMIT 1
        ''',
      );

      return check.rows.isNotEmpty;
    } finally {
      await conn.close();
    }
  }

  // حذف تقرير من قاعدة البيانات.
  Future<bool> deleteReportFromDatabase({
    required String reportId,
    required String currentUserEmail,
  }) async {
    final conn = await DatabaseService.getConnection();

    try {
      final id = int.tryParse(reportId);
      if (id == null) return false;

      final email = _safe(currentUserEmail.toLowerCase());

      final userResult = await conn.execute(
        '''
        SELECT id
        FROM users
        WHERE LOWER(email) = '$email'
          AND role = 'student'
        LIMIT 1
        ''',
      );

      if (userResult.rows.isEmpty) return false;

      final ownerId = int.tryParse(
        userResult.rows.first.assoc()['id'].toString(),
      );

      if (ownerId == null) return false;

      // التأكد من ملكية التقرير.
      final reportResult = await conn.execute(
        '''
        SELECT id
        FROM reports
        WHERE id = $id
          AND owner_id = $ownerId
        LIMIT 1
        ''',
      );

      if (reportResult.rows.isEmpty) return false;

      // حذف المطالبات المرتبطة بالتقرير أولاً.
      await conn.execute(
        '''
        DELETE FROM claims
        WHERE report_id = $id
        ''',
      );

      // حذف التقرير.
      await conn.execute(
        '''
        DELETE FROM reports
        WHERE id = $id
          AND owner_id = $ownerId
        ''',
      );

      final check = await conn.execute(
        '''
        SELECT id
        FROM reports
        WHERE id = $id
        LIMIT 1
        ''',
      );

      return check.rows.isEmpty;
    } finally {
      await conn.close();
    }
  }
}
