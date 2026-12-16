import 'package:hive_flutter/hive_flutter.dart';
import 'package:yumjar/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/core/app_routes.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/widgets/decorative_background.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen(this.favorites, {super.key});
  final VoidCallback favorites;

  @override
  Widget build(BuildContext context) => DecorativeBackground(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Image.asset(AppAssets.avatarPlaceholder, height: 146),
          ValueListenableBuilder(
            valueListenable: LocalStorage.userChanges,
            builder: (context, _, child) {
              final user = LocalStorage.getUser();
              return Column(
                children: [
                  Text(
                    user['name']!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(user['email']!, textAlign: TextAlign.center),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.favorite_outline,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.peach
                    : AppColors.rust,
              ),
              title: const Text('Favorite Recipes'),
              trailing: ValueListenableBuilder(
                valueListenable: LocalStorage.favoritesChanges,
                builder: (_, box, child) => Text(
                  '${LocalStorage.getFavoritesCount()}  ›',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              onTap: favorites,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Edit Profile'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.edit),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Meal Planner'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.planner),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: const Text('Appearance'),
              subtitle: ValueListenableBuilder(
                valueListenable: LocalStorage.settings.listenable(
                  keys: ['themeMode'],
                ),
                builder: (_, box, child) => Text(switch (box.get('themeMode')) {
                  'light' => 'Light',
                  'dark' => 'Dark',
                  _ => 'System default',
                }),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final mode in ThemeMode.values)
                        ListTile(
                          title: Text(switch (mode) {
                            ThemeMode.system => 'System default',
                            ThemeMode.light => 'Light',
                            ThemeMode.dark => 'Dark',
                          }),
                          onTap: () async {
                            if (await trySave(
                                  ctx,
                                  () => LocalStorage.settings.put(
                                    'themeMode',
                                    mode.name,
                                  ),
                                ) &&
                                ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              textColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.peach
                  : AppColors.rust,
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.peach
                    : AppColors.rust,
              ),
              title: const Text('Logout'),
              onTap: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
