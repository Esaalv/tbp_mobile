import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../tracking/presentation/tracking_provider.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _page = 1;
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TrackingProvider>().loadTracking(force: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TrackingProvider>(
      builder: (context, provider, child) {
        final organisasi = context.read<AuthProvider>().user?.organisasi ?? '';
        final list = provider.items.where((item) {
          return _isOwnOrmawa(item.unitKerja, organisasi);
        }).toList();
        final totalPages = math.max(1, (list.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, list.length);
        final paged = list.isEmpty ? <dynamic>[] : list.sublist(start, end);

        return RefreshIndicator(
          onRefresh: () => provider.loadTracking(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Riwayat',
                  subtitle:
                      'Semua riwayat permohonan dan pengembalian dengan detail status.',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: provider.loading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : paged.isEmpty
                          ? const Text('Belum ada riwayat.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Scrollbar(
                                  thumbVisibility: true,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columns: const [
                                        DataColumn(label: Text('Tanggal')),
                                        DataColumn(label: Text('Kegiatan')),
                                        DataColumn(label: Text('Unit Kerja')),
                                        DataColumn(label: Text('Barang')),
                                        DataColumn(label: Text('Jumlah')),
                                        DataColumn(
                                          label: Text('Status Pinjam'),
                                        ),
                                        DataColumn(
                                          label: Text('Status Kembali'),
                                        ),
                                      ],
                                      rows: paged.map<DataRow>((item) {
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Text(
                                                formatDateOnly(
                                                  item.hariAtauTanggal,
                                                ),
                                              ),
                                            ),
                                            DataCell(Text(item.namaKegiatan)),
                                            DataCell(Text(item.unitKerja)),
                                            DataCell(
                                              Text(
                                                item.barang?.namaBarang ?? '-',
                                              ),
                                            ),
                                            DataCell(
                                              Text(item.jumlah.toString()),
                                            ),
                                            DataCell(
                                              StatusBadge(status: item.status),
                                            ),
                                            DataCell(
                                              StatusBadge(
                                                status:
                                                    item.pengembalian?.status ??
                                                    'Belum dikembalikan',
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                PaginationControls(
                                  currentPage: currentPage,
                                  totalPages: totalPages,
                                  onPageChanged: (value) =>
                                      setState(() => _page = value),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isOwnOrmawa(String unitKerja, String organisasi) {
    final org = _normalizeText(organisasi);
    if (org.isEmpty || org == '-') {
      return true;
    }

    final unit = _normalizeText(unitKerja);
    return unit == org || unit.contains(org) || org.contains(unit);
  }

  String _normalizeText(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}
