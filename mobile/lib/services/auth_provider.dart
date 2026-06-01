import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _userKey = 'jb_user';

  Map<String, dynamic>? _user;
  bool _loading = true;

  Map<String, dynamic>? get user => _user;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;
  String get fullName => _user?['fullName'] ?? '';
  String get email => _user?['email'] ?? '';
  String get role => _user?['role'] ?? '';
  String get userId => _user?['userId'] ?? '';

  AuthProvider() { _loadUser(); }

  Future<void> _loadUser() async {
    final stored = await _storage.read(key: _userKey);
    if (stored != null) {
      try { _user = jsonDecode(stored); } catch (_) { await _storage.deleteAll(); }
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await ApiService.login(email, password);
    if (data['role'] != 'SIGNATORY') {
      throw ApiException('This app is for signatories only. Use the web portal for banker access.');
    }
    await ApiService.saveToken(data['token']);
    _user = {'userId': data['userId'], 'email': data['email'], 'fullName': data['fullName'], 'role': data['role']};
    await _storage.write(key: _userKey, value: jsonEncode(_user));
    notifyListeners();
  }

  Future<void> register(String fullName, String email, String password, String phone) async {
    final data = await ApiService.register({
      'fullName': fullName, 'email': email, 'password': password,
      'phoneNumber': phone, 'role': 'SIGNATORY',
    });
    await ApiService.saveToken(data['token']);
    _user = {'userId': data['userId'], 'email': data['email'], 'fullName': data['fullName'], 'role': data['role']};
    await _storage.write(key: _userKey, value: jsonEncode(_user));
    notifyListeners();
  }

  Future<void> logout() async {
    await ApiService.clearAll();
    _user = null;
    notifyListeners();
  }
}
