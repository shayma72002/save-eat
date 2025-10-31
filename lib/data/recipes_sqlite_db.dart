import 'package:sqflite/sqflite.dart';
import 'recipe_model.dart';

class RecipesSqliteDb {
  static late Database _database;

  static String dbPath = 'recipes.db';
  static String tableName = 'recipes';
  static String columnId = 'id';
  static String columnTitle = 'title';
  static String columnIngredients = 'ingredients';
  static String columnInstructions = 'instructions';
  static String columnDate = 'date';

  static Future<void> init() async {
    _database = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) {
        print('onCreate DB called');
        db.execute(
          'CREATE TABLE $tableName ($columnId INTEGER PRIMARY KEY, $columnTitle TEXT, $columnIngredients TEXT, $columnInstructions TEXT, $columnDate TEXT,image TEXT)',
        );
      },
    );
  }

  static Future<int> insertRecipe(RecipeModel recipe) async {
    return await _database.insert(tableName, recipe.toJson());
  }

  static Future<List<RecipeModel>> getRecipes() async {
    final result = await _database.query(tableName);
    return result.map((map) => RecipeModel.fromJson(map)).toList();
  }

  static Future<int> updateRecipe(RecipeModel recipe) async {
    return await _database.update(
      tableName,
      recipe.toJson(),
      where: '$columnId = ?',
      whereArgs: [recipe.id],
    );
  }

  static Future<int> deleteRecipe(int id) async {
    return await _database.delete(
      tableName,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }
}
