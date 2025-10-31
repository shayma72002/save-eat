import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:save_eat/data/meal_model.dart';
import 'package:save_eat/data/meal_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MealProvider with ChangeNotifier {
  List<Meal> _meals = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<Meal> _favorites = [];

  List<Meal> get meals => _meals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Meal> get favorites => _favorites;

  MealProvider() {
    _loadFavorites();
  }

  Future<void> fetchMeals(String ingredient) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await MealRepo.fetchMealsByIngredient(ingredient);
      _meals = result;
    } catch (e) {
      _errorMessage = "Failed to load meals: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addToFavorites(Meal meal) {
    if (!_favorites.contains(meal)) {
      _favorites.add(meal);
      _saveFavorites();
      notifyListeners();
    }
  }

  void removeFromFavorites(Meal meal) {
    _favorites.remove(meal);
    _saveFavorites();
    notifyListeners();
  }

  bool isFavorite(Meal meal) => _favorites.contains(meal);

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favList =
        _favorites.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList('favorites', favList);
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    _favorites = favList.map((m) => Meal.fromJson(jsonDecode(m))).toList();
    notifyListeners();
  }
}
