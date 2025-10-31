import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_eat/cubit/auth_cubit.dart';
import 'package:save_eat/presentation/providers/meal_provider.dart';
import 'package:save_eat/presentation/screens/about_app.dart';
import 'package:save_eat/presentation/screens/favorite_screen.dart';
import 'package:save_eat/presentation/screens/login_screen.dart';
import 'package:save_eat/presentation/screens/my_recipes_screen.dart';
import 'package:save_eat/presentation/screens/profile_screen.dart';
import 'package:save_eat/presentation/widgets/meal_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final TextEditingController _ingredientController = TextEditingController();
  bool _hasSearched = false;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ingredientController,
                    decoration: InputDecoration(
                      hintText: 'Enter an ingredient (e.g. chicken)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final ingredient = _ingredientController.text.trim();
                    if (ingredient.isNotEmpty) {
                      setState(() {
                        _hasSearched = true;
                      });
                      context.read<MealProvider>().fetchMeals(ingredient);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<MealProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.errorMessage != null) {
                    return Center(
                      child: Text(
                        provider.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (!_hasSearched) {
                    return const Center(
                      child: Text(
                        'Search for a recipe to get started 🍳',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  if (provider.meals.isEmpty) {
                    return const Center(
                      child: Text(
                        'No recipes found. Try another ingredient.',
                        style: TextStyle(fontSize: 16),
                      ),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: provider.meals.length,
                    itemBuilder: (context, index) {
                      final meal = provider.meals[index];
                      return MealCard(meal: meal);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      const FavoritesScreen(),
      const MyRecipesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Save',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    fontSize: 26,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.withOpacity(0.8),
                    shadows: const [
                      Shadow(
                        blurRadius: 4,
                        color: Colors.black12,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ),

              TextSpan(
                text: 'Eat',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    fontSize: 26,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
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

              TextSpan(
                text: ' 🍽️',
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    shadows: [
                      Shadow(
                        blurRadius: 4,
                        color: Colors.black26,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser!.uid)
                        .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: CircularProgressIndicator(color: Colors.green),
                    );
                  }
                  if (snapshot.hasError ||
                      !snapshot.hasData ||
                      !snapshot.data!.exists) {
                    return const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 40, color: Colors.green),
                    );
                  }
                  var userData = snapshot.data!.data() as Map<String, dynamic>;
                  return CircleAvatar(
                    backgroundImage: NetworkImage(userData['imageUrl'] ?? ''),
                    backgroundColor: Colors.white,
                  );
                },
              ),
              accountName: FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser!.uid)
                        .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('Loading...');
                  }
                  if (snapshot.hasError ||
                      !snapshot.hasData ||
                      !snapshot.data!.exists) {
                    return const Text('Unknown');
                  }
                  var userData = snapshot.data!.data() as Map<String, dynamic>;
                  return Text(userData['name'] ?? 'Unknown');
                },
              ),
              accountEmail: FutureBuilder<DocumentSnapshot>(
                future:
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser!.uid)
                        .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('Loading...');
                  }
                  if (snapshot.hasError ||
                      !snapshot.hasData ||
                      !snapshot.data!.exists) {
                    return const Text('Unknown');
                  }
                  var userData = snapshot.data!.data() as Map<String, dynamic>;
                  return Text(userData['email'] ?? 'Unknown');
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.green),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite, color: Colors.green),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book, color: Colors.green),
              title: const Text('My Recipes'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.green),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
              },
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.green),
              title: const Text('About App'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AboutSaveEatPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthCubit>().logout();
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.remove('userEmail');
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                onPressed: () => setState(() => _currentIndex = 0),
                icon: Icon(
                  Icons.home,
                  color: _currentIndex == 0 ? Colors.orange : Colors.white,
                  size: _currentIndex == 0 ? 30 : 24,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _currentIndex = 1),
                icon: Icon(
                  Icons.favorite,
                  color: _currentIndex == 1 ? Colors.orange : Colors.white,
                  size: _currentIndex == 1 ? 30 : 24,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _currentIndex = 2),
                icon: Icon(
                  Icons.menu_book,
                  color: _currentIndex == 2 ? Colors.orange : Colors.white,
                  size: _currentIndex == 2 ? 30 : 24,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _currentIndex = 3),
                icon: Icon(
                  Icons.person,
                  color: _currentIndex == 3 ? Colors.orange : Colors.white,
                  size: _currentIndex == 3 ? 30 : 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
