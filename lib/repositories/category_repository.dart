
import '../models/category_model.dart';
import '../services/api_service.dart';

class CategoryRepository {
  Future<List<CategoryModel>> getActiveCategories() async {
    try {
      final response = await ApiService.get('/categories');

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Failed to load categories',
        );
      }

      final categoriesData = response['categories'];

      if (categoriesData is! List) {
        throw Exception('Invalid categories response');
      }

      return categoriesData.map((category) {
        return CategoryModel.fromMap(
          Map<String, dynamic>.from(category),
        );
      }).toList();

    } catch (e) {
      throw Exception('Could not load categories: $e');
    }
  }
}
