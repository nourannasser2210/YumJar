import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_routes.dart';
import '../models/recipe_model.dart';
import '../services/local_storage.dart';
import '../services/recipe_repository.dart';
import '../widgets/recipe_card.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/custom_button.dart';

class RecipeFilters {
  final Map<String, String> values;
  RecipeFilters([Map<String, String>? source]) : values = {...?source};
  String get(String key) => values[key] ?? 'All';
  List<RecipeModel> apply(List<RecipeModel> data) {
    final time = int.tryParse(get('Minutes'));
    final kcal = int.tryParse(get('Calories'));
    final rating = double.tryParse(get('Minimum rating'));
    final rows = data
        .where(
          (r) =>
              matchesMeal(r, get('Meal')) &&
              matchesMeal(r, get('Taste')) &&
              (get('Cuisine') == 'All' || r.cuisine == get('Cuisine')) &&
              (get('Difficulty') == 'All' ||
                  r.difficulty == get('Difficulty')) &&
              (time == null ||
                  r.totalCookingTime != null && r.totalCookingTime! < time) &&
              (kcal == null ||
                  r.caloriesPerServing != null &&
                      r.caloriesPerServing! < kcal) &&
              (get('Calories') != 'Custom' ||
                  r.caloriesPerServing != null &&
                      r.caloriesPerServing! >= int.parse(get('From')) &&
                      r.caloriesPerServing! <= int.parse(get('To'))) &&
              (rating == null || r.rating != null && r.rating! >= rating),
        )
        .toList();
    final sort = get('Sort by');
    if (sort != 'All') {
      num score(RecipeModel r) => switch (sort) {
        'Highest rating' => -(r.rating ?? -1),
        'Fastest' => r.totalCookingTime ?? double.infinity,
        _ => r.caloriesPerServing ?? double.infinity,
      };
      rows.sort(
        (a, b) => sort == 'A to Z'
            ? a.name.compareTo(b.name)
            : score(a).compareTo(score(b)),
      );
    }
    return rows;
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.pick = false, this.repository});
  final bool pick;
  final RecipeRepository? repository;
  @override
  State<SearchScreen> createState() => _SearchState();
}

class _SearchState extends State<SearchScreen> {
  final input = TextEditingController();
  late final repo = widget.repository ?? RecipeRepository.shared;
  Timer? debounce;
  int version = 0;
  RecipeFilters filters = RecipeFilters();
  List<RecipeModel> rows = [];
  bool loading = true, failed = false, opening = false, partial = false;
  List<String> get history {
    final items = LocalStorage.settings.get('recent');
    return items is List ? items.whereType<String>().toList() : [];
  }

  @override
  void initState() {
    super.initState();
    search();
  }

  @override
  void dispose() {
    input.dispose();
    debounce?.cancel();
    super.dispose();
  }

  void schedule(String value) {
    debounce?.cancel();
    version++;
    setState(() {
      loading = true;
      failed = false;
    });
    debounce = Timer(const Duration(milliseconds: 400), search);
  }

  Future<void> search() async {
    debounce?.cancel();
    final token = ++version;
    final q = input.text.trim();
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final result = await repo.find(query: q);
      if (!mounted || version != token) return;
      setState(() {
        rows = result.rows;
        partial = result.partial;
        loading = false;
      });
      if (q.isNotEmpty && rows.isNotEmpty) {
        await trySave(
          context,
          () => LocalStorage.settings.put(
            'recent',
            [q, ...history.where((v) => v != q)].take(6).toList(),
          ),
        );
      }
    } catch (_) {
      if (mounted && version == token) {
        setState(() {
          failed = true;
          loading = false;
        });
      }
    }
  }

  Future<void> open(RecipeModel r, {bool save = false}) async {
    if (opening) return;
    final token = version;
    setState(() => opening = true);
    try {
      if (save && LocalStorage.isFavorite(r.key)) {
        await trySave(context, () => LocalStorage.removeFavorite(r.key));
        return;
      }
      final full = await repo.full(r);
      if (!mounted || token != version) return;
      if (save) {
        await trySave(context, () => LocalStorage.addFavorite(full));
      } else if (widget.pick) {
        Navigator.pop(context, full);
      } else {
        await Navigator.pushNamed(context, AppRoutes.details, arguments: full);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open this recipe. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  Future<void> configure() async {
    final draft = RecipeFilters(filters.values);
    final cuisines =
        rows.map((r) => r.cuisine).where((v) => v.isNotEmpty).toSet().toList()
          ..sort();
    final options = {
      'Meal': ['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Dessert'],
      'Taste': ['Sweet', 'Savory'],
      'Minutes': ['15', '30', '60'],
      'Difficulty': ['Easy', 'Medium', 'Hard'],
      'Calories': ['200', '400', '600', 'Custom'],
      'Cuisine': cuisines,
      'Minimum rating': ['3', '4', '4.5'],
      'Sort by': ['Highest rating', 'Fastest', 'Lowest calories', 'A to Z'],
    };
    final result = await showModalBottomSheet<RecipeFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .85,
        child: StatefulBuilder(
          builder: (ctx, update) => SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Filters',
                        style: Theme.of(ctx).textTheme.headlineSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => update(draft.values.clear),
                      child: const Text('Reset Filters'),
                    ),
                  ],
                ),
                for (final entry in options.entries) ...[
                  Text(switch (entry.key) {
                    'Minutes' => 'Total time • under (min)',
                    'Calories' => 'Calories per serving • under',
                    _ => entry.key,
                  }, style: Theme.of(ctx).textTheme.titleMedium),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final value in {
                        'All',
                        ...entry.value,
                        draft.get(entry.key),
                      })
                        ChoiceChip(
                          label: Text(value),
                          selected: draft.get(entry.key) == value,
                          onSelected: (_) => update(() {
                            if (value == 'All') {
                              draft.values.remove(entry.key);
                            } else {
                              draft.values[entry.key] = value;
                            }
                            if (entry.key == 'Calories') {
                              draft.values.remove('From');
                              draft.values.remove('To');
                              if (value == 'Custom') {
                                draft.values.addAll({
                                  'From': '0',
                                  'To': '1200',
                                });
                              }
                            }
                          }),
                        ),
                    ],
                  ),
                  if (entry.key == 'Calories' &&
                      draft.get('Calories') == 'Custom') ...[
                    Text(
                      '${draft.get('From')} – ${draft.get('To')} kcal per serving',
                    ),
                    RangeSlider(
                      values: RangeValues(
                        double.parse(draft.get('From')),
                        double.parse(draft.get('To')),
                      ),
                      max: 2500,
                      divisions: 250,
                      onChanged: (range) => update(() {
                        draft.values['From'] = range.start.round().toString();
                        draft.values['To'] = range.end.round().toString();
                      }),
                    ),
                  ],
                  const SizedBox(height: 14),
                ],
                CustomButton(
                  'Apply Filters',
                  () => Navigator.pop(ctx, draft),
                  green: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted && result != null) setState(() => filters = result);
  }

  @override
  Widget build(BuildContext context) {
    final visible = filters.apply(rows);
    final count = visible.length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.pick ? 'Choose a recipe' : 'Explore')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: input,
                          maxLength: 60,
                          onChanged: schedule,
                          onSubmitted: (_) => search(),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'Recipe or ingredient',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: input.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      input.clear();
                                      search();
                                    },
                                  ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Filters',
                        onPressed: configure,
                        icon: Badge(
                          isLabelVisible: filters.values.isNotEmpty,
                          child: const Icon(Icons.tune),
                        ),
                      ),
                    ],
                  ),
                ),
                if (opening) const LinearProgressIndicator(),
                Expanded(
                  child: loading
                      ? const LoadingWidget()
                      : failed
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            AppErrorWidget('Check your connection.', search),
                          ],
                        )
                      : ValueListenableBuilder(
                          valueListenable: LocalStorage.favoritesChanges,
                          builder: (context, _, child) => ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: visible.length + 1,
                            itemBuilder: (context, i) {
                              if (i == 0) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (input.text.isEmpty &&
                                        history.isNotEmpty)
                                      Wrap(
                                        spacing: 6,
                                        children: [
                                          for (final word in history)
                                            ActionChip(
                                              label: Text(word),
                                              onPressed: () {
                                                input.text = word;
                                                search();
                                              },
                                            ),
                                          TextButton(
                                            onPressed: () async {
                                              await LocalStorage.settings
                                                  .delete('recent');
                                              if (mounted) setState(() {});
                                            },
                                            child: const Text('Clear recent'),
                                          ),
                                        ],
                                      ),
                                    if (partial)
                                      TextButton(
                                        onPressed: search,
                                        child: const Text(
                                          'Limited results • Retry',
                                        ),
                                      ),
                                    if (filters.values.isNotEmpty)
                                      TextButton(
                                        onPressed: () => setState(
                                          () => filters = RecipeFilters(),
                                        ),
                                        child: Text(
                                          '${filters.values.values.join(' · ')}   ×',
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Text(
                                        count == 0
                                            ? 'No matches. Try another search or clear filters.'
                                            : count == 1
                                            ? '1 recipe'
                                            : '$count recipes',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                );
                              }
                              final r = visible[i - 1];
                              return RecipeCard(
                                r,
                                () => open(r),
                                () => open(r, save: true),
                                saved: LocalStorage.isFavorite(r.key),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
