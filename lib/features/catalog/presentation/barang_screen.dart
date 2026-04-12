import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/page_header_card.dart';
import '../../../core/widgets/pagination_controls.dart';
import '../../../models/barang_item.dart';
import 'barang_detail_screen.dart';
import 'catalog_provider.dart';

class BarangScreen extends StatefulWidget {
  const BarangScreen({super.key});

  @override
  State<BarangScreen> createState() => _BarangScreenState();
}

class _BarangScreenState extends State<BarangScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  int _page = 1;
  String _availabilityFilter = 'ALL';
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().loadItems(force: true);
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) {
        return;
      }

      final keyword = value.trim();
      await context.read<CatalogProvider>().loadItems(
        search: keyword.length >= 2 ? keyword : '',
        force: true,
      );

      if (mounted) {
        setState(() => _page = 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CatalogProvider>(
      builder: (context, provider, _) {
        final all = provider.items;
        final available = all.where((e) => e.isAvailable).toList();
        final unavailable = all.where((e) => !e.isAvailable).toList();
        final list = _availabilityFilter == 'AVAILABLE'
            ? available
            : _availabilityFilter == 'UNAVAILABLE'
            ? unavailable
            : all;

        final totalPages = math.max(1, (list.length / _pageSize).ceil());
        final currentPage = _page > totalPages ? totalPages : _page;
        final start = (currentPage - 1) * _pageSize;
        final end = math.min(start + _pageSize, list.length);
        final paged = list.isEmpty ? <BarangItem>[] : list.sublist(start, end);

        return RefreshIndicator(
          onRefresh: () => provider.loadItems(
            search: _searchController.text.trim(),
            force: true,
          ),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: PageHeaderCard(
                  title: 'Daftar Barang',
                  subtitle:
                      'Cari, filter, dan buka detail barang untuk ditambahkan ke keranjang.',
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
                              title: 'Tersedia',
                              value: available.length,
                              selected: _availabilityFilter == 'AVAILABLE',
                              onTap: () => setState(() {
                                _availabilityFilter = 'AVAILABLE';
                                _page = 1;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FilterStat(
                              title: 'Tidak tersedia',
                              value: unavailable.length,
                              selected: _availabilityFilter == 'UNAVAILABLE',
                              onTap: () => setState(() {
                                _availabilityFilter = 'UNAVAILABLE';
                                _page = 1;
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: _onSearchChanged,
                        onSubmitted: (value) async {
                          await provider.loadItems(
                            search: value.trim(),
                            force: true,
                          );
                          if (mounted) {
                            setState(() => _page = 1);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari nama barang',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: IconButton(
                            onPressed: () async {
                              await provider.loadItems(
                                search: _searchController.text.trim(),
                                force: true,
                              );
                              if (mounted) {
                                setState(() => _page = 1);
                              }
                            },
                            icon: const Icon(Icons.arrow_forward_rounded),
                          ),
                        ),
                      ),
                      if (provider.loading)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _availabilityFilter = 'ALL';
                              _page = 1;
                            });
                          },
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset Filter'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: provider.loading && provider.items.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      )
                    : paged.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Tidak ada data barang.'),
                        ),
                      )
                    : SliverList.separated(
                        itemBuilder: (context, index) {
                          final item = paged[index];
                          return Card(
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BarangDetailScreen(barangId: item.id),
                                  ),
                                );
                              },
                              contentPadding: const EdgeInsets.all(12),
                              leading: AppNetworkImage(
                                imageUrl: item.fotoUrl,
                                height: 56,
                                width: 56,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(
                                item.namaBarang,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${item.kategori.name} • Stok ${item.stock.stock}',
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
