import 'package:flutter/material.dart';
import 'package:laporpadang1/models/auth_response_model.dart';
import 'package:laporpadang1/models/user_model.dart';
import 'package:laporpadang1/services/api_service.dart';

/// Holds authentication state for the whole app.
/// Wraps [ApiService] so UI can react to loading / error / user changes.
class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Restore an existing session by fetching the profile (token persists
  /// in [ApiService] memory). Returns true when a session is active.
  Future<bool> restoreSession() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _api.getProfile();
      return true;
    } on ApiException {
      // No active session — that's fine, go to login.
      _user = null;
      return false;
    } catch (_) {
      _user = null;
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.login(email, password);
      _user = res.user;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _user = res.user;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _api.getProfile();
      notifyListeners();
    } catch (_) {
      // ignore — keep current user
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // ignore network errors on logout
    }
    _api.clearToken();
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
