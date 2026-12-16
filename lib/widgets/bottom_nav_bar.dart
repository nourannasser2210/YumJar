import 'package:flutter/material.dart';
import 'package:yumjar/core/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar(this.selectedIndex, this.onTap, {super.key});
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onTap,
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home, color: AppColors.rust),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.favorite_border),
        selectedIcon: Icon(Icons.favorite, color: AppColors.rust),
        label: 'Favorites',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person, color: AppColors.rust),
        label: 'Profile',
      ),
    ],
  );
}
