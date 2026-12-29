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
    final provider = context.watch<BudgetProvider>();
    final themeMode = provider.themeMode;

    return MaterialApp(
      title: 'BudgetFlow',
      debugShowCheckedModeBanner: false,
      theme: BudgetFlowTheme.light,
      darkTheme: BudgetFlowTheme.dark,
      themeMode: themeMode,
      initialRoute: homeRoute,
      routes: <String, WidgetBuilder>{
        homeRoute: (_) => provider.isLoading
            ? const _StartupLoadingScreen()
            : const BudgetFlowShell(),
        splitBillRoute: (_) => const SplitBillScreen(),
      },
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 44,
              color: colors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('BudgetFlow', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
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
  Widget build(BuildContext context) {
    final unreadAlerts = context.watch<BudgetProvider>().activeAlertCount;

    return Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: <NavigationDestination>[
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Track',
            ),
            const NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Add',
            ),
            const NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: 'Goals',
            ),
            NavigationDestination(
              icon: unreadAlerts > 0
                  ? Badge.count(
                      count: unreadAlerts,
                      child: const Icon(Icons.notifications_outlined),
                    )
                  : const Icon(Icons.notifications_outlined),
              selectedIcon: unreadAlerts > 0
                  ? Badge.count(
                      count: unreadAlerts,
                      child: const Icon(Icons.notifications_rounded),
                    )
                  : const Icon(Icons.notifications_rounded),
              label: 'Alerts',
            ),
          ],
        ),
      );
  }
}
