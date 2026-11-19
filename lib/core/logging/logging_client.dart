import 'package:http/http.dart' as http;

import 'app_logger.dart';

class LoggingClient extends http.BaseClient {
  LoggingClient(this._inner, this._logger);

  final http.Client _inner;
  final AppLogger _logger;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final label = '${request.method} ${request.url.path}';
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _inner.send(request);
      final summary = '$label -> ${response.statusCode} (${stopwatch.elapsedMilliseconds} ms)';
      if (response.statusCode >= 500) {
        _logger.error(summary);
      } else if (response.statusCode >= 400) {
        _logger.warning(summary);
      } else {
        _logger.info(summary);
      }
      return response;
    } catch (error) {
      _logger.error('$label gagal (${stopwatch.elapsedMilliseconds} ms)', error: error);
      rethrow;
    }
  }

  @override
  void close() => _inner.close();
}
