import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_response.dart';
import '../models/user.dart';
import 'auth_api.dart';

class AuthResult {
  final String token;
  final User user;
  AuthResult({required this.token, required this.user});
}

class AuthRepo {
  final _api = AuthApi();

  Future<AuthResult> login(String email, String password) async {
    try {
      final raw = await _api.login(email, password);
      final resp = ApiResponse.fromJson(raw, (d) => d as Map<String, dynamic>);
      if (!resp.success) throw AppException(resp.message);

      final data = resp.data!;
      final token = (data["token"] ?? "").toString();
      final user = User.fromJson(Map<String, dynamic>.from(data["user"]));
      return AuthResult(token: token, user: user);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  // ✅ REGISTER
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final raw = await _api.registerBody({
        "email": email,
        "password": password,
        "name": name,
      });

      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }
}
