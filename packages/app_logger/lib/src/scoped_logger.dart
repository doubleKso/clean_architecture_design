import 'app_logger_service.dart';
import 'log_context.dart';

/// Logger that prefixes messages with a [LogContext] label.
class ScopedLogger {
  const ScopedLogger(this._logger, this._context);

  final AppLogger _logger;
  final LogContext _context;

  /// Log a debug-level message scoped by [LogContext].
  void debug(String message) {
    _logger.debug(_context.format(message));
  }

  /// Log an info-level message scoped by [LogContext].
  void info(String message) {
    _logger.info(_context.format(message));
  }

  /// Log a warning-level message scoped by [LogContext].
  void warning(String message) {
    _logger.warning(_context.format(message));
  }

  /// Log an error-level message scoped by [LogContext].
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.error(
      _context.format(message),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a critical error scoped by [LogContext].
  void critical(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.critical(
      _context.format(message),
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Convenience extension to create scoped loggers.
extension AppLoggerScopeX on AppLogger {
  /// Create a [ScopedLogger] for the provided [LogContext].
  ScopedLogger scoped(LogContext context) {
    return ScopedLogger(this, context);
  }
}
