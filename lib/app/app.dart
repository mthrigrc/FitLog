import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'main_screen.dart';
import 'theme_mode.dart';
import 'theme.dart';

/// Root widget: applies the light/dark themes and shows [MainScreen].
/// The user picks System, Light or Dark on the Profile tab.
class FitLogApp extends StatelessWidget {
  const FitLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => _buildApp(mode),
    );
  }

  Widget _buildApp(ThemeMode mode) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      // On wide windows (desktop/tablet) keep the content in a readable column.
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: child,
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}
