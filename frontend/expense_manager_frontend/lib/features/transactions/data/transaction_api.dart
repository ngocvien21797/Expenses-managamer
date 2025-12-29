import '../../../core/network/dio_client.dart';

class TransactionApi {
  Future<Map<String, dynamic>> list({int page = 0, int size = 20}) async {
    final res = await DioClient.dio.get(
      "/api/v1/transactions",
      queryParameters: {"page": page, "size": size},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await DioClient.dio.post("/api/v1/transactions", data: body);
    return Map<String, dynamic>.from(res.data);
  }

  // ✅ update
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> body) async {
    final res = await DioClient.dio.put("/api/v1/transactions/$id", data: body);
    return Map<String, dynamic>.from(res.data);
  }

  // ✅ delete
  Future<Map<String, dynamic>> delete(int id) async {
    final res = await DioClient.dio.delete("/api/v1/transactions/$id");
    return Map<String, dynamic>.from(res.data);
  }
}
