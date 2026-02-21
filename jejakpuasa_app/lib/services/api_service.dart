import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jejakpuasa_app/config/app_config.dart';

/// ApiService: HTTP client terpusat untuk semua request ke Laravel API.
/// Secara otomatis menyisipkan token Bearer di setiap request terproteksi.
class ApiService {
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';

  // ==============================
  // Manajemen Token
  // ==============================

  /// Simpan token ke secure storage
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Ambil token dari secure storage
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Hapus token saat logout
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Cek apakah sudah login (ada token)
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ==============================
  // HTTP Headers
  // ==============================

  /// Header dasar tanpa autentikasi
  static Map<String, String> _jsonHeaders() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Header dengan token autentikasi Bearer
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==============================
  // HTTP Methods
  // ==============================

  /// GET request (memerlukan token)
  static Future<dynamic> get(String endpoint) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _authHeaders();
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: AppConfig.timeoutSeconds));
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    } on HttpException {
      throw Exception('Terjadi error HTTP.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    }
  }

  /// POST request (memerlukan token)
  static Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _authHeaders();
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: AppConfig.timeoutSeconds));
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    }
  }

  /// POST request tanpa token (untuk login/register)
  static Future<dynamic> postPublic(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final response = await http
          .post(uri, headers: _jsonHeaders(), body: jsonEncode(body))
          .timeout(const Duration(seconds: AppConfig.timeoutSeconds));
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    }
  }

  /// PUT request (memerlukan token)
  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _authHeaders();
      final response = await http
          .put(uri, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: AppConfig.timeoutSeconds));
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    }
  }

  /// DELETE request (memerlukan token)
  static Future<dynamic> delete(String endpoint) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _authHeaders();
      final response = await http
          .delete(uri, headers: headers)
          .timeout(const Duration(seconds: AppConfig.timeoutSeconds));
      return _handleResponse(response);
    } on SocketException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Periksa koneksi lokal Anda.');
    }
  }

  // ==============================
  // Response Handler
  // ==============================

  static dynamic _handleResponse(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (kDebugMode) {
      debugPrint('[API] ${response.statusCode} ${response.request?.url}');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else if (response.statusCode == 401) {
      deleteToken(); // Reset token jika tidak valid
      throw Exception('Sesi berakhir. Silakan login kembali.');
    } else if (response.statusCode == 404) {
      throw Exception('Data tidak ditemukan.');
    } else if (response.statusCode == 422) {
      // Validation error dari Laravel
      final errors = decoded['errors'];
      if (errors != null && errors is Map) {
        final firstError = (errors.values.first as List).first;
        throw Exception(firstError);
      }
      throw Exception(decoded['message'] ?? 'Validasi gagal.');
    } else {
      throw Exception(decoded['message'] ?? 'Terjadi kesalahan pada server.');
    }
  }
}
