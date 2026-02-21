import 'package:jejakpuasa_app/models/user_model.dart';
import 'package:jejakpuasa_app/services/api_service.dart';

/// AuthService: Mengelola proses login, register, dan logout.
class AuthService {
  /// Daftarkan pengguna baru.
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await ApiService.postPublic('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });

    final token = response['data']['token'];
    await ApiService.saveToken(token);

    return {
      'user': UserModel.fromJson(response['data']['user']),
      'token': token,
    };
  }

  /// Login pengguna dengan email dan password.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.postPublic('/login', {
      'email': email,
      'password': password,
    });

    final token = response['data']['token'];
    await ApiService.saveToken(token);

    return {
      'user': UserModel.fromJson(response['data']['user']),
      'token': token,
    };
  }

  /// Logout pengguna dan hapus token lokal.
  static Future<void> logout() async {
    try {
      await ApiService.post('/logout', {});
    } catch (_) {
      // Tetap hapus token lokal meski request gagal
    } finally {
      await ApiService.deleteToken();
    }
  }

  /// Ambil profil user yang sedang login.
  static Future<UserModel> getMyProfile() async {
    final response = await ApiService.get('/me');
    return UserModel.fromJson(response['data']);
  }
}
