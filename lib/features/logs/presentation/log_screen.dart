import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/logging/log_providers.dart';
import '../../../shared/widgets/empty_view.dart';

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  Future<void> _copy(AppLogger logger) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: logger.export()));
    messenger.showSnackBar(const SnackBar(content: Text('Log disalin ke papan klip.')));
  }

  Color? _color(BuildContext context, LogLevel level) {
    final scheme = Theme.of(context).colorScheme;
    switch (level) {
      case LogLevel.error:
        return scheme.error;
      case LogLevel.warning:
        return Colors.orange.shade800;
      case LogLevel.info:
      case LogLevel.debug:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final logger = ref.watch(appLoggerProvider);
    final entries = logger.entries.reversed.toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Aplikasi'),
        actions: [
          IconButton(
            key: const Key('refreshLogsButton'),
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan log',
            onPressed: () => setState(() {}),
          ),
          IconButton(
            key: const Key('copyLogsButton'),
            icon: const Icon(Icons.copy_all_outlined),
            tooltip: 'Salin semua log',
            onPressed: entries.isEmpty ? null : () => _copy(logger),
          ),
          IconButton(
            key: const Key('clearLogsButton'),
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Hapus semua log',
            onPressed: entries.isEmpty ? null : () => setState(logger.clear),
          ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: EmptyView(message: 'Belum ada log.'))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: contentMaxWidth),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 8),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return SelectableText(
                      entry.format(),
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: _color(context, entry.level)),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
