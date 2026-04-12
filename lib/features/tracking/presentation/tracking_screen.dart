import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/transaction_models.dart';
import 'tracking_provider.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with AutomaticKeepAliveClientMixin {
  DateTime _focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  int _page = 1;
  String _statusFilter = 'ALL';
  static const _pageSize = 10;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final provider = context.read<TrackingProvider>();
      provider.loadTracking();
      provider.syncStatus();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _openSchedulesByDate(
    BuildContext context,
    DateTime date,
    List<_ScheduleGroup> schedules,
  ) {
    if (schedules.isEmpty) {
      return;
    }

    final sortedSchedules = [...schedules]
      ..sort((a, b) {
        final aStart = a.waktuMulai ?? '';
        final bStart = b.waktuMulai ?? '';
        final byTime = aStart.compareTo(bStart);
        if (byTime != 0) {
          return byTime;
        }
        return a.namaKegiatan.toLowerCase().compareTo(
          b.namaKegiatan.toLowerCase(),
        );
      });

    _openScheduleDetail(context, sortedSchedules.first);
  }

  void _openScheduleDetail(BuildContext context, _ScheduleGroup item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.info_outline_rounded,
          size: 52,
          color: Color(0xFF38BDF8),
        ),
        title: Text(
          item.namaKegiatan,
          style: const TextStyle(fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Unit Kerja: ${item.unitKerja}'),
            Text(
              'Waktu: ${formatTime(item.waktuMulai)} - ${formatTime(item.waktuSelesai)}',
            ),
            const SizedBox(height: 8),
            const Text('Status Permohonan'),
            const SizedBox(height: 4),
            StatusBadge(status: item.status),
            const SizedBox(height: 8),
            const Text('Status Pengembalian'),
            const SizedBox(height: 4),
            StatusBadge(
              status: item.statusPengembalian ?? 'Belum dikembalikan',
            ),
            const SizedBox(height: 8),
            Text('Total Barang: ${item.items.length} item'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<TrackingProvider>(
      builder: (context, provider, _) {
        final grouped = _groupSchedules(provider.items);
        final filtered = _statusFilter == 'ALL'
            ? grouped
            : grouped
                  .where((e) => e.status.toUpperCase() == _statusFilter)
                  .toList();

        final totalPages = math.max(1, (filtered.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, filtered.length);
        final paged = filtered.isEmpty
            ? <_ScheduleGroup>[]
            : filtered.sublist(start, end);

        final menunggu = grouped
            .where((e) => e.status.toLowerCase() == 'menunggu')
            .length;
        final disetujui = grouped
            .where((e) => e.status.toLowerCase() == 'disetujui')
            .length;
        final ditolak = grouped
            .where((e) => e.status.toLowerCase() == 'ditolak')
            .length;

        final bookingByDate = <String, List<_ScheduleGroup>>{};
        for (final item in filtered) {
          final key = item.dateKey;
          bookingByDate.putIfAbsent(key, () => []).add(item);
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadTracking(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Tracking',
                  subtitle:
                      'Pantau jadwal peminjaman dan status pengembalian secara detail per kegiatan.',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CalendarCard(
                        month: _focusedMonth,
                        bookingsByDate: bookingByDate,
                        onMonthChanged: (value) =>
                            setState(() => _focusedMonth = value),
                        onDateTap: (date, schedules) =>
                            _openSchedulesByDate(context, date, schedules),
                      ),
                      const SizedBox(height: 12),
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
                                'Data Jadwal',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 10),
                              if (provider.loading)
                                const LinearProgressIndicator()
                              else if (paged.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Text('Tidak ada data tracking.'),
                                )
                              else
                                Scrollbar(
                                  thumbVisibility: true,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columns: const [
                                        DataColumn(label: Text('Tanggal')),
                                        DataColumn(label: Text('Unit')),
                                        DataColumn(label: Text('Kegiatan')),
                                        DataColumn(label: Text('Waktu')),
                                        DataColumn(label: Text('Barang')),
                                        DataColumn(label: Text('Status')),
                                        DataColumn(label: Text('Kembali')),
                                      ],
                                      rows: paged.map((item) {
                                        return DataRow(
                                          onSelectChanged: (_) =>
                                              _openScheduleDetail(
                                                context,
                                                item,
                                              ),
                                          cells: [
                                            DataCell(
                                              Text(
                                                formatDateOnly(
                                                  item.hariAtauTanggal,
                                                ),
                                              ),
                                            ),
                                            DataCell(Text(item.unitKerja)),
                                            DataCell(Text(item.namaKegiatan)),
                                            DataCell(
                                              Text(
                                                '${formatTime(item.waktuMulai)} - ${formatTime(item.waktuSelesai)}',
                                              ),
                                            ),
                                            DataCell(
                                              Text('${item.items.length} item'),
                                            ),
                                            DataCell(
                                              StatusBadge(status: item.status),
                                            ),
                                            DataCell(
                                              StatusBadge(
                                                status:
                                                    item.statusPengembalian ??
                                                    'Belum',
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

  List<_ScheduleGroup> _groupSchedules(List<PermohonanItem> source) {
    final grouped = <String, List<PermohonanItem>>{};

    for (final item in source) {
      final date = item.hariAtauTanggal ?? '';
      final key = [
        date,
        item.unitKerja.toLowerCase(),
        item.namaKegiatan.toLowerCase(),
        item.waktuMulai ?? '',
        item.waktuSelesai ?? '',
      ].join('|');
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final result = grouped.entries.map((entry) {
      final items = entry.value;
      final first = items.first;
      final statusPengembalian = _resolveReturnStatus(items);

      return _ScheduleGroup(
        dateKey: first.hariAtauTanggal ?? '',
        namaKegiatan: first.namaKegiatan,
        unitKerja: first.unitKerja,
        hariAtauTanggal: first.hariAtauTanggal,
        waktuMulai: first.waktuMulai,
        waktuSelesai: first.waktuSelesai,
        status: first.status,
        statusPengembalian: statusPengembalian,
        items: items,
      );
    }).toList();

    result.sort((a, b) {
      final aDate =
          DateTime.tryParse(a.hariAtauTanggal ?? '') ?? DateTime(1970);
      final bDate =
          DateTime.tryParse(b.hariAtauTanggal ?? '') ?? DateTime(1970);
      if (aDate != bDate) {
        return bDate.compareTo(aDate);
      }
      return b.namaKegiatan.toLowerCase().compareTo(
        a.namaKegiatan.toLowerCase(),
      );
    });

    return result;
  }

  String? _resolveReturnStatus(List<PermohonanItem> items) {
    final statuses = items
        .map((e) => e.pengembalian?.status?.trim())
        .whereType<String>()
        .where((e) => e.isNotEmpty)
        .map((e) => e.toLowerCase())
        .toSet();

    if (statuses.contains('ditolak')) {
      return 'Ditolak';
    }
    if (statuses.contains('menunggu')) {
      return 'Menunggu';
    }
    if (statuses.contains('diterima')) {
      return 'Diterima';
    }
    return null;
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.month,
    required this.bookingsByDate,
    required this.onMonthChanged,
    required this.onDateTap,
  });

  final DateTime month;
  final Map<String, List<_ScheduleGroup>> bookingsByDate;
  final ValueChanged<DateTime> onMonthChanged;
  final void Function(DateTime date, List<_ScheduleGroup> schedules) onDateTap;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final startWeekday = firstDay.weekday % 7;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final totalCells = ((startWeekday + daysInMonth) / 7).ceil() * 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_monthName(month.month)} ${month.year}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      onMonthChanged(DateTime(month.year, month.month - 1, 1)),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  onPressed: () =>
                      onMonthChanged(DateTime(month.year, month.month + 1, 1)),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              itemCount: totalCells,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 86,
              ),
              itemBuilder: (context, index) {
                final day = index - startWeekday + 1;
                final inMonth = day > 0 && day <= daysInMonth;
                if (!inMonth) {
                  return const _CalendarCell();
                }

                final date = DateTime(month.year, month.month, day);
                final key =
                    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                final schedules =
                    bookingsByDate[key] ?? const <_ScheduleGroup>[];

                return _CalendarCell(
                  day: day,
                  schedules: schedules,
                  onTap: schedules.isEmpty
                      ? null
                      : () => onDateTap(date, schedules),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return names[month - 1];
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({this.day, this.schedules = const [], this.onTap});

  final int? day;
  final List<_ScheduleGroup> schedules;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = day == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                day.toString(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              if (schedules.isNotEmpty)
                ...schedules
                    .take(2)
                    .map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(
                            item.status,
                          ).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.namaKegiatan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: _statusColor(item.status),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
            ],
          );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: content,
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'disetujui':
        return const Color(0xFF059669);
      case 'ditolak':
        return const Color(0xFFBE123C);
      default:
        return const Color(0xFF1D4ED8);
    }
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

class _ScheduleGroup {
  const _ScheduleGroup({
    required this.dateKey,
    required this.namaKegiatan,
    required this.unitKerja,
    required this.hariAtauTanggal,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.status,
    required this.statusPengembalian,
    required this.items,
  });

  final String dateKey;
  final String namaKegiatan;
  final String unitKerja;
  final String? hariAtauTanggal;
  final String? waktuMulai;
  final String? waktuSelesai;
  final String status;
  final String? statusPengembalian;
  final List<PermohonanItem> items;
}
