import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/networking/api_client.dart';
import 'core/storage/session_storage.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/cart/presentation/cart_provider.dart';
import 'features/catalog/presentation/catalog_provider.dart';
import 'features/navigation/presentation/navigation_provider.dart';
import 'features/returns/presentation/returns_provider.dart';
import 'features/tracking/presentation/tracking_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  final sessionStorage = SessionStorage();
  await sessionStorage.init();

  final apiClient = ApiClient(sessionStorage: sessionStorage);

  final authProvider = AuthProvider(
    apiClient: apiClient,
    sessionStorage: sessionStorage,
  );

  await authProvider.bootstrap();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CatalogProvider>(
          create: (_) => CatalogProvider(apiClient: apiClient),
          update: (_, auth, provider) => provider!..bindAuth(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(apiClient: apiClient),
          update: (_, auth, provider) => provider!..bindAuth(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, TrackingProvider>(
          create: (_) => TrackingProvider(apiClient: apiClient),
          update: (_, auth, provider) => provider!..bindAuth(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ReturnsProvider>(
          create: (_) => ReturnsProvider(apiClient: apiClient),
          update: (_, auth, provider) => provider!..bindAuth(auth),
        ),
      ],
      child: const TPBApp(),
    ),
  );
}
