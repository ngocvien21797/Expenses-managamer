import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_response.dart';
import '../models/paged.dart';
import '../models/transaction.dart';
import 'transaction_api.dart';

class TransactionRepo {
  final _api = TransactionApi();

  Future<Paged<TransactionItem>> list({int page = 0, int size = 20}) async {
    try {
      final raw = await _api.list(page: page, size: size);
      final resp = ApiResponse.fromJson(raw, (d) => d as Map<String, dynamic>);
      if (!resp.success) throw AppException(resp.message);

      return Paged.fromJson(
        resp.data!,
        (x) => TransactionItem.fromJson(Map<String, dynamic>.from(x as Map)),
      );
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<void> create({
    required int categoryId,
    required String type,
    required double amount,
    String? note,
    required DateTime occurredAt,
  }) async {
    try {
      final raw = await _api.create({
        "category": {"id": categoryId},
        "type": type,
        "amount": amount,
        "note": note,
        "occurredAt": occurredAt.toIso8601String(),
      });

      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  // ✅ update
  Future<void> update({
    required int id,
    required int categoryId,
    required String type,
    required double amount,
    String? note,
    required DateTime occurredAt,
  }) async {
    try {
      final raw = await _api.update(id, {
        "category": {"id": categoryId},
        "type": type,
        "amount": amount,
        "note": note,
        "occurredAt": occurredAt.toIso8601String(),
      });

      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  // ✅ delete
  Future<void> delete(int id) async {
    try {
      final raw = await _api.delete(id);
      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }
}
