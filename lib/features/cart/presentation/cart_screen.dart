import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../navigation/presentation/navigation_provider.dart';
import '../../tracking/presentation/tracking_provider.dart';
import 'cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _unitController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  int _page = 1;
  String _stockFilter = 'ALL';
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final auth = context.read<AuthProvider>();
      _unitController.text = auth.user?.organisasi ?? '';
      context.read<CartProvider>().loadCart();
    });
  }

  @override
  void dispose() {
    _unitController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (value != null) {
      _dateController.text = value.toIso8601String().split('T').first;
    }
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (value != null) {
      controller.text =
          '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    }
  }

  String _normalizeTime(String value) {
    final cleaned = value.replaceAll('.', ':').replaceAll(' ', '');
    if (cleaned.contains(':')) {
      final parts = cleaned.split(':');
      if (parts.length >= 2) {
        final hour = parts[0].padLeft(2, '0');
        final minute = parts[1].padLeft(2, '0');
        return '$hour:$minute';
      }
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, provider, _) {
        final allItems = provider.items;
        final inStock = allItems
            .where((e) => (e.barang?.stock.stock ?? 0) > 0)
            .toList();
        final outStock = allItems
            .where((e) => (e.barang?.stock.stock ?? 0) <= 0)
            .toList();
        final list = _stockFilter == 'IN'
            ? inStock
            : _stockFilter == 'OUT'
            ? outStock
            : allItems;

        final totalPages = math.max(1, (list.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, list.length);
        final paged = list.isEmpty ? <dynamic>[] : list.sublist(start, end);

        return RefreshIndicator(
          onRefresh: () => provider.loadCart(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Keranjang',
                  subtitle:
                      'Kelola item pinjaman lalu kirim form permohonan kegiatan.',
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
                            child: _FilterStat(
                              title: 'Stok tersedia',
                              value: inStock.length,
                              selected: _stockFilter == 'IN',
                              onTap: () => setState(() {
                                _stockFilter = 'IN';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FilterStat(
                              title: 'Stok habis',
                              value: outStock.length,
                              selected: _stockFilter == 'OUT',
                              onTap: () => setState(() {
                                _stockFilter = 'OUT';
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
                            _stockFilter = 'ALL';
                            _page = 1;
                          }),
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset Filter'),
                        ),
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
                          padding: EdgeInsets.all(10),
                          child: Text('Keranjang kosong.'),
                        ),
                      )
                    : SliverList.separated(
                        itemBuilder: (context, index) {
                          final item = paged[index];
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: AppNetworkImage(
                                imageUrl: item.barang?.fotoUrl,
                                height: 56,
                                width: 56,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(item.barang?.namaBarang ?? '-'),
                              subtitle: Text(
                                'Jumlah: ${item.jumlah} • Stok: ${item.barang?.stock.stock ?? 0}',
                              ),
                              trailing: IconButton(
                                onPressed: () => provider.deleteItem(item.id),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: PaginationControls(
                    currentPage: currentPage,
                    totalPages: totalPages,
                    onPageChanged: (value) => setState(() => _page = value),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Form Permohonan',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _unitController,
                              decoration: const InputDecoration(
                                labelText: 'Unit Kerja',
                                prefixIcon: Icon(Icons.apartment_outlined),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Unit kerja wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Nama Kegiatan',
                                prefixIcon: Icon(Icons.event_note_outlined),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Nama kegiatan wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _dateController,
                              readOnly: true,
                              onTap: _pickDate,
                              decoration: const InputDecoration(
                                labelText: 'Tanggal',
                                prefixIcon: Icon(Icons.date_range_outlined),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Tanggal wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _startController,
                                    readOnly: true,
                                    onTap: () => _pickTime(_startController),
                                    decoration: const InputDecoration(
                                      labelText: 'Mulai',
                                      prefixIcon: Icon(Icons.schedule_outlined),
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? 'Jam mulai wajib diisi'
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _endController,
                                    readOnly: true,
                                    onTap: () => _pickTime(_endController),
                                    decoration: const InputDecoration(
                                      labelText: 'Selesai',
                                      prefixIcon: Icon(Icons.schedule_outlined),
                                    ),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? 'Jam selesai wajib diisi'
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Nomor HP',
                                prefixIcon: Icon(Icons.call_outlined),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Nomor HP wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed:
                                    provider.submitting ||
                                        provider.items.isEmpty
                                    ? null
                                    : () async {
                                        final trackingProvider = context
                                            .read<TrackingProvider>();
                                        final navigationProvider = context
                                            .read<NavigationProvider>();
                                        final messenger =
                                            ScaffoldMessenger.maybeOf(context);
                                        if (!_formKey.currentState!
                                            .validate()) {
                                          return;
                                        }
                                        final success = await provider
                                            .submitPermohonan(
                                              unitKerja: _unitController.text
                                                  .trim(),
                                              namaKegiatan: _nameController.text
                                                  .trim(),
                                              hariAtauTanggal: _dateController
                                                  .text
                                                  .trim(),
                                              waktuMulai: _normalizeTime(
                                                _startController.text.trim(),
                                              ),
                                              waktuSelesai: _normalizeTime(
                                                _endController.text.trim(),
                                              ),
                                              phone: _phoneController.text
                                                  .trim(),
                                            );
                                        if (!context.mounted) {
                                          return;
                                        }
                                        messenger?.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              success
                                                  ? 'Permohonan berhasil dikirim'
                                                  : provider.errorMessage ??
                                                        'Gagal mengirim permohonan',
                                            ),
                                          ),
                                        );
                                        if (success) {
                                          await trackingProvider.loadTracking(
                                            force: true,
                                          );
                                          navigationProvider.setIndex(2);
                                        }
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  child: provider.submitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                          ),
                                        )
                                      : const Text('Kirim Permohonan'),
                                ),
                              ),
                            ),
                          ],
                        ),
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
