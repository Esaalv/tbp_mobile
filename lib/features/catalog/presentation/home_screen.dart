import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../tracking/presentation/tracking_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _page = 1;
  String _statusFilter = 'ALL';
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
      builder: (context, provider, _) {
        final organisasi = context.read<AuthProvider>().user?.organisasi ?? '';
        final allItems = provider.items.where((item) {
          return _isOwnOrmawa(item.unitKerja, organisasi);
        }).toList();
        final filtered = _statusFilter == 'ALL'
            ? allItems
            : allItems
                  .where((item) => item.status.toUpperCase() == _statusFilter)
                  .toList();

        final totalPages = math.max(1, (filtered.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, filtered.length);
        final paged = filtered.isEmpty
            ? <dynamic>[]
            : filtered.sublist(start, end);

        final menunggu = allItems
            .where((e) => e.status.toLowerCase() == 'menunggu')
            .length;
        final disetujui = allItems
            .where((e) => e.status.toLowerCase() == 'disetujui')
            .length;
        final ditolak = allItems
            .where((e) => e.status.toLowerCase() == 'ditolak')
            .length;

        return RefreshIndicator(
          onRefresh: () => provider.loadTracking(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Beranda',
                  subtitle:
                      'Ringkasan riwayat peminjaman terbaru dan status pengajuan.',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              title: 'Menunggu',
                              value: menunggu.toString(),
                              selected: _statusFilter == 'MENUNGGU',
                              onTap: () => setState(() {
                                _statusFilter = 'MENUNGGU';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              title: 'Disetujui',
                              value: disetujui.toString(),
                              selected: _statusFilter == 'DISETUJUI',
                              onTap: () => setState(() {
                                _statusFilter = 'DISETUJUI';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              title: 'Ditolak',
                              value: ditolak.toString(),
                              selected: _statusFilter == 'DITOLAK',
                              onTap: () => setState(() {
                                _statusFilter = 'DITOLAK';
                                _page = 1;
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => setState(() {
                            _statusFilter = 'ALL';
                            _page = 1;
                          }),
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset Filter'),
                        ),
                      ),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tabel Riwayat',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 12),
                              if (provider.loading)
                                const LinearProgressIndicator()
                              else if (paged.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  child: Text('Belum ada data riwayat.'),
                                )
                              else
                                SizedBox(
                                  width: double.infinity,
                                  child: Scrollbar(
                                    thumbVisibility: true,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        columns: const [
                                          DataColumn(label: Text('Tanggal')),
                                          DataColumn(label: Text('Kegiatan')),
                                          DataColumn(label: Text('Barang')),
                                          DataColumn(label: Text('Jumlah')),
                                          DataColumn(label: Text('Status')),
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
                                              DataCell(
                                                Text(
                                                  item.barang?.namaBarang ??
                                                      '-',
                                                ),
                                              ),
                                              DataCell(
                                                Text(item.jumlah.toString()),
                                              ),
                                              DataCell(
                                                StatusBadge(
                                                  status: item.status,
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                                      ),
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
                    ],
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.onTap,
    required this.selected,
  });

  final String title;
  final String value;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDFF3FF) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? const Color(0xFF0F4C81)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
