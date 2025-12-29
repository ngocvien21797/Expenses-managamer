import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_response.dart';
import '../models/report_summary.dart';
import 'report_api.dart';

class ReportRepo {
  final _api = ReportApi();

  Future<ReportSummary> summary({
    required String from,
    required String to,
  }) async {
    try {
      final raw = await _api.summary(from: from, to: to);
      final resp = ApiResponse.fromJson(raw, (d) => d as Map<String, dynamic>);
      if (!resp.success) throw AppException(resp.message);

      return ReportSummary.fromJson(resp.data!);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }
}
