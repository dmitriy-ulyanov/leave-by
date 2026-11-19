import 'package:flutter/widgets.dart';

import 'app_logger.dart';

class LoggingNavigatorObserver extends NavigatorObserver {
  LoggingNavigatorObserver(this._logger);

  final AppLogger _logger;

  String _name(Route<dynamic>? route) => route?.settings.name ?? route.runtimeType.toString();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.info('Buka layar ${_name(route)}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.info('Tutup layar ${_name(route)}');
  }
}
