import 'package:flutter/material.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/core/app_routes.dart';
import 'package:yumjar/widgets/recipe_card.dart';
import 'package:yumjar/widgets/custom_button.dart';

class RecipeRevealCard extends StatelessWidget {
  const RecipeRevealCard(this.recipe, this.again, {super.key});
  final RecipeModel recipe;
  final VoidCallback again;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        FoodImage(recipe, width: double.infinity, height: 154),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(
            children: [
              Text(
                recipe.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(recipe.summary, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              CustomButton(
                'View Recipe',
                () => Navigator.pushNamed(
                  context,
                  AppRoutes.details,
                  arguments: recipe,
                ),
                green: true,
              ),
              TextButton.icon(
                onPressed: again,
                icon: const Icon(Icons.refresh),
                label: const Text('Shake Again'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
