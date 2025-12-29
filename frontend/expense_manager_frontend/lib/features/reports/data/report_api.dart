import '../../../core/network/dio_client.dart';

class ReportApi {
  Future<Map<String, dynamic>> summary({
    required String from,
    required String to,
  }) async {
    final res = await DioClient.dio.get(
      "/api/v1/reports/summary",
      queryParameters: {"from": from, "to": to},
    );
    return Map<String, dynamic>.from(res.data);
  }
}
