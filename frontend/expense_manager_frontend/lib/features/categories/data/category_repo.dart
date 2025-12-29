import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_response.dart';
import '../models/category.dart';
import 'category_api.dart';

class CategoryRepo {
  final _api = CategoryApi();

  Future<List<Category>> list({String? type}) async {
    try {
      final raw = await _api.list(type: type);
      final resp = ApiResponse.fromJson(raw, (d) => d as List<dynamic>);
      if (!resp.success) throw AppException(resp.message);

      final list = (resp.data ?? <dynamic>[]) as List<dynamic>;
      return list
          .map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<Category> create(Category c) async {
    try {
      final raw = await _api.create(c.toCreateJson());
      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
      return Category.fromJson(Map<String, dynamic>.from(resp.data as Map));
    } catch (e) {
      throw AppException.fromDio(e);
    }
  }

  Future<Category> update(int id, Category c) async {
    try {
      final raw = await _api.update(id, c.toUpdateJson());
      final resp = ApiResponse.fromJson(raw, (d) => d);
      if (!resp.success) throw AppException(resp.message);
      return Category.fromJson(Map<String, dynamic>.from(resp.data as Map));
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
