import 'barang_item.dart';
import '../core/config/app_config.dart';

class ReturnAttachment {
  const ReturnAttachment({
    required this.status,
    required this.buktiFotoUrl,
    required this.updatedAt,
  });

  final String? status;
  final String? buktiFotoUrl;
  final String? updatedAt;

  factory ReturnAttachment.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ReturnAttachment(
        status: null,
        buktiFotoUrl: null,
        updatedAt: null,
      );
    }

    return ReturnAttachment(
      status: json['status_pengembalian']?.toString(),
      buktiFotoUrl: AppConfig.resolveAssetUrl(
        json['bukti_foto_url']?.toString(),
      ),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class PermohonanItem {
  const PermohonanItem({
    required this.id,
    required this.namaKegiatan,
    required this.unitKerja,
    required this.hariAtauTanggal,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.jumlah,
    required this.status,
    required this.phone,
    required this.barang,
    required this.pengembalian,
    required this.updatedAt,
  });

  final int id;
  final String namaKegiatan;
  final String unitKerja;
  final String? hariAtauTanggal;
  final String? waktuMulai;
  final String? waktuSelesai;
  final int jumlah;
  final String status;
  final String? phone;
  final BarangItem? barang;
  final ReturnAttachment? pengembalian;
  final String? updatedAt;

  factory PermohonanItem.fromJson(Map<String, dynamic> json) {
    return PermohonanItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      namaKegiatan: json['nama_kegiatan']?.toString() ?? '-',
      unitKerja: json['unit_kerja']?.toString() ?? '-',
      hariAtauTanggal: json['hari_atau_tanggal']?.toString(),
      waktuMulai: json['waktu_mulai']?.toString(),
      waktuSelesai: json['waktu_selesai']?.toString(),
      jumlah: int.tryParse(json['jumlah']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? '-',
      phone: json['phone']?.toString(),
      barang: json['barang'] is Map<String, dynamic>
          ? BarangItem.fromJson(json['barang'] as Map<String, dynamic>)
          : null,
      pengembalian: json['pengembalian'] is Map<String, dynamic>
          ? ReturnAttachment.fromJson(
              json['pengembalian'] as Map<String, dynamic>,
            )
          : null,
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class CartItem {
  const CartItem({
    required this.id,
    required this.jumlah,
    required this.barang,
    required this.updatedAt,
  });

  final int id;
  final int jumlah;
  final BarangItem? barang;
  final String? updatedAt;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      jumlah: int.tryParse(json['jumlah']?.toString() ?? '0') ?? 0,
      barang: json['barang'] is Map<String, dynamic>
          ? BarangItem.fromJson(json['barang'] as Map<String, dynamic>)
          : null,
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class ReturnProductItem {
  const ReturnProductItem({
    required this.id,
    required this.jumlah,
    required this.status,
    required this.barang,
  });

  final int id;
  final int jumlah;
  final String status;
  final BarangItem? barang;

  factory ReturnProductItem.fromJson(Map<String, dynamic> json) {
    return ReturnProductItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      jumlah: int.tryParse(json['jumlah']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? '-',
      barang: json['barang'] is Map<String, dynamic>
          ? BarangItem.fromJson(json['barang'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ReturnGroup {
  const ReturnGroup({
    required this.namaKegiatan,
    required this.unitKerja,
    required this.hariAtauTanggal,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.status,
    required this.statusPengembalian,
    required this.items,
    required this.updatedAt,
  });

  final String namaKegiatan;
  final String unitKerja;
  final String? hariAtauTanggal;
  final String? waktuMulai;
  final String? waktuSelesai;
  final String status;
  final String? statusPengembalian;
  final List<ReturnProductItem> items;
  final String? updatedAt;

  factory ReturnGroup.fromJson(Map<String, dynamic> json) {
    final list = (json['permohonans'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => ReturnProductItem.fromJson(item.cast<String, dynamic>()))
        .toList();

    return ReturnGroup(
      namaKegiatan: json['nama_kegiatan']?.toString() ?? '-',
      unitKerja: json['unit_kerja']?.toString() ?? '-',
      hariAtauTanggal: json['hari_atau_tanggal']?.toString(),
      waktuMulai: json['waktu_mulai']?.toString(),
      waktuSelesai: json['waktu_selesai']?.toString(),
      status: json['status']?.toString() ?? '-',
      statusPengembalian: json['status_pengembalian']?.toString(),
      items: list,
      updatedAt: json['updated_at']?.toString(),
    );
  }

  int get firstPermohonanId => items.isEmpty ? 0 : items.first.id;
}
