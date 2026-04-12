import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../../../core/storage/session_storage.dart';
import '../../../models/app_user.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.apiClient, required this.sessionStorage}) {
    apiClient.setUnauthorizedHandler(handleSessionExpired);
  }

  final ApiClient apiClient;
  final SessionStorage sessionStorage;

  AuthStatus _status = AuthStatus.initial;
  AppUser? _user;
  bool _logoutLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get logoutLoading => _logoutLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> bootstrap() async {
    final token = sessionStorage.token;
    if (token == null || token.isEmpty) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    final cached = sessionStorage.user;
    if (cached != null) {
      _user = AppUser.fromJson(cached);
      _status = AuthStatus.loading;
      notifyListeners();
    }

    try {
      final response = await apiClient.get('/auth/me');
      final data = _extractData(response);
      if (data is Map<String, dynamic>) {
        _user = AppUser.fromJson(data);
        await sessionStorage.saveUser(_user!.toJson());
      }
      _status = AuthStatus.authenticated;
      _errorMessage = null;
    } on ApiException catch (error) {
      await forceLogout(error.message);
      return;
    }

    notifyListeners();
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final trimmed = identifier.trim();
    final payload = RegExp(r'^\d+$').hasMatch(trimmed)
        ? {
            'nim': trimmed,
            'password': password,
            'device_name': AppConfig.deviceName,
          }
        : {
            'name': trimmed,
            'password': password,
            'device_name': AppConfig.deviceName,
          };

    try {
      final response = await apiClient.post('/auth/login', data: payload);
      final data = _extractData(response) as Map<String, dynamic>;
      final token = data['access_token']?.toString();
      final userJson = data['user'] as Map<String, dynamic>?;

      if (token == null || token.isEmpty || userJson == null) {
        throw ApiException(message: 'Respons login tidak lengkap.');
      }

      _user = AppUser.fromJson(userJson);
      await sessionStorage.saveToken(token);
      await sessionStorage.saveUser(_user!.toJson());
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout({bool remote = true}) async {
    _logoutLoading = true;
    notifyListeners();

    if (remote) {
      try {
        await apiClient.post('/auth/logout');
      } catch (_) {
        // Local cleanup tetap dilakukan walau server tidak merespons.
      }
    }

    await sessionStorage.clearSession();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = 'Logout berhasil.';
    _logoutLoading = false;
    notifyListeners();
  }

  Future<void> forceLogout([String? message]) async {
    await sessionStorage.clearSession();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _logoutLoading = false;
    _errorMessage = message ?? 'Sesi berakhir. Silakan login ulang.';
    notifyListeners();
  }

  Future<void> handleSessionExpired(String? message, String? code) async {
    final normalizedCode = (code ?? '').trim().toUpperCase();
    final normalizedMessage = (message ?? '').trim();

    if (normalizedCode == 'SESSION_EXPIRED') {
      await forceLogout(
        normalizedMessage.isNotEmpty
            ? normalizedMessage
            : 'Sesi habis. Silakan login ulang.',
      );
      return;
    }

    await forceLogout(
      normalizedMessage.isNotEmpty
          ? normalizedMessage
          : 'Unauthorized. Silakan login kembali.',
    );
  }

  dynamic _extractData(dynamic response) {
    if (response is Map<String, dynamic> && response['data'] != null) {
      return response['data'];
    }
    return response;
  }
}
