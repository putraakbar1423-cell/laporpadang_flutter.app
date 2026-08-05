import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/report_model.dart';
import '../models/category_model.dart';
import '../models/auth_response_model.dart';
import '../models/admin_stats_model.dart';
import '../models/pagination_model.dart';
import '../models/notification_model.dart';

/// Service untuk komunikasi dengan backend API LaporPadang
class ApiService {
  // Ganti dengan URL API Anda
  // Production:
  // static const String baseUrl = 'https://api.laporpadang.id/api/v1';

  // Backend Laravel di 10.123.255.231:8000
  static const String baseUrl = 'http://10.123.255.231:8000/api/v1';
  
  // Alternative untuk Android Emulator (jika backend di PC yang sama):
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  String? _token;

  // Singleton instance
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Set token setelah login
  void setToken(String token) => _token = token;
  void clearToken() => _token = null;

  // Headers default
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ─────────────────────────────────────────────
  // AUTH
  // ─────────────────────────────────────────────

  /// Login user — returns AuthResponseModel
  Future<AuthResponseModel> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final json = _handleResponse(response);
    final auth = AuthResponseModel.fromJson(json);
    setToken(auth.token);
    return auth;
  }

  /// Register user baru — returns AuthResponseModel
  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );
    return AuthResponseModel.fromJson(_handleResponse(response));
  }

  /// Logout
  Future<void> logout() async {
    await http.post(
      Uri.parse('$baseUrl/auth/logout'),
      headers: _headers,
    );
    clearToken();
  }

  // ─────────────────────────────────────────────
  // USER
  // ─────────────────────────────────────────────

  /// Ambil profil user yang sedang login
  Future<UserModel> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/profile'),
      headers: _headers,
    );
    final json = _handleResponse(response);
    return UserModel.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// Update profil user
  Future<UserModel> updateProfile({
    required String name,
    required String phone,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/profile'),
      headers: _headers,
      body: jsonEncode({'name': name, 'phone': phone}),
    );
    final json = _handleResponse(response);
    return UserModel.fromJson(json['data'] as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // REPORTS
  // ─────────────────────────────────────────────

  /// Ambil semua laporan dengan filter opsional
  Future<PaginatedReports> getReports({
    int page = 1,
    int limit = 10,
    String? category,
    String? status,
    String? search,
  }) async {
    final queryParams = {
      'page': '$page',
      'limit': '$limit',
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (search != null) 'search': search,
    };

    final uri = Uri.parse('$baseUrl/reports').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    return PaginatedReports.fromJson(_handleResponse(response));
  }

  /// Ambil detail laporan berdasarkan ID
  Future<ReportModel> getReportById(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports/$id'),
      headers: _headers,
    );
    final json = _handleResponse(response);
    return ReportModel.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// Buat laporan baru
  Future<ReportModel> createReport({
    required String title,
    required String category,
    required String location,
    required String description,
    double? latitude,
    double? longitude,
    List<String>? base64Images, // Add support for base64 images
  }) async {
    final body = {
      'title': title,
      'category': category,
      'location': location,
      'description': description,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (base64Images != null && base64Images.isNotEmpty) 'images': base64Images,
    };
    
    final response = await http.post(
      Uri.parse('$baseUrl/reports'),
      headers: _headers,
      body: jsonEncode(body),
    );
    final json = _handleResponse(response);
    return ReportModel.fromJson(json['data'] as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // CATEGORIES
  // ─────────────────────────────────────────────

  /// Ambil semua kategori laporan
  Future<List<CategoryModel>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _headers,
    );
    final json = _handleResponse(response);
    return (json['data'] as List)
        .map((e) => CategoryModel.fromJson(e))
        .toList();
  }

  // ─────────────────────────────────────────────
  // NOTIFICATIONS
  // ─────────────────────────────────────────────

  /// Ambil semua notifikasi user
  Future<List<NotificationModel>> getNotifications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: _headers,
    );
    final json = _handleResponse(response);
    return (json['data'] as List)
        .map((e) => NotificationModel.fromJson(e))
        .toList();
  }

  /// Ambil jumlah notifikasi yang belum dibaca
  Future<int> getUnreadNotificationCount() async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifications/unread-count'),
      headers: _headers,
    );
    final json = _handleResponse(response);
    return json['data']['count'] as int;
  }

  /// Tandai notifikasi sebagai sudah dibaca
  Future<void> markNotificationAsRead(String id) async {
    await http.post(
      Uri.parse('$baseUrl/notifications/$id/read'),
      headers: _headers,
    );
  }

  /// Tandai semua notifikasi sebagai sudah dibaca
  Future<void> markAllNotificationsAsRead() async {
    await http.post(
      Uri.parse('$baseUrl/notifications/read-all'),
      headers: _headers,
    );
  }

  // ─────────────────────────────────────────────
  // ADMIN
  // ─────────────────────────────────────────────

  /// Ambil statistik dashboard admin
  Future<AdminStatsModel> getAdminDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/dashboard'),
      headers: _headers,
    );
    return AdminStatsModel.fromJson(_handleResponse(response));
  }

  /// Update status laporan (admin only)
  Future<ReportModel> updateReportStatus(
    String id,
    ReportStatus status, {
    String? notes,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/reports/$id/status'),
      headers: _headers,
      body: jsonEncode({
        'status': status.value,
        if (notes != null) 'notes': notes,
      }),
    );
    final json = _handleResponse(response);
    return ReportModel.fromJson(json['data'] as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // HELPER
  // ─────────────────────────────────────────────

  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    final message = body['error']?['message'] ?? 'Terjadi kesalahan';
    throw ApiException(statusCode: response.statusCode, message: message);
  }
}

/// Exception khusus untuk error dari API
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
