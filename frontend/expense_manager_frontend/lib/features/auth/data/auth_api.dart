import '../../../core/network/dio_client.dart';

class AuthApi {
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await DioClient.dio.post(
      "/api/v1/auth/login",
      data: {"email": email, "password": password},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) async {
    final res = await DioClient.dio.post(
      "/api/v1/auth/register",
      data: {"email": email, "password": password, "name": name},
    );
    return Map<String, dynamic>.from(res.data);
  }
}
