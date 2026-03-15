/// Abstraction over secure key-value storage implementations.
///
/// Used for secrets such as access tokens or refresh tokens.
abstract class SecureStorageService {
  /// Write a value under the given [key].
  Future<void> write({required String key, required String value});

  /// Read a value by [key], or null if not present.
  Future<String?> read({required String key});

  /// Delete a single value by [key].
  Future<void> delete({required String key});

  /// Delete all stored values for this storage.
  Future<void> deleteAll();
}
