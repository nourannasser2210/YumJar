import 'package:yumjar/core/app_routes.dart';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/services/recipe_repository.dart';
import 'package:yumjar/widgets/animated_jar.dart';
import 'package:yumjar/widgets/custom_button.dart';
import 'package:yumjar/widgets/decorative_background.dart';
import 'package:yumjar/widgets/error_widget.dart';
import 'package:yumjar/widgets/recipe_reveal_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.active, this.fetch});
  final bool active;
  final Future<List<RecipeModel>> Function()? fetch;

  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );
  StreamSubscription<AccelerometerEvent>? sensor;
  late final repo = widget.fetch == null
      ? RecipeRepository.shared
      : RecipeRepository(fetch: widget.fetch!, includeMeals: false);
  String category = 'Surprise Me';
  bool empty = false;
  int generation = 0;
  Future<void> changeCategory() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            Text(
              'What are you craving today?',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            for (final (i, label) in categories.indexed)
              ListTile(
                leading: Icon(
                  const [
                    Icons.shuffle,
                    Icons.local_pizza_outlined,
                    Icons.cake_outlined,
                    Icons.free_breakfast_outlined,
                    Icons.lunch_dining,
                    Icons.dinner_dining,
                    Icons.cookie_outlined,
                  ][i],
                ),
                title: Text(label),
                selected: category == label,
                trailing: category == label
                    ? const Icon(Icons.check_circle)
                    : null,
                onTap: () => Navigator.pop(ctx, label),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null || picked == category) return;
    generation++;
    animation.reset();
    setState(() {
      category = picked;
      selected = null;
      busy = failed = empty = false;
    });
    await trySave(context, () => LocalStorage.settings.put('category', picked));
  }

  RecipeModel? selected;
  bool busy = false,
      failed = false,
      offline = false,
      current = false,
      foreground = true;
  DateTime next = DateTime(2000);

  @override
  void initState() {
    super.initState();
    final saved = LocalStorage.settings.get('category');
    if (saved is String && categories.contains(saved)) category = saved;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    current = ModalRoute.isCurrentOf(context) ?? true;
    syncSensor();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncSensor();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    syncSensor();
  }

  void syncSensor() {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return;
    }
    if (!widget.active || !current || !foreground) {
      sensor?.cancel();
      sensor = null;
      return;
    }
    if (sensor != null) return;
    // The plugin starts an asynchronous platform call before returning its stream.
    final events = runZonedGuarded(
      () => accelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 65),
      ),
      (error, stack) {
        if (error is MissingPluginException || error is PlatformException) {
          debugPrint('Motion unavailable: $error');
        } else {
          Error.throwWithStackTrace(error, stack);
        }
      },
    );
    sensor = events?.listen(
      (e) {
        if (e.x * e.x + e.y * e.y + e.z * e.z > 24 * 24 &&
            DateTime.now().isAfter(next) &&
            !failed) {
          shake();
        }
      },
      onError: (Object error) {
        debugPrint('Motion unavailable: $error');
      },
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    sensor?.cancel();
    animation.dispose();
    super.dispose();
  }

  Future<void> shake() async {
    if (!mounted || busy || !widget.active || !current || !foreground) return;
    setState(() {
      busy = true;
      failed = false;
    });
    HapticFeedback.lightImpact();
    final token = ++generation;
    final motion = animation.forward(from: 0);
    RecipeModel? result;
    bool error = false, cached = false;
    try {
      final data = await repo.find(category: category);
      if (!mounted || token != generation) return;
      cached = data.offline;
      result = await repo.choose(data.rows, selected?.key, category);
    } catch (_) {
      error = true;
    }
    if (!mounted || token != generation) return;
    try {
      await motion.orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || token != generation) return;
    next = DateTime.now().add(const Duration(milliseconds: 1200));
    setState(() {
      busy = false;
      offline = cached;
      failed = error;
      empty = !error && result == null;
      selected = result;
    });
  }

  @override
  Widget build(BuildContext context) => DecorativeBackground(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueListenableBuilder(
            valueListenable: LocalStorage.userChanges,
            builder: (context, _, child) {
              final name = LocalStorage.getUser()['name']!.split(' ').first;
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hi, ${name.isEmpty ? 'there' : name}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.waving_hand_rounded, color: AppColors.peach),

                  IconButton(
                    tooltip: 'Search',
                    icon: const Icon(Icons.search),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.search),
                  ),
                  IconButton(
                    tooltip: 'Meal Planner',
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.planner),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Shake your jar to discover a delicious recipe!',
            style: TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: changeCategory,
            icon: const Icon(Icons.tune),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text(category), const Icon(Icons.arrow_drop_down)],
            ),
          ),
          if (failed || empty)
            AppErrorWidget(
              empty
                  ? 'No recipes found. Change category or retry.'
                  : 'Check your connection and try again.',
              shake,
            )
          else if (selected != null && !busy) ...[
            if (offline)
              const Text(
                'Offline • Showing saved recipes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            TweenAnimationBuilder<double>(
              key: ValueKey(selected!.key),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 340),
              builder: (_, v, child) => Transform.translate(
                offset: Offset(0, 16 * (1 - v)),
                child: Opacity(opacity: v, child: child),
              ),
              child: RecipeRevealCard(selected!, shake),
            ),
          ] else ...[
            SizedBox(
              height: (MediaQuery.sizeOf(context).height * .39).clamp(210, 380),
              child: AnimatedJar(
                onShake: busy ? null : shake,
                animation: animation,
              ),
            ),
            CustomButton(
              'Shake the Jar',
              shake,
              loading: busy,
              green: true,
              icon: Icons.vibration,
            ),
            const SizedBox(height: 12),
            const Text('Or tap the jar', textAlign: TextAlign.center),
          ],
        ],
      ),
    ),
  );
}
