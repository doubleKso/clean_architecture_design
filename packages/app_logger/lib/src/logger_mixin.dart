import 'app_logger_service.dart';
import 'log_context.dart';
import 'scoped_logger.dart';

/// Mixin that exposes a [ScopedLogger] derived from [LogContext].
///
/// Implementers provide [logger] and [logContext].
mixin LoggerMixin {
  AppLogger get logger;
  LogContext get logContext;

  /// Scoped logger using the current [logContext].
  ScopedLogger get log => logger.scoped(logContext);
}
