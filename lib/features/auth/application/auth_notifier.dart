import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/log_providers.dart';
import '../data/auth_providers.dart';
import '../domain/auth_session.dart';

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthSession?>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final store = ref.read(sessionStoreProvider);
    try {
      return await store.read();
    } catch (_) {
      ref.read(appLoggerProvider).warning('Sesi tersimpan rusak dan dibersihkan');
      try {
        await store.clear();
      } catch (_) {}
      return null;
    }
  }

  Future<void> signIn(AuthSession session) async {
    await ref.read(sessionStoreProvider).write(session);
    state = AsyncData(session);
    ref.read(appLoggerProvider).info('Pengguna masuk (id=${session.userId})');
  }

  Future<void> signOut() async {
    state = const AsyncData(null);
    ref.read(appLoggerProvider).info('Pengguna keluar');
    try {
      await ref.read(sessionStoreProvider).clear();
    } catch (_) {}
  }
}
