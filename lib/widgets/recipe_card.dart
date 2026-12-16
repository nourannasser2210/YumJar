import 'package:flutter/material.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/widgets/loading_widget.dart';

class FoodImage extends StatelessWidget {
  const FoodImage(this.recipe, {super.key, this.height = 84, this.width = 84});
  final RecipeModel recipe;
  final double height, width;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(
      AppAssets.recipePlaceholder,
      fit: BoxFit.contain,
    );
    return SizedBox(
      width: width,
      height: height,
      child: recipe.image.startsWith('https://')
          ? Image.network(
              recipe.image,
              fit: BoxFit.cover,
              cacheWidth: width.isFinite ? 240 : 900,
              loadingBuilder: (_, child, loading) =>
                  loading == null ? child : const LoadingWidget(),
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard(
    this.recipe,
    this.onTap,
    this.onFavorite, {
    super.key,
    this.saved = true,
  });
  final RecipeModel recipe;
  final bool saved;
  final VoidCallback onTap, onFavorite;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: FoodImage(recipe, width: 72, height: 76),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    recipe.summary,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: saved ? 'Remove favorite' : 'Save favorite',
              onPressed: onFavorite,
              icon: Icon(
                saved ? Icons.favorite : Icons.favorite_border,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.peach
                    : AppColors.rust,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
