import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/logging/log_providers.dart';
import '../../../core/logging/logging_client.dart';
import 'auth_repository.dart';
import 'remote_auth_repository.dart';
import 'session_store.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SharedPrefsSessionStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = LoggingClient(http.Client(), ref.read(appLoggerProvider));
  ref.onDispose(client.close);
  return RemoteAuthRepository(client: client, baseUrl: apiBaseUrl);
});
