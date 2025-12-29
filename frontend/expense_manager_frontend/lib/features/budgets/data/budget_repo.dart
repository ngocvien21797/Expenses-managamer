import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_response.dart';
import '../models/budget_item.dart';
import 'budget_api.dart';

class BudgetRepo {
  final _api = BudgetApi();

  Future<List<BudgetItem>> list({required String month}) async {
    try {
      final raw = await _api.list(month: month);

      final resp = ApiResponse.fromJson(raw, (d) => d as List<dynamic>);
      if (!resp.success) throw AppException(resp.message);

      final list = (resp.data ?? <dynamic>[]) as List<dynamic>;
      return list
          .map((e) => BudgetItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<void> create({
    required String monthStart, // YYYY-MM-01
    required String period, // MONTH
    required double amount,
    int? categoryId,
    bool isActive = true,
  }) async {
    try {
      final body = {
        "period": period,
        "monthStart": monthStart,
        "amount": amount,
        "isActive": isActive,
        if (categoryId != null) "category": {"id": categoryId},
      };

      final raw = await _api.create(body);
      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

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
