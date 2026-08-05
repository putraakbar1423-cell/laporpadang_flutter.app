class ReportModel {
  final String id;
  final String userId;
  final String title;
  final String category;
  final String location;
  final String description;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final ReportStatus status;
  final String? adminNotes;
  final ReporterInfo? reporter;
  final List<TimelineItem> timeline;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReportModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    this.latitude,
    this.longitude,
    required this.images,
    required this.status,
    this.adminNotes,
    this.reporter,
    required this.timeline,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      images: List<String>.from(json['images'] as List? ?? []),
      status: ReportStatus.fromString(json['status'] as String),
      adminNotes: json['admin_notes'] as String?,
      reporter: json['user'] != null
          ? ReporterInfo.fromJson(json['user'])
          : null,
      timeline: (json['timeline'] as List? ?? [])
          .map((e) => TimelineItem.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'category': category,
    'location': location,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
    'images': images,
    'status': status.value,
    'admin_notes': adminNotes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class ReporterInfo {
  final String id;
  final String name;
  final String email;
  final String phone;

  const ReporterInfo({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  factory ReporterInfo.fromJson(Map<String, dynamic> json) {
    return ReporterInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
    );
  }
}

class TimelineItem {
  final String status;
  final String description;
  final DateTime timestamp;

  const TimelineItem({
    required this.status,
    required this.description,
    required this.timestamp,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) {
    return TimelineItem(
      status: json['status'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

enum ReportStatus {
  pending('pending', 'Menunggu'),
  process('process', 'Diproses'),
  done('done', 'Selesai'),
  rejected('rejected', 'Ditolak');

  final String value;
  final String label;
  const ReportStatus(this.value, this.label);

  factory ReportStatus.fromString(String value) {
    return ReportStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ReportStatus.pending,
    );
  }
}
