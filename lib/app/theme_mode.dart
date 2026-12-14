import 'package:material_ui/material_ui.dart';

import '../services/profile_service.dart';

/// The app's current light/dark choice. [FitLogApp] listens to it, so changing
/// the value restyles the whole app immediately.
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.system);

ThemeMode themeModeFromName(String? name) => ThemeMode.values.firstWhere(
  (m) => m.name == name,
  orElse: () => ThemeMode.system,
);

/// Reads the saved choice at startup. If the database cannot be read, the app
/// simply follows the device setting.
Future<void> loadSavedThemeMode() async {
  try {
    final profile = await ProfileService().get();
    appThemeMode.value = themeModeFromName(profile?.themeMode);
  } catch (_) {
    appThemeMode.value = ThemeMode.system;
  }
}

/// Applies [mode] right away and saves it so it survives a restart.
Future<void> setThemeMode(ThemeMode mode) async {
  appThemeMode.value = mode;
  await ProfileService().saveThemeMode(mode.name);
}
