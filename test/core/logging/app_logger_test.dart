import 'package:flutter_test/flutter_test.dart';
import 'package:leave_by/core/logging/app_logger.dart';

AppLogger makeLogger({int capacity = 300}) {
  var tick = 0;
  return AppLogger(
    capacity: capacity,
    echo: false,
    clock: () => DateTime(2026, 11, 18, 9, 0, tick++),
  );
}

void main() {
  test('menyimpan entri berurutan beserta levelnya', () {
    final logger = makeLogger();
    logger.info('satu');
    logger.warning('dua');
    logger.error('tiga');

    expect(logger.entries.map((e) => e.message), ['satu', 'dua', 'tiga']);
    expect(logger.entries.map((e) => e.level), [LogLevel.info, LogLevel.warning, LogLevel.error]);
  });

  test('melebihi kapasitas membuang entri terlama', () {
    final logger = makeLogger(capacity: 3);
    for (var i = 1; i <= 5; i++) {
      logger.info('pesan $i');
    }
    expect(logger.entries.map((e) => e.message), ['pesan 3', 'pesan 4', 'pesan 5']);
  });

  test('clear mengosongkan log', () {
    final logger = makeLogger()..info('a');
    logger.clear();
    expect(logger.entries, isEmpty);
  });

  test('kata sandi dan token disamarkan', () {
    final logger = makeLogger();
    logger.info('Authorization: Bearer abc.def-123_xyz');
    logger.warning('Masuk gagal password=rahasia123 token: eyJhbGci');

    final text = logger.export();
    expect(text, isNot(contains('abc.def-123_xyz')));
    expect(text, isNot(contains('rahasia123')));
    expect(text, isNot(contains('eyJhbGci')));
    expect(text, contains('Bearer ***'));
    expect(text, contains('password=***'));
  });

  test('kesalahan dan jejak tumpukan masuk ke detail', () {
    final logger = makeLogger();
    logger.error('Gagal', error: StateError('rusak'), stackTrace: StackTrace.fromString('baris1\nbaris2\nbaris3\nbaris4'));

    final entry = logger.entries.single;
    expect(entry.detail, contains('rusak'));
    expect(entry.detail, contains('baris1'));
    expect(entry.detail, isNot(contains('baris4')));
  });

  test('export memuat satu baris per entri dengan waktu dan level', () {
    final logger = makeLogger()
      ..info('mulai')
      ..error('gagal');
    final lines = logger.export().split('\n');

    expect(lines, hasLength(2));
    expect(lines.first, contains('INFO mulai'));
    expect(lines.last, contains('ERROR gagal'));
    expect(lines.first, startsWith('2026-11-18T09:00:00'));
  });

  test('daftar entri tidak bisa diubah dari luar', () {
    final logger = makeLogger()..info('a');
    expect(() => logger.entries.add(logger.entries.first), throwsUnsupportedError);
  });
}
