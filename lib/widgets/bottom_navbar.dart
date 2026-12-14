import 'package:material_ui/material_ui.dart';

/// The five main tabs, in order. [MainScreen] shows a screen for each.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _tabs = [
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.add_circle_outline, Icons.add_circle, 'Activity'),
    (Icons.history, Icons.history, 'History'),
    (Icons.show_chart, Icons.show_chart, 'Progress'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    destinations: [
      for (final (icon, selectedIcon, label) in _tabs)
        NavigationDestination(
          icon: Icon(icon),
          selectedIcon: Icon(selectedIcon),
          label: label,
        ),
    ],
  );
}
