/// Structured context used to scope log messages.
///
/// When [feature] is provided, labels are formatted as `[feature/scope]`.
class LogContext {
  const LogContext(this.scope, {this.feature});

  final String scope;
  final String? feature;

  /// Derived label used as a prefix in log messages.
  String get label {
    if (feature == null || feature!.isEmpty) {
      return '[$scope]';
    }

    return '[$feature/$scope]';
  }

  /// Prefix a message with the formatted label.
  String format(String message) {
    return '$label $message';
  }
}
