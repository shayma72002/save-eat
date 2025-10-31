import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:save_eat/presentation/providers/meal_provider.dart';
import 'package:save_eat/presentation/widgets/meal_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Favorites',
          style: GoogleFonts.poppins(
            textStyle: TextStyle(
              fontSize: 23,

              fontWeight: FontWeight.w500,
              color: Colors.black.withOpacity(0.8),
              shadows: const [
                Shadow(
                  blurRadius: 4,
                  color: Colors.white12,
                  offset: Offset(2, 2),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Consumer<MealProvider>(
        builder: (context, provider, child) {
          final favorites = provider.favorites;

          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                'No favorites yet 💚',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.8,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final meal = favorites[index];
              return MealCard(meal: meal);
            },
          );
        },
      ),
    );
  }
}
