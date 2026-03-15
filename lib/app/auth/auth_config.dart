/// Authentication configuration for different project types.
///
/// - [ProjectType.optionalLogin]: users can browse without login.
/// - [ProjectType.mandatoryLogin]: users must login first.
enum ProjectType { optionalLogin, mandatoryLogin }

/// Configuration for authentication behavior.
class AuthConfig {
  const AuthConfig({required this.projectType});

  /// Project type determines auth behavior.
  final ProjectType projectType;

  /// Whether login is required for the entire app.
  bool get isMandatoryLogin => projectType == ProjectType.mandatoryLogin;

  /// Whether login is optional.
  bool get isOptionalLogin => projectType == ProjectType.optionalLogin;

  /// Whether to redirect on 401 error.
  bool get shouldRedirectOn401 => isMandatoryLogin;

  /// Whether to show login widget in-place instead of redirect.
  bool get showLoginInPlace => isOptionalLogin;
}

/// Default configurations for common project types.
class AuthConfigs {
  AuthConfigs._();

  static const optionalLogin = AuthConfig(
    projectType: ProjectType.optionalLogin,
  );

  static const mandatoryLogin = AuthConfig(
    projectType: ProjectType.mandatoryLogin,
  );
}
