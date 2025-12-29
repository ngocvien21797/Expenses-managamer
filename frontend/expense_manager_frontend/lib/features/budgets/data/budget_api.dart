import '../../../core/network/dio_client.dart';

class BudgetApi {
  Future<Map<String, dynamic>> list({required String month}) async {
    final res = await DioClient.dio.get(
      "/api/v1/budgets",
      queryParameters: {"month": month},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await DioClient.dio.post("/api/v1/budgets", data: body);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> delete(int id) async {
    final res = await DioClient.dio.delete("/api/v1/budgets/$id");
    return Map<String, dynamic>.from(res.data);
  }
}
