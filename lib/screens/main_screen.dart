import 'package:flutter/material.dart';
import 'package:yumjar/screens/home_screen.dart';
import 'package:yumjar/screens/favorites_screen.dart';
import 'package:yumjar/screens/profile_screen.dart';
import 'package:yumjar/widgets/bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainState();
}

class _MainState extends State<MainScreen> {
  int index = 0;
  void select(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: index,
      children: [
        HomeScreen(active: index == 0),
        FavoritesScreen(() => select(0)),
        ProfileScreen(() => select(1)),
      ],
    ),
    bottomNavigationBar: BottomNavBar(index, select),
  );
}
