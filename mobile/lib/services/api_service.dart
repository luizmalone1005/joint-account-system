import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/theme.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'jb_token';

  static Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);
  static Future<String?> getToken() => _storage.read(key: _tokenKey);
  static Future<void> clearToken() => _storage.delete(key: _tokenKey);
  static Future<void> clearAll() => _storage.deleteAll();

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static dynamic _parse(http.Response res) {
    if (res.body.isEmpty) return null;
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body is Map ? (body['message'] ?? 'Request failed') : 'Request failed';
    throw ApiException(msg.toString(), res.statusCode);
  }

  static Future<dynamic> get(String path) async =>
      _parse(await http.get(Uri.parse('$kBaseUrl$path'), headers: await _headers()));

  static Future<dynamic> post(String path, {Map<String, dynamic>? body, bool auth = true}) async =>
      _parse(await http.post(Uri.parse('$kBaseUrl$path'),
          headers: await _headers(auth: auth),
          body: body != null ? jsonEncode(body) : null));

  // AUTH
  static Future<Map<String, dynamic>> login(String email, String password) async =>
      await post('/auth/login', body: {'email': email, 'password': password}, auth: false);
  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async =>
      await post('/auth/register', body: data, auth: false);

  // ACCOUNTS
  static Future<List<dynamic>> getAccounts() async => await get('/accounts');
  static Future<Map<String, dynamic>> getAccount(String id) async => await get('/accounts/$id');

  // TRANSACTIONS
  static Future<List<dynamic>> getMyTransactions() async => await get('/transactions?view=mine');
  static Future<List<dynamic>> getPendingApprovals() async => await get('/transactions?view=pending');
  static Future<Map<String, dynamic>> getTransaction(String id) async => await get('/transactions/$id');
  static Future<Map<String, dynamic>> createTransaction(Map<String, dynamic> data) async =>
      await post('/transactions', body: data);
  static Future<Map<String, dynamic>> approveTransaction(String id, String otp) async =>
      await post('/transactions/$id/approve', body: {'otpCode': otp});
  static Future<Map<String, dynamic>> rejectTransaction(String id, String otp, String? reason) async =>
      await post('/transactions/$id/reject', body: {'otpCode': otp, 'reason': reason ?? ''});

  // OTP
  static Future<Map<String, dynamic>> generateOTP(String transactionId) async =>
      await post('/otp/generate?transactionId=$transactionId');
}
