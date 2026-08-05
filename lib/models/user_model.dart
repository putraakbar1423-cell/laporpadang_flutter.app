class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatar;
  final String role; // 'user' | 'admin'
  final UserStatistics? statistics;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar,
    required this.role,
    this.statistics,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      avatar: json['avatar'] as String?,
      role: json['role'] as String? ?? 'user',
      statistics: json['statistics'] != null
          ? UserStatistics.fromJson(json['statistics'])
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'avatar': avatar,
    'role': role,
    'created_at': createdAt.toIso8601String(),
  };

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatar,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      role: role,
      statistics: statistics,
      createdAt: createdAt,
    );
  }
}

class UserStatistics {
  final int totalReports;
  final int inProgress;
  final int completed;
  final int rejected;

  const UserStatistics({
    required this.totalReports,
    required this.inProgress,
    required this.completed,
    required this.rejected,
  });

  factory UserStatistics.fromJson(Map<String, dynamic> json) {
    return UserStatistics(
      totalReports: json['total_reports'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      rejected: json['rejected'] as int? ?? 0,
    );
  }
}
