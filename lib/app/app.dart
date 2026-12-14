import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'main_screen.dart';
import 'theme.dart';

/// Root widget: applies the light/dark themes and shows [MainScreen].
/// The theme follows the device setting (light or dark).
class FitLogApp extends StatelessWidget {
  const FitLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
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
