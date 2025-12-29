import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';

class CategoryApi {
  final _dio = DioClient.dio;

  Future<dynamic> list({String? type}) async {
    final res = await _dio.get(
      "/api/v1/categories",
      queryParameters: {if (type != null) "type": type},
    );
    return res.data;
  }

  Future<dynamic> create(Map<String, dynamic> body) async {
    final res = await _dio.post("/api/v1/categories", data: body);
    return res.data;
  }

  Future<dynamic> update(int id, Map<String, dynamic> body) async {
    final res = await _dio.put("/api/v1/categories/$id", data: body);
    return res.data;
  }

  Future<dynamic> delete(int id) async {
    final res = await _dio.delete("/api/v1/categories/$id");
    return res.data;
  }
}
