import 'package:flutter/material.dart';

import '../screens/alerts_screen.dart';
import '../screens/decode_screen.dart';
import '../screens/enrichment_screen.dart';
import '../screens/home_screen.dart';
import '../screens/track_screen.dart';
import '../state/catchat_controller.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final alertCount = controller.actionableAlertCount;
        final pages = <Widget>[
          HomeScreen(controller: controller),
          const DecodeScreen(),
          TrackScreen(controller: controller),
          AlertsScreen(controller: controller),
          EnrichmentScreen(controller: controller),
        ];

        return Scaffold(
          body: IndexedStack(
            index: controller.selectedTabIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.selectedTabIndex,
            onDestinationSelected: controller.setSelectedTab,
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.hearing_outlined),
                selectedIcon: Icon(Icons.hearing_rounded),
                label: 'Decode',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today_rounded),
                label: 'Track',
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: alertCount,
                  isLabelVisible: alertCount > 0,
                  child: const Icon(Icons.health_and_safety_outlined),
                ),
                selectedIcon: Badge.count(
                  count: alertCount,
                  isLabelVisible: alertCount > 0,
                  child: const Icon(Icons.health_and_safety_rounded),
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.toys_outlined),
                selectedIcon: Icon(Icons.toys_rounded),
                label: 'Play',
              ),
            ],
          ),
        );
      },
    );
  }
}
