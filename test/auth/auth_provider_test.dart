import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tpb_mobile/core/networking/api_client.dart';
import 'package:tpb_mobile/core/storage/session_storage.dart';
import 'package:tpb_mobile/features/auth/presentation/auth_provider.dart';

import '../helpers/fake_http_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthProvider', () {
    test('login success stores token and authenticates user', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SessionStorage();
      await storage.init();

      final client = ApiClient(sessionStorage: storage);
      client.dio.httpClientAdapter = FakeHttpAdapter(
        handlers: {
          '/auth/login': (_) => jsonResponse({
            'success': true,
            'message': 'Login berhasil.',
            'data': {
              'access_token': 'token-test-123',
              'token_type': 'Bearer',
              'user': {
                'id': 10,
                'name': 'Esa',
                'nim': '1234567',
                'organisasi': 'HIMA TI',
              },
            },
            'server_time': DateTime.now().toIso8601String(),
          }),
        },
      );

      final provider = AuthProvider(apiClient: client, sessionStorage: storage);
      final success = await provider.login(
        identifier: '1234567',
        password: '@Poli1234567',
      );

      expect(success, isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.user?.name, 'Esa');
      expect(storage.token, 'token-test-123');
    });
  });
}
