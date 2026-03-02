import 'package:logger/logger.dart';

/// App-wide logger wrapper
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  /// Log debug information
  static void debug(dynamic message) {
    _logger.d(message);
  }

  /// Log info
  static void info(dynamic message) {
    _logger.i(message);
  }

  /// Log warning
  static void warning(dynamic message) {
    _logger.w(message);
  }

  /// Log error
  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log fatal/critical error
  static void fatal(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }
}
