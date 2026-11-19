import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:leave_by/core/logging/app_logger.dart';
import 'package:leave_by/core/logging/logging_client.dart';

AppLogger makeLogger() => AppLogger(echo: false);

void main() {
  test('permintaan sukses dicatat sebagai info tanpa query, header, atau badan', () async {
    final logger = makeLogger();
    final client = LoggingClient(MockClient((_) async => http.Response('{"rahasia":"isi"}', 200)), logger);

    await client.get(
      Uri.parse('http://localhost:8765/api/trips?filter=x'),
      headers: {'Authorization': 'Bearer secret123'},
    );

    final entry = logger.entries.single;
    expect(entry.level, LogLevel.info);
    expect(entry.message, startsWith('GET /api/trips -> 200'));
    final text = logger.export();
    expect(text, isNot(contains('secret123')));
    expect(text, isNot(contains('filter=x')));
    expect(text, isNot(contains('rahasia')));
  });

  test('status 4xx dicatat sebagai peringatan', () async {
    final logger = makeLogger();
    final client = LoggingClient(MockClient((_) async => http.Response('', 401)), logger);
    await client.get(Uri.parse('http://localhost:8765/api/trips'));
    expect(logger.entries.single.level, LogLevel.warning);
    expect(logger.entries.single.message, contains('-> 401'));
  });

  test('status 5xx dicatat sebagai kesalahan', () async {
    final logger = makeLogger();
    final client = LoggingClient(MockClient((_) async => http.Response('', 500)), logger);
    await client.put(Uri.parse('http://localhost:8765/api/trips/a'), body: '{}');
    expect(logger.entries.single.level, LogLevel.error);
    expect(logger.entries.single.message, startsWith('PUT /api/trips/a -> 500'));
  });

  test('kegagalan jaringan dicatat lalu dilempar ulang', () async {
    final logger = makeLogger();
    final client = LoggingClient(
      MockClient((_) async => throw const SocketException('tidak ada jaringan')),
      logger,
    );

    await expectLater(client.get(Uri.parse('http://localhost:8765/api/trips')), throwsA(isA<SocketException>()));

    final entry = logger.entries.single;
    expect(entry.level, LogLevel.error);
    expect(entry.message, startsWith('GET /api/trips gagal'));
    expect(entry.detail, contains('tidak ada jaringan'));
  });
}
