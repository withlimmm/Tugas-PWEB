import 'package:flutter/foundation.dart'; // Diperlukan untuk kIsWeb

class ApiConfig {
  // 1. Ganti IP LAN Laptop Anda di sini
  // Pastikan jalankan: php artisan serve --host=0.0.0.0 --port=8000
  static const String myIp = '192.168.1.2';

  static String get baseUrl {
    if (kIsWeb) {
      // Untuk Browser
      return 'http://localhost:8000/api';
    } else {
      // Untuk Android/iOS (Emulator & Fisik)
      // PERBAIKAN: Gunakan variabel $myIp agar konsisten
      return 'http://$myIp:8000/api';
    }
  }

  // Endpoint Login
  static String get login => '$baseUrl/login';

  // Endpoint Register
  static String get register => '$baseUrl/register';

  // Endpoint News
  static String get news => '$baseUrl/news';

  // Endpoint Komentar (Format sudah benar)
  // Hasil: http://192.168.1.2:8000/api/news/5/comments
  static String newsCommentEndpoint(int newsId) =>
      '$baseUrl/news/$newsId/comments';
}
