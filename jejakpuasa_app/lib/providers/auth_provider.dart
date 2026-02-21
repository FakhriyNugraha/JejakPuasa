import 'package:flutter/foundation.dart';
import 'package:jejakpuasa_app/models/user_model.dart';
import 'package:jejakpuasa_app/services/api_service.dart';
import 'package:jejakpuasa_app/services/auth_service.dart';

/// AuthProvider: Mengelola status autentikasi user secara global.
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Cek token lokal saat app pertama kali dibuka.
  Future<bool> checkAuthStatus() async {
    final loggedIn = await ApiService.isLoggedIn();
    if (loggedIn) {
      try {
        _user = await AuthService.getMyProfile();
        notifyListeners();
        return true;
      } catch (_) {
        await ApiService.deleteToken();
        return false;
      }
    }
    return false;
  }

  /// Login pengguna.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await AuthService.login(email: email, password: password);
      _user = result['user'] as UserModel;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  /// Register pengguna baru.
  Future<bool> register(String name, String email, String password, String confirmation) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await AuthService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: confirmation,
      );
      _user = result['user'] as UserModel;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  /// Logout pengguna.
  Future<void> logout() async {
    _setLoading(true);
    await AuthService.logout();
    _user = null;
    _setLoading(false);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
