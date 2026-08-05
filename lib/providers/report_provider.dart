import 'package:flutter/material.dart';
import 'package:laporpadang1/models/category_model.dart';
import 'package:laporpadang1/models/pagination_model.dart';
import 'package:laporpadang1/models/report_model.dart';
import 'package:laporpadang1/services/api_service.dart';

/// State for reports list, categories and report creation.
class ReportProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ReportModel> _reports = [];
  List<CategoryModel> _categories = [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _loadingCategories = false;
  String? _error;
  int _page = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  // Filters
  String? _categoryFilter;
  String? _statusFilter;
  String? _search;

  List<ReportModel> get reports => _reports;
  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get loadingCategories => _loadingCategories;
  String? get error => _error;
  bool get hasMore => _hasMore;
  String? get categoryFilter => _categoryFilter;
  String? get statusFilter => _statusFilter;

  /// Initial load (pull-to-refresh also calls this).
  Future<void> loadReports({
    String? category,
    String? status,
    String? search,
    bool reset = true,
  }) async {
    if (reset) {
      _categoryFilter = category;
      _statusFilter = status;
      _search = search;
      _page = 1;
      _reports = [];
      _loading = true;
      _error = null;
      _hasMore = true;
    } else if (_loadingMore || !_hasMore) {
      return;
    } else {
      _loadingMore = true;
    }
    notifyListeners();

    try {
      final result = await _api.getReports(
        page: _page,
        limit: 10,
        category: _categoryFilter,
        status: _statusFilter,
        search: _search,
      );
      if (reset) {
        _reports = result.reports;
      } else {
        _reports.addAll(result.reports);
      }
      _totalPages = result.pagination.totalPages;
      _hasMore = _page < _totalPages;
      _page++;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal memuat laporan.';
    } finally {
      _loading = false;
      _loadingMore = false;
      notifyListeners();
    }
  }

  /// Infinite scroll trigger.
  Future<void> loadMore() => loadReports(reset: false);

  Future<void> loadCategories() async {
    _loadingCategories = true;
    notifyListeners();
    try {
      _categories = await _api.getCategories();
    } catch (_) {
      _categories = [];
    } finally {
      _loadingCategories = false;
      notifyListeners();
    }
  }

  Future<ReportModel?> createReport({
    required String title,
    required String category,
    required String location,
    required String description,
    double? latitude,
    double? longitude,
    List<String>? base64Images, // Add support for images
  }) async {
    try {
      final created = await _api.createReport(
        title: title,
        category: category,
        location: location,
        description: description,
        latitude: latitude,
        longitude: longitude,
        base64Images: base64Images,
      );
      // Prepend so it shows at the top of the list.
      _reports.insert(0, created);
      notifyListeners();
      return created;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Gagal mengirim laporan.';
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
