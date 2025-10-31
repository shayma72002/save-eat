import 'package:save_eat/data/meal_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MealRepo {
  static Future<List<Meal>> fetchMealsByIngredient(String ingredient) async {
    final url = Uri.parse(
      'https://www.themealdb.com/api/json/v1/1/filter.php?i=$ingredient',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final meals =
          (data['meals'] as List).map((meal) => Meal.fromJson(meal)).toList();
      return meals;
    } else {
      throw Exception('Failed to fetch meals');
    }
  }
}
