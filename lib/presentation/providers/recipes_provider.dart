import 'package:flutter/material.dart';
import 'package:save_eat/data/recipe_model.dart';
import 'package:save_eat/data/recipes_sqlite_db.dart';

class RecipesProvider extends ChangeNotifier {
  List<RecipeModel> recipes = [];

  Future<void> loadRecipes() async {
    recipes = await RecipesSqliteDb.getRecipes();
    notifyListeners();
  }

  Future<void> addRecipe(RecipeModel recipe) async {
    await RecipesSqliteDb.insertRecipe(recipe);
    await loadRecipes();
  }

  Future<void> deleteRecipe(int id) async {
    await RecipesSqliteDb.deleteRecipe(id);
    await loadRecipes();
  }

  Future<void> updateRecipe(RecipeModel recipe) async {
    await RecipesSqliteDb.updateRecipe(recipe);
    await loadRecipes();
  }
}
