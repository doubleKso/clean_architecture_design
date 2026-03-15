import 'package:talker/talker.dart';

/// App-level logger wrapper around Talker.
///
/// Supports prefixing messages and toggling output via [enabled].
class AppLogger {
  AppLogger({Talker? talker, String? prefix, bool enabled = true})
    : _talker = talker ?? Talker(),
      _prefix = prefix,
      _enabled = enabled;

  final Talker _talker;
  final String? _prefix;
  final bool _enabled;

  /// Access to the underlying Talker instance for advanced usage.
  Talker get talker => _talker;

  /// Log a debug-level message.
  void debug(String message) {
    if (!_enabled) {
      return;
    }

    _talker.debug(_withPrefix(message));
  }

  /// Log an info-level message.
  void info(String message) {
    if (!_enabled) {
      return;
    }

    _talker.info(_withPrefix(message));
  }

  /// Log a warning-level message.
  void warning(String message) {
    if (!_enabled) {
      return;
    }

    _talker.warning(_withPrefix(message));
  }

  /// Log an error with optional [error] and [stackTrace].
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) {
      return;
    }

    _talker.error(_withPrefix(message), error, stackTrace);
  }

  /// Log a critical error with optional [error] and [stackTrace].
  void critical(String message, {Object? error, StackTrace? stackTrace}) {
    if (!_enabled) {
      return;
    }

    _talker.critical(_withPrefix(message), error, stackTrace);
  }

  /// Add the configured prefix to a message.
  String _withPrefix(String message) {
    if (_prefix == null || _prefix.isEmpty) {
      return message;
    }

    return '$_prefix $message';
  }
}
