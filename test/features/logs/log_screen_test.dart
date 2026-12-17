import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leave_by/core/logging/app_logger.dart';
import 'package:leave_by/core/logging/log_providers.dart';
import 'package:leave_by/features/logs/presentation/log_screen.dart';
import 'package:leave_by/shared/widgets/empty_view.dart';

import '../../helpers/pump_app.dart';

Future<AppLogger> openLogScreen(WidgetTester tester, {bool withEntries = true}) async {
  final logger = AppLogger(echo: false);
  if (withEntries) {
    logger.info('Aplikasi dimulai');
    logger.warning('GET /api/trips -> 401 (12 ms)');
    logger.error('Pencarian rute gagal');
  }
  await pumpApp(
    tester,
    home: const LogScreen(),
    extraOverrides: [appLoggerProvider.overrideWithValue(logger)],
  );
  await tester.pumpAndSettle();
  return logger;
}

void main() {
  testWidgets('log terbaru tampil paling atas', (tester) async {
    await openLogScreen(tester);

    final first = tester.getTopLeft(find.textContaining('Pencarian rute gagal')).dy;
    final last = tester.getTopLeft(find.textContaining('Aplikasi dimulai')).dy;
    expect(first, lessThan(last));
    expect(find.textContaining('GET /api/trips -> 401'), findsOneWidget);
  });

  testWidgets('tanpa log: tampil keadaan kosong dan tombol salin nonaktif', (tester) async {
    await openLogScreen(tester, withEntries: false);

    expect(find.byType(EmptyView), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('copyLogsButton'))).onPressed, isNull);
    expect(tester.widget<IconButton>(find.byKey(const Key('clearLogsButton'))).onPressed, isNull);
  });

  testWidgets('hapus log mengosongkan daftar', (tester) async {
    final logger = await openLogScreen(tester);

    await tester.tap(find.byKey(const Key('clearLogsButton')));
    await tester.pumpAndSettle();

    expect(logger.entries, isEmpty);
    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('segarkan menampilkan log yang baru masuk', (tester) async {
    final logger = await openLogScreen(tester);
    logger.error('Kejadian baru');

    await tester.tap(find.byKey(const Key('refreshLogsButton')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Kejadian baru'), findsOneWidget);
  });

  testWidgets('salin menaruh semua log ke papan klip dan memberi umpan balik', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
    await openLogScreen(tester);

    await tester.tap(find.byKey(const Key('copyLogsButton')));
    await tester.pumpAndSettle();

    expect(copied, contains('Aplikasi dimulai'));
    expect(copied, contains('Pencarian rute gagal'));
    expect(find.text('Log disalin ke papan klip.'), findsOneWidget);
  });
}
