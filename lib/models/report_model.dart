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
    this.claimedByEmails = const <String>[],
    this.foundByEmails = const <String>[],
    this.handedOverToEmail,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    List<String> readEmails(String key) {
      final value = map[key];
      if (value is! List) return <String>[];
      return value.map((item) => item.toString()).toList();
    }

    return ReportModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      type: (map['type'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      time: (map['time'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      emoji: (map['emoji'] ?? '').toString(),
      ownerEmail: (map['ownerEmail'] ?? '').toString(),
      reportedBy: (map['reportedBy'] ?? '').toString(),
      reportStatus: (map['reportStatus'] ?? 'Active').toString(),
      claimedByEmails: readEmails('claimedByEmails'),
      foundByEmails: readEmails('foundByEmails'),
      handedOverToEmail: map['handedOverToEmail']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'type': type,
      'category': category,
      'location': location,
      'date': date,
      'time': time,
      'description': description,
      'emoji': emoji,
      'ownerEmail': ownerEmail,
      'reportedBy': reportedBy,
      'reportStatus': reportStatus,
      'claimedByEmails': List<String>.from(claimedByEmails),
      'foundByEmails': List<String>.from(foundByEmails),
      'handedOverToEmail': handedOverToEmail,
    };
  }
}
