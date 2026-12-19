import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/locale_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';

class AppSettingsMenu extends StatelessWidget {
  const AppSettingsMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeViewModel>();
    final locale = context.watch<LocaleViewModel>();

    return PopupMenuButton<String>(
      icon: const Icon(Icons.settings_outlined),
      onSelected: (value) async {
        if (value == 'theme') {
          theme.toggleDarkMode(theme.themeMode != ThemeMode.dark);
        } else if (value == 'en') {
          await locale.setLocale(const Locale('en'));
        } else if (value == 'ar') {
          await locale.setLocale(const Locale('ar'));
        }
      },
      itemBuilder: (context) {
        final isDark = theme.themeMode == ThemeMode.dark;
        final isArabic = locale.locale.languageCode == 'ar';
        return [
          PopupMenuItem(
            value: 'theme',
            child: Row(
              children: [
                Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                const SizedBox(width: 10),
                Text(isDark ? 'Light mode' : 'Dark mode'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          CheckedPopupMenuItem(
            value: 'en',
            checked: !isArabic,
            child: const Text('English'),
          ),
          CheckedPopupMenuItem(
            value: 'ar',
            checked: isArabic,
            child: const Text('العربية'),
          ),
        ];
      },
    );
  }
}
