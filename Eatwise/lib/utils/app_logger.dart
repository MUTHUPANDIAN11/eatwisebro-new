import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';


class AppLogger {
  static final Logger _logger = Logger(
    filter: ProductionFilter(),
    output: ConsoleOutput(),
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
    level: kDebugMode ? Level.debug : Level.info,
  );

  /// Log debug information
  static void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  /// Log informational messages
  static void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  /// Log warnings
  static void warning(dynamic message,
      [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
    _reportToCrashlytics(message, error, stackTrace, fatal: false);
  }

  /// Log errors
  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    _reportToCrashlytics(message, error, stackTrace, fatal: false);
  }

  /// Log fatal errors
  static void fatal(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
    _reportToCrashlytics(message, error, stackTrace, fatal: true);
  }

  static void _reportToCrashlytics(
    dynamic message,
    dynamic error,
    StackTrace? stackTrace, {
    required bool fatal,
  }) {
    if (kIsWeb) return; // Crashlytics not available on web
    try {
      final reason = message?.toString() ?? 'Unknown error';
      FirebaseCrashlytics.instance.recordError(
        error ?? reason,
        stackTrace ?? StackTrace.current,
        reason: reason,
        fatal: fatal,
      );
    } catch (_) {
      // Silently ignore if Crashlytics is unavailable
    }
  }
}
