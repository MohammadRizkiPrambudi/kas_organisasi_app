import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

class ApiService {
  // Gunakan IP ini untuk Android Emulator
  // static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Gunakan IP ini untuk iOS Simulator atau Chrome
  // static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const String baseUrl = 'http://10.32.252.113:8000/api';

  Future<http.Response> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    return await http
        .post(
          url,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, String>{
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> getUserData(String token) async {
    final url = Uri.parse('$baseUrl/user');
    return await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> createIncome(
    String token,
    double amount,
    String description,
  ) async {
    final url = Uri.parse('$baseUrl/transaksi/kas-masuk');
    return await http
        .post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'amount': amount, 'description': description}),
        )
        .timeout(const Duration(seconds: 15));
  }

  // Metode untuk Pembayaran Kas Anggota (Contribution)
  Future<http.Response> createContribution(
    String token,
    double amount,
    String description,
    int month,
    int year,
  ) async {
    // URL diperbarui untuk mencocokkan rute Laravel yang baru
    final url = Uri.parse('$baseUrl/transaksi/pembayaran');
    return await http
        .post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'amount': amount,
            // 'description': description, // Dihapus karena tidak ada di validasi backend
            'month': month,
            'year': year,
          }),
        )
        .timeout(const Duration(seconds: 15));
  }

  // Metode baru untuk mendapatkan bulan pembayaran berikutnya dari backend
  Future<http.Response> fetchNextContributionMonth(String token) async {
    final url = Uri.parse('$baseUrl/transaksi/pembayaran-bulan-depan');
    return await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> createExpenditure(
    String token,
    double amount,
    String description,
  ) async {
    final url = Uri.parse('$baseUrl/transaksi/kas-keluar');
    return await http
        .post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'amount': amount, 'description': description}),
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> fetchDashboardSummary(String token) async {
    final url = Uri.parse('$baseUrl/kas/saldo');
    return await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> register(
    String name,
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/register');
    return await http
        .post(
          url,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, String>{
            'name': name,
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<List<dynamic>> getDailyTransactions(String token) async {
    final url = Uri.parse('$baseUrl/transaksi/harian');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      return responseData['data'];
    } else {
      throw Exception('Failed to load daily transactions');
    }
  }

  // Mengambil daftar semua anggota
  Future<http.Response> fetchMembers(String token) async {
    // URL diperbarui untuk mencocokkan rute Laravel yang baru
    final response = await http.get(
      Uri.parse('$baseUrl/anggota'),
      headers: <String, String>{'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Mengambil bulan pembayaran berikutnya untuk anggota spesifik
  Future<http.Response> fetchNextContributionMonthForMember(
    String token,
    String memberId,
  ) async {
    // URL diperbarui untuk mencocokkan rute Laravel yang baru
    final response = await http.get(
      Uri.parse('$baseUrl/transaksi/pembayaran-anggota-bulan-depan/$memberId'),
      headers: <String, String>{'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Mencatat iuran untuk anggota spesifik
  Future<http.Response> createContributionForMember(
    String token,
    String memberId,
    double amount,
    String description,
    int month,
    int year,
  ) async {
    // URL diperbarui untuk mencocokkan rute Laravel yang baru
    final response = await http.post(
      Uri.parse('$baseUrl/transaksi/pembayaran-anggota'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, dynamic>{
        'memberId': memberId,
        'amount': amount,
        'description': description,
        'month': month,
        'year': year,
      }),
    );
    return response;
  }
}
