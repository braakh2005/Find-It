import '../db/database_service.dart';
import '../models/category_model.dart';

/// Handles category data access using the MySQL database.
class CategoryRepository {
  Future<List<CategoryModel>> getActiveCategories() async {
    final conn = await DatabaseService.getConnection();

    try {
      final result = await conn.execute(
        '''
        SELECT id, name, emoji, is_active
        FROM categories
        WHERE is_active = 1
        ORDER BY id ASC
        ''',
      );

      return result.rows.map((row) {
        final category = row.assoc();

        return CategoryModel.fromMap(
          Map<String, dynamic>.from(category),
        );
      }).toList();
    } finally {
      await conn.close();
    }
  }
}