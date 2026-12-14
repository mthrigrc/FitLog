import 'package:material_ui/material_ui.dart';

import '../features/activities/activity_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/progress/progress_screen.dart';
import '../widgets/bottom_navbar.dart';

/// The app's home: five tabs behind a bottom navigation bar.
/// IndexedStack keeps every tab alive, so scroll position and typed text
/// survive switching tabs.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const int _historyTab = 2;
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(
            onViewHistory: () => setState(() => _index = _historyTab),
          ),
          const ActivityScreen(),
          const HistoryScreen(),
          const ProgressScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
