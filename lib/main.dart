import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app.dart';
import 'app/theme_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initDatabaseFactory();
  await loadSavedThemeMode();
  runApp(const FitLogApp());
}

/// Android and iOS have SQLite built in. Desktop needs the FFI version, and
/// its data should live in the user's app-data folder (not the project folder).
Future<void> _initDatabaseFactory() async {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) return;

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final env = Platform.environment;
  final base = Platform.isWindows
      ? env['APPDATA']
      : Platform.isMacOS
      ? (env['HOME'] == null
            ? null
            : p.join(env['HOME']!, 'Library', 'Application Support'))
      : (env['XDG_DATA_HOME'] ??
            (env['HOME'] == null
                ? null
                : p.join(env['HOME']!, '.local', 'share')));
  if (base == null) return; // fall back to the plugin's default folder

  final dir = Directory(p.join(base, 'FitLog'));
  await dir.create(recursive: true);
  await databaseFactory.setDatabasesPath(dir.path);
}
