import 'package:flutter/material.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/core/app_routes.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/widgets/recipe_card.dart';
import 'package:yumjar/widgets/decorative_background.dart';
import 'package:yumjar/widgets/custom_button.dart';
import 'package:yumjar/widgets/error_widget.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen(this.home, {super.key});
  final VoidCallback home;

  @override
  Widget build(BuildContext context) => DecorativeBackground(
    child: ValueListenableBuilder(
      valueListenable: LocalStorage.favoritesChanges,
      builder: (context, _, child) {
        final list = LocalStorage.getFavorites().reversed.toList();
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: list.isEmpty ? 2 : list.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: AppColors.rust, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'My Favorites',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
              );
            }
            if (list.isEmpty) {
              return Column(
                children: [
                  Image.asset(AppAssets.emptyFavorites, height: 192),
                  Text(
                    'Your jar is empty',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap the heart on a recipe to save it here.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  CustomButton('Discover recipes', home, green: true),
                ],
              );
            }
            final r = list[i - 1];
            return RecipeCard(
              r,
              () =>
                  Navigator.pushNamed(context, AppRoutes.details, arguments: r),
              () => trySave(context, () => LocalStorage.removeFavorite(r.key)),
              key: ValueKey(r.key),
            );
          },
        );
      },
    ),
  );
}
