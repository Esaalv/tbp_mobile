import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_badge.dart';
import '../../cart/presentation/cart_provider.dart';
import 'catalog_provider.dart';

class BarangDetailScreen extends StatefulWidget {
  const BarangDetailScreen({super.key, required this.barangId});

  final int barangId;

  @override
  State<BarangDetailScreen> createState() => _BarangDetailScreenState();
}

class _BarangDetailScreenState extends State<BarangDetailScreen> {
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().loadDetail(widget.barangId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<CatalogProvider>(
          builder: (context, provider, _) {
            final barang = provider.selected;
            if (barang == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final maxStock = barang.stock.stock;
            if (_quantity > maxStock && maxStock > 0) {
              _quantity = maxStock;
            }
            if (_quantity < 1) {
              _quantity = 1;
            }

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 320,
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      padding: const EdgeInsets.fromLTRB(20, 92, 20, 20),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFF8FBFF), Color(0xFFEAF2FF)],
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          color: Colors.white,
                          child: barang.fotoUrl != null
                              ? Image.network(
                                  barang.fotoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Center(
                                        child: Icon(
                                          Icons.inventory_2_outlined,
                                          size: 72,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.inventory_2_outlined,
                                    size: 72,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          barang.namaBarang,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0F172A),
                              ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            AppBadge(label: barang.kategori.name),
                            AppBadge(
                              label: barang.satuan.name,
                              backgroundColor: const Color(0xFFF8FAFC),
                              foregroundColor: const Color(0xFF334155),
                            ),
                            AppBadge(
                              label: barang.isAvailable
                                  ? 'Sisa ${barang.stock.stock}'
                                  : 'Stok habis',
                              backgroundColor: barang.isAvailable
                                  ? const Color(0xFFEFF6FF)
                                  : const Color(0xFFFFF1F2),
                              foregroundColor: barang.isAvailable
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFFBE123C),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Informasi Barang',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 14),
                                _InfoRow(
                                  label: 'Kategori',
                                  value: barang.kategori.name,
                                ),
                                _InfoRow(
                                  label: 'Satuan',
                                  value: barang.satuan.name,
                                ),
                                _InfoRow(
                                  label: 'Stok',
                                  value: barang.stock.stock.toString(),
                                ),
                                _InfoRow(
                                  label: 'Status',
                                  value: barang.stock.statusBarang,
                                ),
                                _InfoRow(
                                  label: 'Diperbarui',
                                  value: formatDateTime(barang.updatedAt),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Jumlah Pinjam',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _QuantityButton(
                                      icon: Icons.remove_rounded,
                                      enabled:
                                          _quantity > 1 && barang.isAvailable,
                                      onTap: () =>
                                          setState(() => _quantity -= 1),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        child: Text(
                                          _quantity.toString(),
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w900,
                                              ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    _QuantityButton(
                                      icon: Icons.add_rounded,
                                      enabled:
                                          barang.isAvailable &&
                                          _quantity < maxStock,
                                      onTap: () =>
                                          setState(() => _quantity += 1),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  barang.isAvailable
                                      ? 'Maksimal sesuai stok tersedia. Barang akan langsung masuk ke keranjang.'
                                      : 'Barang sedang habis dan tidak bisa ditambahkan ke keranjang.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: const Color(0xFF64748B),
                                      ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: Consumer<CartProvider>(
                                    builder: (context, cartProvider, _) {
                                      return FilledButton(
                                        onPressed:
                                            !barang.isAvailable ||
                                                cartProvider.submitting
                                            ? null
                                            : () async {
                                                final success = await context
                                                    .read<CartProvider>()
                                                    .addItem(
                                                      barangId: barang.id,
                                                      jumlah: _quantity,
                                                    );
                                                if (!context.mounted) {
                                                  return;
                                                }
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      success
                                                          ? 'Ditambahkan ke keranjang'
                                                          : context
                                                                    .read<
                                                                      CartProvider
                                                                    >()
                                                                    .errorMessage ??
                                                                'Gagal menambahkan item',
                                                    ),
                                                  ),
                                                );
                                              },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          child: cartProvider.submitting
                                              ? const SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                      ),
                                                )
                                              : const Text(
                                                  'Tambah ke Keranjang',
                                                ),
                                        ),
                                      );
                                    },
                                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          height: 52,
          width: 52,
          child: Icon(
            icon,
            color: enabled ? const Color(0xFF0F4C81) : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}
