import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../catalog/presentation/barang_screen.dart';
import '../../catalog/presentation/catalog_provider.dart';
import '../../catalog/presentation/home_screen.dart';
import '../../navigation/presentation/navigation_provider.dart';
import '../../returns/presentation/returns_screen.dart';
import '../../returns/presentation/returns_provider.dart';
import '../../tracking/presentation/tracking_screen.dart';
import '../../tracking/presentation/tracking_provider.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _syncActiveTab();
      _refreshTimer = Timer.periodic(AppConfig.pollingInterval, (_) {
        if (!mounted) {
          return;
        }
        _syncActiveTab();
      });
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncActiveTab() async {
    final navIndex = context.read<NavigationProvider>().index;

    switch (navIndex) {
      case 0:
      case 2:
        await context.read<TrackingProvider>().syncStatus();
        break;
      case 1:
        await context.read<CatalogProvider>().loadItems(force: true);
        break;
      case 3:
        await context.read<CartProvider>().loadCart(force: true);
        break;
      case 4:
        await context.read<ReturnsProvider>().loadReturns(force: true);
        break;
      default:
        break;
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();

    final pages = const [
      HomeScreen(),
      BarangScreen(),
      TrackingScreen(),
      CartScreen(),
      ReturnsScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: navigation.index, children: pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigation.index,
        onTap: context.read<NavigationProvider>().setIndex,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2_rounded),
            label: 'Barang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month_rounded),
            label: 'Tracking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart_rounded),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_return_outlined),
            activeIcon: Icon(Icons.assignment_return_rounded),
            label: 'Pengembalian',
          ),
        ],
      ),
    );
  }
}
