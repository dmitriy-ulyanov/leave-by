import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/logging/log_providers.dart';
import '../../../core/logging/logging_client.dart';
import '../../auth/application/auth_notifier.dart';
import 'local_saved_trip_repository.dart';
import 'remote_saved_trip_repository.dart';
import 'saved_trip_repository.dart';

final savedTripRepositoryProvider = Provider<SavedTripRepository>((ref) {
  if (storageMode == 'local') return LocalSavedTripRepository();
  final client = LoggingClient(http.Client(), ref.read(appLoggerProvider));
  ref.onDispose(client.close);
  return RemoteSavedTripRepository(
    client: client,
    baseUrl: apiBaseUrl,
    tokenProvider: () => ref.read(authProvider).value?.token,
    onUnauthorized: () {
      ref.read(authProvider.notifier).signOut();
    },
  );
});
