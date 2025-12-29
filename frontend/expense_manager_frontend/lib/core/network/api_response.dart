class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final String? timestamp;

  ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.timestamp,
  });

  static ApiResponse<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Object? raw) parseData,
  ) {
    return ApiResponse<T>(
      success: json["success"] == true,
      message: (json["message"] ?? "").toString(),
      data: parseData(json["data"]),
      timestamp: json["timestamp"]?.toString(),
    );
  }
}
