import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  AppException(this.message);

  static AppException fromDio(Object e) {
    if (e is DioException) {
      final status = e.response?.statusCode;
      final data = e.response?.data;

      // backend của m trả {success,message,data:{message:...}}
      if (data is Map<String, dynamic>) {
        final msg = data["message"]?.toString();
        final inner = (data["data"] is Map)
            ? (data["data"]["message"]?.toString())
            : null;
        if (inner != null && inner.isNotEmpty) return AppException(inner);
        if (msg != null && msg.isNotEmpty) return AppException(msg);
      }

      return AppException("HTTP $status: ${e.message}");
    }
    return AppException(e.toString());
  }

  @override
  String toString() => message;
}
