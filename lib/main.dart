import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/logging/app_logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final logger = AppLogger.instance;
  FlutterError.onError = (details) {
    logger.error('Kesalahan Flutter: ${details.exceptionAsString()}', stackTrace: details.stack);
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Kesalahan tidak tertangani', error: error, stackTrace: stackTrace);
    return true;
  };
  logger.info('Aplikasi dimulai');
  runApp(const ProviderScope(child: App()));
}
