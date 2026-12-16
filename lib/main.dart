import 'package:hive_flutter/hive_flutter.dart';
import 'screens/search_screen.dart';
import 'screens/meal_planner_screen.dart';
import 'screens/cooking_mode_screen.dart';
import 'package:flutter/material.dart';
import 'package:yumjar/core/app_theme.dart';
import 'package:yumjar/core/app_routes.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/models/recipe_model.dart';
import 'package:yumjar/screens/splash_screen.dart';
import 'package:yumjar/screens/login_screen.dart';
import 'package:yumjar/screens/signup_screen.dart';
import 'package:yumjar/screens/main_screen.dart';
import 'package:yumjar/screens/recipe_details_screen.dart';
import 'package:yumjar/screens/edit_profile_screen.dart';
import 'package:yumjar/widgets/error_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await start();
}

Future<void> start() async {
  try {
    await LocalStorage.initialize();
  } catch (e) {
    debugPrint('Hive startup: $e');
    runApp(
      MaterialApp(
        theme: AppTheme.theme,
        home: const Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: AppErrorWidget(
                  'Could not open local storage. Close other copies and check free space.',
                  start,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  runApp(const YumJar());
}

class YumJar extends StatelessWidget {
  const YumJar({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: LocalStorage.settings.listenable(keys: ['themeMode']),
    builder: (context, box, _) => MaterialApp(
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.values.firstWhere(
        (v) => v.name == box.get('themeMode'),
        orElse: () => ThemeMode.system,
      ),
      title: 'YumJar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.search: (_) => const SearchScreen(),
        AppRoutes.planner: (_) => const MealPlannerScreen(),
        AppRoutes.cooking: (context) => CookingModeScreen(
          ModalRoute.of(context)!.settings.arguments as RecipeModel,
        ),
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.signup: (_) => const SignupScreen(),
        AppRoutes.home: (_) => const MainScreen(),
        AppRoutes.edit: (_) => const EditProfileScreen(),
        AppRoutes.details: (context) => RecipeDetailsScreen(
          ModalRoute.of(context)!.settings.arguments as RecipeModel,
        ),
      },
    ),
  );
}
