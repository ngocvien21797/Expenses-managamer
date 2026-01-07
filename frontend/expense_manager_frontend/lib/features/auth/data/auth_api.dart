import '../../../core/network/dio_client.dart';

class AuthApi {
  /// Login: POST /api/v1/auth/login
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await DioClient.dio.post(
      "/api/v1/auth/login",
      data: {"email": email, "password": password},
    );

    return Map<String, dynamic>.from(res.data as Map);
  }

  /// Register (param rời): POST /api/v1/auth/register
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) async {
    final res = await DioClient.dio.post(
      "/api/v1/auth/register",
      data: {"email": email, "password": password, "name": name},
    );

    return Map<String, dynamic>.from(res.data as Map);
  }

  /// Register (body Map): POST /api/v1/auth/register
  /// Dùng khi m muốn truyền nguyên cục data dạng Map cho tiện.
  Future<dynamic> registerBody(Map<String, dynamic> body) async {
    final res = await DioClient.dio.post("/api/v1/auth/register", data: body);
    return res.data;
  }
}
