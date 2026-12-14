import 'package:fitness_app/app/app.dart';
import 'package:fitness_app/app/theme_mode.dart';
import 'package:fitness_app/core/database/database_helper.dart';
import 'package:fitness_app/services/profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The database answers on a real thread, so the fake test clock is not
/// enough: wait in real time until every loading spinner is gone.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    appThemeMode.value = ThemeMode.system;
    DatabaseHelper.instance = DatabaseHelper(path: inMemoryDatabasePath);
  });

  testWidgets('app starts on the dashboard with an empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const FitLogApp());
    await settle(tester);

    expect(find.text('Welcome to FitLog'), findsOneWidget);
    expect(find.text('Add activity'), findsOneWidget);
    // The empty state is at the bottom of the list, so scroll down to it.
    await tester.scrollUntilVisible(find.text('No activities yet'), 300);
    expect(find.text('No activities yet'), findsOneWidget);
    for (final label in [
      'Home',
      'Activity',
      'History',
      'Progress',
      'Profile',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('form validates, saves, and the dashboard shows the result', (
    tester,
  ) async {
    await tester.pumpWidget(const FitLogApp());
    await settle(tester);

    await tester.tap(find.text('Activity'));
    await tester.pump();
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();

    // A gym session has no distance field.
    expect(find.text('Distance (km)'), findsNothing);

    // Saving with an empty duration is rejected.
    final formScroll = find
        .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.text('Save activity'),
      200,
      scrollable: formScroll,
    );
    await tester.tap(find.text('Save activity'));
    await tester.pump();
    expect(find.text('Duration is required'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Duration (minutes)'),
      '45',
    );
    await tester.tap(find.text('Save activity'));
    await settle(tester);
    await tester.pumpAndSettle();

    // Back on the Activity tab; the Home tab now lists the saved activity.
    expect(find.text('What did you do?'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Gym'), 300);
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('45 min'), findsWidgets);
  });

  testWidgets('Appearance selector switches to dark mode and saves it', (
    tester,
  ) async {
    await tester.pumpWidget(const FitLogApp());
    await settle(tester);

    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find
          .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
          .first,
    );
    await tester.ensureVisible(find.text('Dark'));
    await tester.pump();
    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(appThemeMode.value, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    // The choice is written to the database.
    final profile = await tester.runAsync(() => ProfileService().get());
    expect(profile?.themeMode, 'dark');
  });

  testWidgets('running form asks for distance', (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await settle(tester);

    await tester.tap(find.text('Activity'));
    await tester.pump();
    await tester.tap(find.text('Running'));
    await tester.pumpAndSettle();

    expect(find.text('Distance (km)'), findsOneWidget);
  });

  testWidgets('tabs switch and show their own screens', (tester) async {
    await tester.pumpWidget(const FitLogApp());
    await settle(tester);

    await tester.tap(find.text('Activity'));
    await tester.pump();
    expect(find.text('What did you do?'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await settle(tester);
    expect(find.text('No measurements yet'), findsOneWidget);
  });
}
