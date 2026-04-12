import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../../../core/storage/session_storage.dart';
import '../../../models/transaction_models.dart';
import '../../auth/presentation/auth_provider.dart';

class TrackingProvider extends ChangeNotifier {
  TrackingProvider({required this.apiClient});

  final ApiClient apiClient;
  SessionStorage? _sessionStorage;

  List<PermohonanItem> _items = [];
  bool _loading = false;
  String? _errorMessage;
  String? _syncMessage;
  DateTime? _lastSync;
  Timer? _timer;

  List<PermohonanItem> get items => _items;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  String? get syncMessage => _syncMessage;
  DateTime? get lastSync => _lastSync;

  void bindAuth(AuthProvider authProvider) {
    _sessionStorage = authProvider.sessionStorage;
  }

  Future<void> loadTracking({bool force = false}) async {
    if (_loading && !force) {
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(
        '/permohonan',
        queryParameters: {'per_page': 200, 'scope': 'global'},
      );
      final data = _extract(response) as Map<String, dynamic>;
      _items = (data['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => PermohonanItem.fromJson(item.cast<String, dynamic>()))
          .toList();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> syncStatus() async {
    try {
      final since = _sessionStorage?.lastSync ?? _lastSync?.toIso8601String();
      final queryParams = <String, dynamic>{'scope': 'global'};
      if (since?.isNotEmpty ?? false) {
        queryParams['since'] = since;
      }
      final response = await apiClient.get(
        '/sync/status',
        queryParameters: queryParams,
      );
      final data = _extract(response) as Map<String, dynamic>;
      final count = int.tryParse(data['count']?.toString() ?? '0') ?? 0;
      _syncMessage = count > 0
          ? '$count perubahan status terbaru'
          : 'Status sudah sinkron';
      _lastSync = DateTime.now();
      await _sessionStorage?.saveLastSync(_lastSync!.toIso8601String());
      if (count > 0) {
        await loadTracking(force: true);
        return;
      }
      notifyListeners();
    } on ApiException catch (error) {
      _syncMessage = error.message;
      notifyListeners();
    }
  }

  void startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(AppConfig.pollingInterval, (_) => syncStatus());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  dynamic _extract(dynamic response) {
    if (response is Map<String, dynamic> && response['data'] != null) {
      return response['data'];
    }
    return response;
  }
}
