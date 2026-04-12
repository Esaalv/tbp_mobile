import '../core/config/app_config.dart';

class CatalogMeta {
  const CatalogMeta({required this.id, required this.name});

  final int? id;
  final String name;

  factory CatalogMeta.fromJson(
    Map<String, dynamic>? json, {
    String label = '-',
  }) {
    if (json == null) {
      return CatalogMeta(id: null, name: label);
    }

    return CatalogMeta(
      id: int.tryParse(json['id']?.toString() ?? ''),
      name:
          json['nama_kategori']?.toString() ??
          json['nama_satuan']?.toString() ??
          label,
    );
  }
}

class StockInfo {
  const StockInfo({required this.stock, required this.statusBarang});

  final int stock;
  final String statusBarang;

  factory StockInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const StockInfo(stock: 0, statusBarang: 'Tidak Tersedia');
    }

    return StockInfo(
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      statusBarang: json['status_barang']?.toString() ?? 'Tidak Tersedia',
    );
  }
}

class BarangItem {
  const BarangItem({
    required this.id,
    required this.namaBarang,
    required this.fotoUrl,
    required this.kategori,
    required this.satuan,
    required this.stock,
    required this.updatedAt,
  });

  final int id;
  final String namaBarang;
  final String? fotoUrl;
  final CatalogMeta kategori;
  final CatalogMeta satuan;
  final StockInfo stock;
  final String? updatedAt;

  bool get isAvailable => stock.stock > 0;

  factory BarangItem.fromJson(Map<String, dynamic> json) {
    return BarangItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      namaBarang: json['nama_barang']?.toString() ?? '-',
      fotoUrl: AppConfig.resolveAssetUrl(json['foto_url']?.toString()),
      kategori: CatalogMeta.fromJson(
        json['kategori'] as Map<String, dynamic>?,
        label: 'Tanpa Kategori',
      ),
      satuan: CatalogMeta.fromJson(
        json['satuan'] as Map<String, dynamic>?,
        label: 'Tanpa Satuan',
      ),
      stock: StockInfo.fromJson(json['stock'] as Map<String, dynamic>?),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}
