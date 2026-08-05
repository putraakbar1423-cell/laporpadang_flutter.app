import 'report_model.dart';

class PaginationMeta {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;

  const PaginationMeta({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'] as int,
      totalPages: json['total_pages'] as int,
      totalItems: json['total_items'] as int,
      itemsPerPage: json['items_per_page'] as int,
    );
  }

  bool get hasNextPage => currentPage < totalPages;
  bool get hasPrevPage => currentPage > 1;
}

class PaginatedReports {
  final List<ReportModel> reports;
  final PaginationMeta pagination;

  const PaginatedReports({
    required this.reports,
    required this.pagination,
  });

  factory PaginatedReports.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return PaginatedReports(
      reports: (data['reports'] as List)
          .map((e) => ReportModel.fromJson(e))
          .toList(),
      pagination: PaginationMeta.fromJson(data['pagination']),
    );
  }
}
