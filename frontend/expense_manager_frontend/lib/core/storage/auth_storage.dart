import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _s = FlutterSecureStorage();
  static const _kToken = "jwt_token";

  static Future<void> saveToken(String token) =>
      _s.write(key: _kToken, value: token);

  static Future<String?> getToken() => _s.read(key: _kToken);

  static Future<void> clear() => _s.delete(key: _kToken);
}
