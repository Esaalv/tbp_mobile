import 'package:flutter/material.dart';

import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../../../models/barang_item.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider({required this.apiClient});

  final ApiClient apiClient;

  List<BarangItem> _items = [];
  BarangItem? _selected;
  bool _loading = false;
  String? _errorMessage;
  String _search = '';

  List<BarangItem> get items => _items;
  BarangItem? get selected => _selected;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;
  String get search => _search;

  void bindAuth(_) {}

  Future<void> loadItems({String? search, bool force = false}) async {
    if (_loading && !force) {
      return;
    }

    _loading = true;
    _errorMessage = null;
    if (search != null) {
      _search = search;
    }
    notifyListeners();

    try {
      final response = await apiClient.get(
        '/barang',
        queryParameters: {'search': _search, 'per_page': 24},
      );
      final data = _extract(response) as Map<String, dynamic>;
      final items = (data['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => BarangItem.fromJson(item.cast<String, dynamic>()))
          .toList();
      _items = items;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<BarangItem?> loadDetail(int id) async {
    final cached = _items.where((item) => item.id == id).toList();
    if (cached.isNotEmpty) {
      _selected = cached.first;
      notifyListeners();
    }

    try {
      final response = await apiClient.get('/barang/$id');
      final data = _extract(response);
      if (data is Map<String, dynamic>) {
        _selected = BarangItem.fromJson(data);
        notifyListeners();
      }
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }

    return _selected;
  }

  dynamic _extract(dynamic response) {
    if (response is Map<String, dynamic> && response['data'] != null) {
      return response['data'];
    }
    return response;
  }
}
