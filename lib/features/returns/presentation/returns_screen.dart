import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../../core/widgets/status_badge.dart';
import 'returns_provider.dart';

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  int _page = 1;
  String _statusFilter = 'ALL';
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReturnsProvider>().loadReturns();
      }
    });
  }

  Future<void> _openDetail(BuildContext context, dynamic item) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final returnsProvider = context.read<ReturnsProvider>();
    final picked = await showModalBottomSheet<_ReturnUploadPayload>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReturnDetailSheet(group: item),
    );

    if (picked == null || !mounted) {
      return;
    }

    final success = await returnsProvider.submitReturn(
      permohonanId: picked.permohonanId,
      filePath: picked.filePath,
    );

    if (!mounted) {
      return;
    }

    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Pengembalian berhasil dikirim'
              : returnsProvider.errorMessage ?? 'Gagal mengirim pengembalian',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReturnsProvider>(
      builder: (context, provider, _) {
        final all = provider.items;
        final menunggu = all
            .where(
              (e) => (e.statusPengembalian ?? '').toLowerCase() == 'menunggu',
            )
            .toList();
        final diterima = all
            .where(
              (e) => (e.statusPengembalian ?? '').toLowerCase() == 'diterima',
            )
            .toList();
        final ditolak = all
            .where(
              (e) => (e.statusPengembalian ?? '').toLowerCase() == 'ditolak',
            )
            .toList();

        final list = _statusFilter == 'MENUNGGU'
            ? menunggu
            : _statusFilter == 'DITERIMA'
            ? diterima
            : _statusFilter == 'DITOLAK'
            ? ditolak
            : all;

        final totalPages = math.max(1, (list.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, list.length);
        final paged = list.isEmpty ? <dynamic>[] : list.sublist(start, end);

        return RefreshIndicator(
          onRefresh: () => provider.loadReturns(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Pengembalian',
                  subtitle:
                      'Kelola pengajuan bukti pengembalian dan pantau status verifikasi.',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _FilterStat(
                              title: 'Menunggu',
                              value: menunggu.length,
                              selected: _statusFilter == 'MENUNGGU',
                              onTap: () => setState(() {
                                _statusFilter = 'MENUNGGU';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FilterStat(
                              title: 'Diterima',
                              value: diterima.length,
                              selected: _statusFilter == 'DITERIMA',
                              onTap: () => setState(() {
                                _statusFilter = 'DITERIMA';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FilterStat(
                              title: 'Ditolak',
                              value: ditolak.length,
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
                      if (provider.submitting)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                sliver: paged.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Belum ada data pengembalian.'),
                        ),
                      )
                    : SliverList.separated(
                        itemBuilder: (context, index) {
                          final group = paged[index];
                          final canSubmit =
                              group.status.toLowerCase() == 'disetujui';
                          final returnStatus = canSubmit
                              ? (group.statusPengembalian ??
                                    'Belum dikembalikan')
                              : 'Belum disetujui';
                          return Card(
                            child: ListTile(
                              onTap: provider.submitting
                                  ? null
                                  : () => _openDetail(context, group),
                              contentPadding: const EdgeInsets.all(12),
                              title: Text(group.namaKegiatan),
                              subtitle: Row(
                                children: [
                                  Expanded(child: Text(group.unitKerja)),
                                  StatusBadge(status: returnStatus),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemCount: paged.length,
                      ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: PaginationControls(
                    currentPage: currentPage,
                    totalPages: totalPages,
                    onPageChanged: (value) => setState(() => _page = value),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReturnDetailSheet extends StatefulWidget {
  const _ReturnDetailSheet({required this.group});

  final dynamic group;

  @override
  State<_ReturnDetailSheet> createState() => _ReturnDetailSheetState();
}

class _ReturnDetailSheetState extends State<_ReturnDetailSheet> {
  String? _filePath;

  Future<void> _pickFile() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() {
        _filePath = file.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReturnsProvider>();
    final group = widget.group;
    final canSubmit = group.status.toLowerCase() == 'disetujui';
    final returnStatus = canSubmit
        ? (group.statusPengembalian ?? 'Belum dikembalikan')
        : 'Belum disetujui';

    return DraggableScrollableSheet(
      initialChildSize: 0.84,
      minChildSize: 0.45,
      maxChildSize: 0.97,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Center(
                child: Container(
                  height: 5,
                  width: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                group.namaKegiatan,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                group.unitKerja,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(status: 'Pengajuan: ${group.status}'),
                  StatusBadge(status: 'Pengembalian: $returnStatus'),
                ],
              ),
              const SizedBox(height: 10),
              ...group.items.map<Widget>((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      AppNetworkImage(
                        imageUrl: item.barang?.fotoUrl,
                        height: 46,
                        width: 46,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.barang?.namaBarang ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Jumlah: ${item.jumlah}',
                              style: const TextStyle(color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: canSubmit ? _pickFile : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Pilih Foto Bukti'),
              ),
              if (!canSubmit)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Pengajuan belum disetujui, jadi bukti pengembalian belum bisa dikirim.',
                    style: TextStyle(
                      color: Color(0xFFBE123C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (_filePath != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(
                    File(_filePath!),
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed:
                    !canSubmit ||
                        _filePath == null ||
                        group.firstPermohonanId == 0 ||
                        provider.submitting
                    ? null
                    : () {
                        Navigator.of(context).pop(
                          _ReturnUploadPayload(
                            permohonanId: group.firstPermohonanId,
                            filePath: _filePath!,
                          ),
                        );
                      },
                child: provider.submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Text('Kirim Bukti Pengembalian'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterStat extends StatelessWidget {
  const _FilterStat({
    required this.title,
    required this.value,
    required this.onTap,
    required this.selected,
  });

  final String title;
  final int value;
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
                '$value',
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

class _ReturnUploadPayload {
  const _ReturnUploadPayload({
    required this.permohonanId,
    required this.filePath,
  });

  final int permohonanId;
  final String filePath;
}
