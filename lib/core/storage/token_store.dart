import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _clave = 'api_token';
  final FlutterSecureStorage _storage;

  Future<String?> read() => _storage.read(key: _clave);

  Future<void> write(String token) => _storage.write(key: _clave, value: token);

  Future<void> clear() => _storage.delete(key: _clave);
}
