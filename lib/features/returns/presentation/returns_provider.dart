import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../../../models/transaction_models.dart';

class ReturnsProvider extends ChangeNotifier {
  ReturnsProvider({required this.apiClient});

  final ApiClient apiClient;

  List<ReturnGroup> _items = [];
  bool _loading = false;
  bool _submitting = false;
  String? _errorMessage;
  String? _successMessage;

  List<ReturnGroup> get items => _items;
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void bindAuth(_) {}

  Future<void> loadReturns({bool force = false}) async {
    if (_loading && !force) {
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get('/pengembalian');
      final data = _extract(response);
      _items = (data as List? ?? const [])
          .whereType<Map>()
          .map((item) => ReturnGroup.fromJson(item.cast<String, dynamic>()))
          .toList();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> submitReturn({
    required int permohonanId,
    required String filePath,
  }) async {
    _submitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final formData = FormData.fromMap({
        'bukti_foto': await MultipartFile.fromFile(filePath),
      });
      await apiClient.post(
        '/pengembalian/$permohonanId',
        data: formData,
        multipart: true,
      );
      _successMessage = 'Pengembalian berhasil diajukan.';
      await loadReturns(force: true);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  dynamic _extract(dynamic response) {
    if (response is Map<String, dynamic> && response['data'] != null) {
      return response['data'];
    }
    return response;
  }
}
