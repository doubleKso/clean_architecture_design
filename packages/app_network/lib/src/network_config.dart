/// Configuration for network clients and timeouts.
class NetworkConfig {
  const NetworkConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.sendTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  /// Base URL for all API requests.
  final String baseUrl;

  /// Timeout for establishing a connection.
  final Duration connectTimeout;

  /// Timeout for sending request data.
  final Duration sendTimeout;

  /// Timeout for receiving response data.
  final Duration receiveTimeout;
}
