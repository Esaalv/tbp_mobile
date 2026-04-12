class AppConfig {
  static String get apiBaseUrl => _normalizeApiBaseUrl(
    const String.fromEnvironment(
      'TPB_API_BASE_URL',
      defaultValue: 'https://7354-103-149-71-10.ngrok-free.app/api/v1',
    ),
  );

  static const String deviceName = String.fromEnvironment(
    'TPB_DEVICE_NAME',
    defaultValue: 'flutter-mobile',
  );

  static const Duration pollingInterval = Duration(seconds: 15);

  static String get webBaseUrl {
    final api = Uri.tryParse(apiBaseUrl);
    if (api == null || api.host.isEmpty) {
      return apiBaseUrl;
    }
    return '${api.scheme}://${api.authority}';
  }

  static String? resolveAssetUrl(String? raw) {
    if (raw == null) {
      return null;
    }

    final value = raw.trim();
    if (value.isEmpty) {
      return null;
    }

    final parsed = Uri.tryParse(value);
    final apiUri = Uri.tryParse(apiBaseUrl);
    if (apiUri == null) {
      return value;
    }

    if (parsed != null && parsed.hasScheme) {
      final host = parsed.host.toLowerCase();
      final shouldRewriteHost =
          host == 'localhost' ||
          host == '127.0.0.1' ||
          host == '0.0.0.0' ||
          host.endsWith('.test') ||
          host.endsWith('.local') ||
          host.contains('laragon');

      if (!shouldRewriteHost) {
        return value;
      }

      return parsed
          .replace(scheme: apiUri.scheme, host: apiUri.host, port: apiUri.port)
          .toString();
    }

    final normalizedPath = value.startsWith('/') ? value : '/$value';
    return '${apiUri.scheme}://${apiUri.authority}$normalizedPath';
  }

  static String _normalizeApiBaseUrl(String raw) {
    final normalized = raw.trim().replaceAll(RegExp(r'/+$'), '');

    if (normalized.isEmpty) {
      return 'https://7354-103-149-71-10.ngrok-free.app/api/v1';
    }
    if (normalized.endsWith('/api/v1')) {
      return normalized;
    }
    if (normalized.endsWith('/api')) {
      return '$normalized/v1';
    }
    return '$normalized/api/v1';
  }
}
