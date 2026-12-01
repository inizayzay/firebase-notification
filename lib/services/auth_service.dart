import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // Firebase Web/REST API Key
  static const String apiKey = 'AIzaSyDeAI5MF8KyzX7wz4Fd_IuVm3ekq_Xthsw';

  // Endpoint API Firebase Authentication REST
  static const String loginUrl =
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey';
  
  // Endpoint API Lookup User Data
  // Catatan: Endpoint resmi Firebase untuk mengambil profil adalah accounts:lookup
  static const String lookupUrl =
      'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=$apiKey';

  /// Melakukan login menggunakan Email & Password
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return data;
    } else {
      final errorMessage = _parseFirebaseError(data);
      throw Exception(errorMessage);
    }
  }

  /// Mengambil data profile pengguna berdasarkan idToken
  static Future<Map<String, dynamic>> getUserProfile(String idToken) async {
    final response = await http.post(
      Uri.parse(lookupUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': idToken,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      final users = data['users'] as List<dynamic>?;
      if (users != null && users.isNotEmpty) {
        return users[0] as Map<String, dynamic>;
      }
      throw Exception('Data pengguna tidak ditemukan.');
    } else {
      final errorMessage = _parseFirebaseError(data);
      throw Exception(errorMessage);
    }
  }

  /// Menerjemahkan pesan error Firebase ke pesan bahasa Indonesia yang mudah dimengerti
  static String _parseFirebaseError(Map<String, dynamic> data) {
    if (data.containsKey('error') && data['error'] is Map) {
      final errorObj = data['error'] as Map<String, dynamic>;
      final message = errorObj['message'] as String? ?? 'Terjadi kesalahan';

      if (message.contains('EMAIL_NOT_FOUND')) {
        return 'Email tidak terdaftar.';
      } else if (message.contains('INVALID_PASSWORD')) {
        return 'Password salah. Silakan periksa kembali.';
      } else if (message.contains('INVALID_LOGIN_CREDENTIALS')) {
        return 'Email atau password yang dimasukkan salah.';
      } else if (message.contains('USER_DISABLED')) {
        return 'Akun pengguna ini telah dinonaktifkan.';
      } else if (message.contains('TOO_MANY_ATTEMPTS_TRY_LATER')) {
        return 'Terlalu banyak percobaan gagal. Silakan coba lagi nanti.';
      } else if (message.contains('INVALID_ID_TOKEN') ||
          message.contains('TOKEN_EXPIRED')) {
        return 'Sesi login telah kedaluwarsa. Silakan login kembali.';
      }
      return message;
    }
    return 'Terjadi kesalahan koneksi atau server.';
  }
}
