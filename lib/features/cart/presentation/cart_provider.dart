import 'package:flutter/material.dart';

import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../../../models/transaction_models.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({required this.apiClient});

  final ApiClient apiClient;

  List<CartItem> _items = [];
  bool _loading = false;
  bool _submitting = false;
  String? _errorMessage;
  String? _successMessage;

  List<CartItem> get items => _items;
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void bindAuth(_) {}

  int get totalItems => _items.fold<int>(0, (sum, item) => sum + item.jumlah);

  Future<void> loadCart({bool force = false}) async {
    if (_loading && !force) {
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(
        '/keranjang',
        queryParameters: {'per_page': 50},
      );
      final data = _extract(response) as Map<String, dynamic>;
      _items = (data['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => CartItem.fromJson(item.cast<String, dynamic>()))
          .toList();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem({required int barangId, required int jumlah}) async {
    _submitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await apiClient.post(
        '/keranjang',
        data: {'barang_id': barangId, 'jumlah': jumlah},
      );
      _successMessage = 'Barang berhasil ditambahkan ke keranjang.';
      await loadCart(force: true);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateQuantity({required int id, required int jumlah}) async {
    _submitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await apiClient.put('/keranjang/$id', data: {'jumlah': jumlah});
      await loadCart(force: true);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteItem(int id) async {
    _submitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await apiClient.delete('/keranjang/$id');
      await loadCart(force: true);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<bool> submitPermohonan({
    required String unitKerja,
    required String namaKegiatan,
    required String hariAtauTanggal,
    required String waktuMulai,
    required String waktuSelesai,
    required String phone,
  }) async {
    _submitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await apiClient.post(
        '/permohonan/submit',
        data: {
          'unit_kerja': unitKerja,
          'nama_kegiatan': namaKegiatan,
          'hari_atau_tanggal': hariAtauTanggal,
          'waktu_mulai': waktuMulai,
          'waktu_selesai': waktuSelesai,
          'phone': phone,
        },
      );
      _successMessage = 'Permohonan berhasil dibuat.';
      await loadCart(force: true);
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
