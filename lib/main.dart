import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_eat/cubit/auth_cubit.dart';
import 'package:save_eat/cubit/profile_cubit.dart';
import 'package:save_eat/data/recipes_sqlite_db.dart';
import 'package:save_eat/presentation/providers/recipes_provider.dart';
import 'package:save_eat/splash_screen.dart';
import 'presentation/providers/meal_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await RecipesSqliteDb.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MealProvider()),
        ChangeNotifierProvider(create: (_) => RecipesProvider()..loadRecipes()),
        BlocProvider(create: (_) => ProfileCubit()),
      ],
      child: BlocProvider(create: (_) => AuthCubit(), child: const MyApp()),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SaveEat',
      home: SplashScreen(),
    );
  }
}
