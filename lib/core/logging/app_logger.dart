import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

class LogEntry {
  const LogEntry({required this.time, required this.level, required this.message, this.detail});

  final DateTime time;
  final LogLevel level;
  final String message;
  final String? detail;

  String format() {
    final suffix = detail == null ? '' : ' | $detail';
    return '${time.toIso8601String()} ${level.name.toUpperCase()} $message$suffix';
  }
}

class AppLogger {
  AppLogger({this.capacity = 300, DateTime Function()? clock, this.echo = true}) : _clock = clock ?? DateTime.now;

  static final AppLogger instance = AppLogger();

  final int capacity;
  final bool echo;
  final DateTime Function() _clock;
  final List<LogEntry> _entries = [];

  List<LogEntry> get entries => List.unmodifiable(_entries);

  static String redact(String text) {
    return text
        .replaceAll(RegExp(r'Bearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false), 'Bearer ***')
        .replaceAllMapped(
          RegExp(r'(password|kata sandi|token)\s*[=:]\s*\S+', caseSensitive: false),
          (match) => '${match.group(1)}=***',
        );
  }

  void debug(String message) => _add(LogLevel.debug, message);

  void info(String message) => _add(LogLevel.info, message);

  void warning(String message, {Object? error}) => _add(LogLevel.warning, message, error: error);

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _add(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }

  void clear() => _entries.clear();

  String export() => _entries.map((entry) => entry.format()).join('\n');

  void _add(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) {
    final detail = _detail(error, stackTrace);
    final entry = LogEntry(
      time: _clock(),
      level: level,
      message: redact(message),
      detail: detail == null ? null : redact(detail),
    );
    _entries.add(entry);
    if (_entries.length > capacity) _entries.removeRange(0, _entries.length - capacity);
    if (echo) developer.log(entry.format(), name: 'LeaveBy', level: _developerLevel(level));
  }

  String? _detail(Object? error, StackTrace? stackTrace) {
    final parts = <String>[];
    if (error != null) parts.add(error.toString());
    if (stackTrace != null) parts.add(stackTrace.toString().split('\n').take(3).join(' / '));
    return parts.isEmpty ? null : parts.join(' | ');
  }

  int _developerLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
}
