import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter({required this.handlers});

  final Map<String, ResponseBody Function(RequestOptions options)> handlers;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final handler = handlers[path];

    if (handler != null) {
      return handler(options);
    }

    final fallback = {
      'success': false,
      'message': 'No fake handler for $path',
      'data': null,
      'server_time': DateTime.now().toIso8601String(),
    };

    return ResponseBody.fromString(
      jsonEncode(fallback),
      404,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

ResponseBody jsonResponse(dynamic body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
