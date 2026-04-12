import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tpb_mobile/core/networking/api_client.dart';
import 'package:tpb_mobile/core/storage/session_storage.dart';
import 'package:tpb_mobile/features/auth/presentation/auth_provider.dart';
import 'package:tpb_mobile/features/auth/presentation/login_screen.dart';
import 'package:tpb_mobile/features/navigation/presentation/navigation_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login screen smoke renders core fields', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = SessionStorage();
    await storage.init();

    final client = ApiClient(sessionStorage: storage);
    final authProvider = AuthProvider(
      apiClient: client,
      sessionStorage: storage,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('TPB Mobile Ormawa'), findsOneWidget);
    expect(find.text('Nama atau NIM'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  test('navigation provider tab switching smoke', () {
    final provider = NavigationProvider();

    expect(provider.index, 0);

    provider.setIndex(1);
    expect(provider.index, 1);

    provider.setIndex(3);
    expect(provider.index, 3);
  });
}
