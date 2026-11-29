
class ReportModel {
  final String id;
  final String title;
  final String type;
  final String category;
  final String location;
  final String date;
  final String time;
  final String description;
  final String emoji;
  final String ownerEmail;
  final String reportedBy;
  final String reportStatus;

  // مسار الصورة المحفوظة على الجهاز.
  final String? imagePath;

  // Database IDs
  final int? categoryId;
  final int? ownerId;

  // Claim and handover information
  final List<String> claimedByEmails;
  final List<String> foundByEmails;
  final String? handedOverToEmail;

  const ReportModel({
    required this.id,
    required this.title,
    required this.type,
    required this.category,
    required this.location,
    required this.date,
    required this.time,
    required this.description,
    required this.emoji,
    required this.ownerEmail,
    required this.reportedBy,
    required this.reportStatus,
    this.imagePath,
    this.categoryId,
    this.ownerId,
    this.claimedByEmails = const <String>[],
    this.foundByEmails = const <String>[],
    this.handedOverToEmail,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    List<String> readEmails(String key) {
      final value = map[key];

      if (value is! List) {
        return <String>[];
      }

      return value.map((item) => item.toString()).toList();
    }

    return ReportModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      type: (map['type'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),

      // Support both MockData and MySQL column names.
      date: (map['date'] ?? map['report_date'] ?? '').toString(),
      time: (map['time'] ?? map['report_time'] ?? '').toString(),

      description: (map['description'] ?? '').toString(),
      emoji: (map['emoji'] ?? '📦').toString(),

      ownerEmail: (
          map['ownerEmail'] ?? map['owner_email'] ?? ''
      ).toString(),

      reportedBy: (
          map['reportedBy'] ?? map['owner_name'] ?? ''
      ).toString(),

      reportStatus: (
          map['reportStatus'] ?? map['status'] ?? 'Active'
      ).toString(),

      // قراءة مسار الصورة من قاعدة البيانات.
      imagePath: (
          map['image_url'] ?? map['imagePath']
      )?.toString(),

      categoryId: int.tryParse(
        (map['category_id'] ?? map['categoryId'] ?? '').toString(),
      ),

      ownerId: int.tryParse(
        (map['owner_id'] ?? map['ownerId'] ?? '').toString(),
      ),

      claimedByEmails: readEmails('claimedByEmails'),
      foundByEmails: readEmails('foundByEmails'),

      handedOverToEmail: (
          map['handedOverToEmail'] ??
              map['handed_over_to_email']
      )?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'type': type,
      'category': category,
      'category_id': categoryId,
      'location': location,
      'date': date,
      'time': time,
      'description': description,
      'emoji': emoji,
      'ownerEmail': ownerEmail,
      'owner_id': ownerId,
      'reportedBy': reportedBy,
      'reportStatus': reportStatus,

      // حفظ مسار الصورة.
      'image_url': imagePath,

      'claimedByEmails': List<String>.from(claimedByEmails),
      'foundByEmails': List<String>.from(foundByEmails),
      'handedOverToEmail': handedOverToEmail,
    };
  }
}
