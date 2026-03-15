import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_storage_service.dart';

/// Secure storage service backed by `flutter_secure_storage`.
///
/// Provides encrypted key-value persistence on supported platforms.
class FlutterSecureStorageService implements SecureStorageService {
  FlutterSecureStorageService({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;

  /// Delete the value for [key].
  @override
  Future<void> delete({required String key}) {
    return _secureStorage.delete(key: key);
  }

  /// Delete all values stored by this service.
  @override
  Future<void> deleteAll() {
    return _secureStorage.deleteAll();
  }

  /// Read the value for [key].
  @override
  Future<String?> read({required String key}) {
    return _secureStorage.read(key: key);
  }

  /// Persist [value] under [key].
  @override
  Future<void> write({required String key, required String value}) {
    return _secureStorage.write(key: key, value: value);
  }
}
