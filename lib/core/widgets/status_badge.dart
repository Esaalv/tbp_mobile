import 'package:flutter/material.dart';

import 'app_badge.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.fallbackLabel = '-',
  });

  final String? status;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final normalized = (status ?? '').trim().toLowerCase();

    if (normalized.isEmpty) {
      return AppBadge(label: fallbackLabel);
    }

    switch (normalized) {
      case 'disetujui':
      case 'diterima':
      case 'tersedia':
        return AppBadge(
          label: _titleCase(status ?? fallbackLabel),
          backgroundColor: Color(0xFFDCFCE7),
          foregroundColor: Color(0xFF15803D),
        );
      case 'ditolak':
      case 'tidak tersedia':
        return AppBadge(
          label: _titleCase(status ?? fallbackLabel),
          backgroundColor: Color(0xFFFFE4E6),
          foregroundColor: Color(0xFFBE123C),
        );
      case 'dipinjam':
        return AppBadge(
          label: _titleCase(status ?? fallbackLabel),
          backgroundColor: Color(0xFFFFEDD5),
          foregroundColor: Color(0xFFC2410C),
        );
      case 'menunggu':
      default:
        return AppBadge(
          label: _titleCase(status ?? fallbackLabel),
          backgroundColor: const Color(0xFFEFF6FF),
          foregroundColor: const Color(0xFF1D4ED8),
        );
    }
  }

  static String _titleCase(String value) {
    final input = value.trim();
    if (input.isEmpty) {
      return '-';
    }
    return input[0].toUpperCase() + input.substring(1).toLowerCase();
  }
}
