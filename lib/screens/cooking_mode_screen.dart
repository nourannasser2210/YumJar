import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../models/recipe_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/recipe_card.dart';
import 'meal_planner_screen.dart' show confirmAction;

class CookingModeScreen extends StatefulWidget {
  const CookingModeScreen(this.recipe, {super.key});
  final RecipeModel recipe;
  @override
  State<CookingModeScreen> createState() => _CookingState();
}

class _CookingState extends State<CookingModeScreen> {
  int index = 0;
  bool finished = false, leaving = false;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void move(int delta) {
    setState(() => index += delta);
    scroll.jumpTo(0);
  }

  Future<void> leave() async {
    if (leaving) return;
    leaving = true;
    final ok = await confirmAction(
      context,
      'Leave cooking and stop the timer?',
      'Leave',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      leaving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final count = r.instructions.length;
    final step = index + 1;
    return PopScope(
      canPop: finished || count == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Cooking Mode')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (finished) ...[
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                        tween: Tween(begin: 0, end: 1),
                        builder: (_, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: const Icon(
                          Icons.check_circle,
                          size: 100,
                          color: AppColors.peach,
                        ),
                      ),
                      Text(
                        'You did it!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Text(
                        'Enjoy your meal!',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 26),
                      CustomButton(
                        'Back to Recipe',
                        () => Navigator.pop(context),
                        green: true,
                      ),
                      TextButton(
                        onPressed: () => Navigator.popUntil(
                          context,
                          (route) =>
                              route.settings.name == AppRoutes.home ||
                              route.isFirst,
                        ),
                        child: const Text('Back to Home'),
                      ),
                    ] else if (count == 0)
                      const Text('Instructions unavailable')
                    else ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: FoodImage(
                          r,
                          width: double.infinity,
                          height: 130,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        r.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Text('Step $step of $count'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: step / count,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          r.instructions[index],
                          key: ValueKey(index),
                          style: const TextStyle(height: 1.55, fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const CookingTimer(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Previous',
                            onPressed: index == 0 ? null : () => move(-1),
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              step == count ? 'Finish Cooking' : 'Next',
                              () {
                                if (step == count) {
                                  setState(() => finished = true);
                                  scroll.jumpTo(0);
                                } else {
                                  move(1);
                                }
                              },
                              green: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CookingTimer extends StatefulWidget {
  const CookingTimer({super.key, this.now = DateTime.now});
  final DateTime Function() now;
  @override
  State<CookingTimer> createState() => _TimerState();
}

class _TimerState extends State<CookingTimer> with WidgetsBindingObserver {
  Timer? ticker;
  DateTime? deadline;
  int total = 300, left = 300;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) tick();
  }

  void reset(int seconds) {
    ticker?.cancel();
    setState(() {
      deadline = null;
      total = left = seconds;
    });
  }

  void tick() {
    if (deadline == null) return;
    final remaining = (deadline!.difference(widget.now()).inMilliseconds / 1000)
        .ceil()
        .clamp(0, total);
    if (remaining == left) return;
    setState(() => left = remaining);
    if (left == 0) {
      ticker?.cancel();
      deadline = null;
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Time is up!'), showCloseIcon: true),
      );
    }
  }

  void toggle() {
    if (deadline != null) {
      tick();
      ticker?.cancel();
      setState(() => deadline = null);
      return;
    }
    if (left == 0) left = total;
    setState(() => deadline = widget.now().add(Duration(seconds: left)));
    ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
  }

  Future<void> custom() async {
    int minutes = 5, seconds = 0;
    final duration = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom timer'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: '5',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Minutes (0–599)'),
                onChanged: (v) => minutes = int.tryParse(v) ?? 0,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Seconds (0–59)'),
                onChanged: (v) => seconds = int.tryParse(v) ?? 0,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (minutes > 599 || seconds > 59 || minutes + seconds == 0) {
                showDialog<void>(
                  context: ctx,
                  builder: (alert) => AlertDialog(
                    content: const Text(
                      'Enter 0–599 minutes and 0–59 seconds, with at least one second total.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(alert),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
                return;
              }
              Navigator.pop(ctx, minutes * 60 + seconds);
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (mounted && duration != null) reset(duration);
  }

  @override
  Widget build(BuildContext context) {
    final running = deadline != null;
    final time = [
      if (left >= 3600) left ~/ 3600,
      (left ~/ 60) % 60,
      left % 60,
    ].map((v) => v.toString().padLeft(2, '0')).join(':');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(time, style: Theme.of(context).textTheme.headlineMedium),
            LinearProgressIndicator(
              value: left / total,
              color: AppColors.peach,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final m in [1, 5, 10, 15])
                  TextButton(
                    onPressed: running ? null : () => reset(m * 60),
                    child: Text('${m}m'),
                  ),
                TextButton(
                  onPressed: running ? null : custom,
                  child: const Text('Custom'),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              children: [
                FilledButton(
                  onPressed: toggle,
                  child: Text(
                    running
                        ? 'Pause'
                        : left != total && left > 0
                        ? 'Resume'
                        : 'Start',
                  ),
                ),
                OutlinedButton(
                  onPressed: () => reset(total),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
