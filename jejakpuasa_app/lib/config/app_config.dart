class AppConfig {
  // =============================================
  // PENTING: Ganti IP ini dengan IP lokal komputer Anda
  // Cara cek: buka CMD → ketik `ipconfig` → lihat IPv4 Address
  // Contoh: static const String _baseIp = '192.168.1.5';
  // =============================================
  static const String _baseIp = '192.168.1.5';
  static const String _projectPath = 'jejakpuasa_api/public';

  static const String baseUrl = 'http://$_baseIp/$_projectPath/api';

  // Timeout untuk HTTP request (dalam detik)
  static const int timeoutSeconds = 15;
}
