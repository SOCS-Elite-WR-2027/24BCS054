import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/budget_provider.dart';
import 'screens/add_entry_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/home_screen.dart';
import 'screens/split_bill_screen.dart';
import 'screens/track_screen.dart';
import 'theme/theme.dart';

/// Root Material 3 application and named route configuration for BudgetFlow.
class BudgetFlowApp extends StatelessWidget {
  const BudgetFlowApp({super.key});

  static const String homeRoute = '/';
  static const String splitBillRoute = '/split-bill';

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<BudgetProvider>().themeMode;

    return MaterialApp(
      title: 'BudgetFlow',
      debugShowCheckedModeBanner: false,
      theme: BudgetFlowTheme.light,
      darkTheme: BudgetFlowTheme.dark,
      themeMode: themeMode,
      initialRoute: homeRoute,
      routes: <String, WidgetBuilder>{
        homeRoute: (_) => const BudgetFlowShell(),
        splitBillRoute: (_) => const SplitBillScreen(),
      },
    );
  }
}

/// Primary 5-tab navigation shell preserving tab state via [IndexedStack].
class BudgetFlowShell extends StatefulWidget {
  const BudgetFlowShell({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  State<BudgetFlowShell> createState() => _BudgetFlowShellState();
}

class _BudgetFlowShellState extends State<BudgetFlowShell> {
  late int _selectedIndex = widget.initialIndex.clamp(0, 4);

  late final List<Widget> _pages = <Widget>[
    HomeScreen(
      onNavigateToAdd: () => setState(() => _selectedIndex = 2),
      onNavigateToTrack: () => setState(() => _selectedIndex = 1),
    ),
    const TrackScreen(),
    AddEntryScreen(
      onSaved: (_) => setState(() => _selectedIndex = 0),
    ),
    const GoalsScreen(),
    const AlertsScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Track',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: 'Goals',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications_rounded),
              label: 'Alerts',
            ),
          ],
        ),
      );
}
