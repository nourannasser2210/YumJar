import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_routes.dart';
import '../services/meal_planner_service.dart';
import '../services/local_storage.dart';
import '../models/recipe_model.dart';
import '../widgets/recipe_card.dart';
import '../widgets/error_widget.dart';
import '../widgets/custom_button.dart';
import 'search_screen.dart';

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<bool> saveSlot(
  BuildContext context,
  DateTime date,
  String slot,
  RecipeModel recipe,
) async {
  final replace = MealPlanner.isSlotOccupied(date, slot);
  if (replace &&
      !await confirmAction(
        context,
        'Replace the planned ${slot.toLowerCase()}?',
        'Replace',
      )) {
    return false;
  }
  if (!context.mounted) return false;
  return trySave(
    context,
    () => MealPlanner.addMeal(date, slot, recipe, replace: replace),
  );
}

Future<void> addToPlan(BuildContext context, RecipeModel recipe) async {
  var date = DateTime.now();
  var slot = 'Breakfast';
  bool saving = false;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                recipe.name,
                style: Theme.of(ctx).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(MaterialLocalizations.of(ctx).formatFullDate(date)),
                onTap: () async {
                  final selected = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (ctx.mounted && selected != null) {
                    update(() => date = selected);
                  }
                },
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final type in MealPlanner.slots)
                    ChoiceChip(
                      label: Text(type),
                      selected: slot == type,
                      onSelected: (_) => update(() => slot = type),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              CustomButton(
                'Confirm',
                () async {
                  if (saving) return;
                  update(() => saving = true);
                  final ok = await saveSlot(ctx, date, slot, recipe);
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx, true);
                  } else {
                    update(() => saving = false);
                  }
                },
                loading: saving,
                green: true,
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved to $slot on ${MealPlanner.day(date)}')),
    );
  }
}

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});
  @override
  State<MealPlannerScreen> createState() => _PlanState();
}

class _PlanState extends State<MealPlannerScreen> {
  DateTime date = DateTime.now();
  Future<void> pick(String slot) async {
    final favorites = LocalStorage.getFavorites();
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: favorites.length + 1,
          itemBuilder: (_, i) {
            if (i == 0) {
              return ListTile(
                title: const Text('Search recipes'),
                leading: const Icon(Icons.search),
                onTap: () => Navigator.pop(ctx, 'search'),
              );
            }
            final r = favorites[i - 1];
            return ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: Text(r.name),
              onTap: () => Navigator.pop(ctx, r),
            );
          },
        ),
      ),
    );
    if (!mounted || choice == null) return;
    final recipe = choice is RecipeModel
        ? choice
        : await Navigator.push<RecipeModel>(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen(pick: true)),
          );
    if (mounted && recipe != null) await saveSlot(context, date, slot, recipe);
  }

  @override
  Widget build(BuildContext context) {
    final first = MealPlanner.saturday(date);
    final loc = MaterialLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        actions: [
          TextButton(
            onPressed: () => setState(() => date = DateTime.now()),
            child: const Text('Today'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ValueListenableBuilder(
              valueListenable: MealPlanner.box.listenable(),
              builder: (ctx, _, child) {
                final meals = MealPlanner.getMealsForDate(date);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous week',
                          onPressed: () => setState(
                            () => date = MealPlanner.offset(date, -7),
                          ),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            '${loc.formatShortDate(first)} – ${loc.formatShortDate(MealPlanner.offset(first, 6))}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next week',
                          onPressed: () => setState(
                            () => date = MealPlanner.offset(date, 7),
                          ),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    Row(
                      children: List.generate(7, (i) {
                        final d = MealPlanner.offset(first, i);
                        final selected = DateUtils.isSameDay(d, date);
                        final today = DateUtils.isSameDay(d, DateTime.now());
                        return Expanded(
                          child: Semantics(
                            label: loc.formatFullDate(d),
                            selected: selected,
                            child: InkWell(
                              onTap: () => setState(() => date = d),
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? primary : null,
                                  border: today
                                      ? Border.all(color: primary)
                                      : null,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: selected
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.onPrimary
                                        : Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(loc.narrowWeekdays[d.weekday % 7]),
                                      Text(d.day.toString()),
                                      Text(
                                        MealPlanner.getMealsForDate(d).isEmpty
                                            ? ' '
                                            : '•',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      loc.formatFullDate(date),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(MealPlanner.getDailyCalories(date)),
                    const SizedBox(height: 14),
                    for (final slot in MealPlanner.slots)
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(slot),
                              trailing: IconButton(
                                tooltip: meals[slot] == null
                                    ? 'Add $slot'
                                    : 'Replace $slot',
                                onPressed: () => pick(slot),
                                icon: Icon(
                                  meals[slot] == null
                                      ? Icons.add_circle_outline
                                      : Icons.swap_horiz,
                                ),
                              ),
                            ),
                            if (meals[slot] case final RecipeModel r)
                              ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: FoodImage(r, width: 48, height: 48),
                                ),
                                title: Text(r.name),
                                subtitle: Text(
                                  [
                                    r.summary,
                                    if (r.caloriesPerServing != null)
                                      '${r.caloriesPerServing} kcal',
                                  ].where((s) => s.isNotEmpty).join(' · '),
                                ),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.details,
                                  arguments: r,
                                ),
                                trailing: IconButton(
                                  tooltip: 'Remove $slot',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    if (await confirmAction(
                                          context,
                                          'Remove $slot?',
                                          'Remove',
                                        ) &&
                                        context.mounted) {
                                      await trySave(
                                        context,
                                        () =>
                                            MealPlanner.removeMeal(date, slot),
                                      );
                                    }
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
