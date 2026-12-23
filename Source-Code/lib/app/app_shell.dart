import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../state/catchat_controller.dart';
import '../widgets/milestone_placeholder_view.dart';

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
        final pages = <Widget>[
          HomeScreen(controller: controller),
          MilestonePlaceholderView(
            title: 'Decode',
            milestoneTag: 'Coming in Milestone 2',
            icon: Icons.hearing_rounded,
            description:
                'Understand your cat’s body language, meow types, and litter-box cues with an offline reference guide.',
            highlights: const <String>[
              'Body language cues (tail, ears, eyes, posture, purring)',
              'Meow decoder with context and suggested responses',
              'Litter-habit guide distinguishing normal vs urgent signs',
            ],
            onBackToHome: () => controller.setSelectedTab(0),
          ),
          MilestonePlaceholderView(
            title: 'Track',
            milestoneTag: 'Coming in Milestone 3',
            icon: Icons.calendar_today_rounded,
            description:
                'Log daily play sessions, feeding routines, and litter-box visits to spot patterns over time.',
            highlights: const <String>[
              'Quick add/edit/delete forms for play, meals, and litter',
              'Live updates to Home wellness snapshot cards',
              '7-day visual pattern chart for spotting shifts',
            ],
            onBackToHome: () => controller.setSelectedTab(0),
          ),
          MilestonePlaceholderView(
            title: 'Alerts',
            milestoneTag: 'Coming in Milestone 4',
            icon: Icons.health_and_safety_outlined,
            description:
                'Automatic wellness flags compare recent days against your cat’s normal baseline to highlight potential illness early.',
            highlights: const <String>[
              'Baseline vs recent comparisons for play, eating, and litter',
              'Urgent symptom callouts (straining, blood, skipped meals)',
              'Acknowledgeable cards paired with vet-visit guidance',
            ],
            onBackToHome: () => controller.setSelectedTab(0),
          ),
          MilestonePlaceholderView(
            title: 'Play',
            milestoneTag: 'Coming in Milestone 5',
            icon: Icons.toys_outlined,
            description:
                'Browse indoor enrichment ideas and safe DIY toys using simple household items.',
            highlights: const <String>[
              'DIY wand toys, cardboard puzzles, and sensory games',
              'Filter by difficulty, time, and materials at home',
              'Favorites list and “Mark Tried” enrichment tracker',
            ],
            onBackToHome: () => controller.setSelectedTab(0),
          ),
        ];

        return Scaffold(
          body: IndexedStack(
            index: controller.selectedTabIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.selectedTabIndex,
            onDestinationSelected: controller.setSelectedTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.hearing_outlined),
                selectedIcon: Icon(Icons.hearing_rounded),
                label: 'Decode',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today_rounded),
                label: 'Track',
              ),
              NavigationDestination(
                icon: Icon(Icons.health_and_safety_outlined),
                selectedIcon: Icon(Icons.health_and_safety_rounded),
                label: 'Alerts',
              ),
              NavigationDestination(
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
