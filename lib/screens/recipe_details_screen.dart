import '../core/app_routes.dart';
import 'meal_planner_screen.dart';
import 'package:flutter/material.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/widgets/recipe_card.dart';
import 'package:yumjar/widgets/custom_button.dart';
import 'package:yumjar/widgets/error_widget.dart';

class RecipeDetailsScreen extends StatefulWidget {
  const RecipeDetailsScreen(this.recipe, {super.key});
  final RecipeModel recipe;

  @override
  State<RecipeDetailsScreen> createState() => _DetailsState();
}

class _DetailsState extends State<RecipeDetailsScreen> {
  final checked = <int>{};
  bool instructions = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return ValueListenableBuilder(
      valueListenable: LocalStorage.favoritesChanges,
      builder: (context, _, child) {
        final saved = LocalStorage.isFavorite(r.key);
        void toggle() => trySave(
          context,
          () => saved
              ? LocalStorage.removeFavorite(r.key)
              : LocalStorage.addFavorite(r),
        );
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  children: [
                    Stack(
                      children: [
                        FoodImage(r, width: double.infinity, height: 230),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Material(
                                color: Theme.of(context).cardColor,
                                shape: CircleBorder(),
                                child: BackButton(),
                              ),
                              Material(
                                color: Theme.of(context).cardColor,
                                shape: const CircleBorder(),
                                child: IconButton(
                                  tooltip: saved ? 'Unsave' : 'Save',
                                  onPressed: toggle,
                                  icon: Icon(
                                    saved
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppColors.peach
                                        : AppColors.rust,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                              ),
                              if (r.rating != null)
                                Chip(
                                  labelStyle: const TextStyle(
                                    color: AppColors.ink,
                                  ),
                                  avatar: const Icon(
                                    Icons.star_rounded,
                                    color: AppColors.ink,
                                    size: 16,
                                  ),
                                  label: Text('${r.rating}'),
                                  backgroundColor: const Color(0xffffebc3),
                                  side: BorderSide.none,
                                ),
                            ],
                          ),
                          Text(
                            [
                              r.cuisine,
                              r.difficulty,
                            ].where((s) => s.isNotEmpty).join('  •  '),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              if (r.prepTimeMinutes != null)
                                Text('Prep  ${r.prepTimeMinutes} min'),
                              if (r.cookTimeMinutes != null)
                                Text('Cook  ${r.cookTimeMinutes} min'),
                              if (r.servings != null)
                                Text('${r.servings} servings'),
                              if ((r.caloriesPerServing ?? 0) > 0)
                                Text('${r.caloriesPerServing} kcal / serving'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: r.instructions.isEmpty
                                    ? null
                                    : () => Navigator.pushNamed(
                                        context,
                                        AppRoutes.cooking,
                                        arguments: r,
                                      ),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Start Cooking'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => addToPlan(context, r),
                                icon: const Icon(Icons.calendar_month_outlined),
                                label: const Text('Add to Meal Plan'),
                              ),
                            ],
                          ),
                          if (r.instructions.isEmpty)
                            const Text('Cooking instructions unavailable.'),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              for (final showSteps in [false, true])
                                Expanded(
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => instructions = showSteps,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            width: 3,
                                            color: instructions == showSteps
                                                ? AppColors.forest
                                                : AppColors.pistachio,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        showSteps
                                            ? 'Instructions'
                                            : 'Ingredients',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if ((instructions ? r.instructions : r.ingredients)
                              .isEmpty)
                            const Text('No information available.')
                          else if (instructions)
                            for (final (i, step) in r.instructions.indexed)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: AppColors.pistachio,
                                  child: Text('${i + 1}'),
                                ),
                                title: Text(step),
                              )
                          else
                            for (final (i, item) in r.ingredients.indexed)
                              CheckboxListTile(
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                                value: checked.contains(i),
                                title: Text(
                                  item,
                                  style: TextStyle(
                                    decoration: checked.contains(i)
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                onChanged: (value) => setState(() {
                                  if (value == true) {
                                    checked.add(i);
                                  } else {
                                    checked.remove(i);
                                  }
                                }),
                              ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: CustomButton(
                saved ? 'Remove from Favorites' : 'Add to Favorites',
                toggle,
                icon: saved ? Icons.favorite : Icons.favorite_outline,
              ),
            ),
          ),
        );
      },
    );
  }
}
