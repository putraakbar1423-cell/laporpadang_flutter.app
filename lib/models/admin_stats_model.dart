import 'report_model.dart';

class AdminStatsModel {
  final DashboardStatistics statistics;
  final List<CategoryStat> byCategory;
  final List<ReportModel> recentReports;

  const AdminStatsModel({
    required this.statistics,
    required this.byCategory,
    required this.recentReports,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return AdminStatsModel(
      statistics: DashboardStatistics.fromJson(data['statistics']),
      byCategory: (data['by_category'] as List)
          .map((e) => CategoryStat.fromJson(e))
          .toList(),
      recentReports: (data['recent_reports'] as List)
          .map((e) => ReportModel.fromJson(e))
          .toList(),
    );
  }
}

class DashboardStatistics {
  final int totalReports;
  final int newReports;
  final int inProgress;
  final int completed;
  final int rejected;

  const DashboardStatistics({
    required this.totalReports,
    required this.newReports,
    required this.inProgress,
    required this.completed,
    required this.rejected,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      totalReports: json['total_reports'] as int? ?? 0,
      newReports: json['new_reports'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      rejected: json['rejected'] as int? ?? 0,
    );
  }
}

class CategoryStat {
  final String category;
  final int count;

  const CategoryStat({required this.category, required this.count});

  factory CategoryStat.fromJson(Map<String, dynamic> json) {
    return CategoryStat(
      category: json['category'] as String,
      count: json['count'] as int,
    );
  }
}
