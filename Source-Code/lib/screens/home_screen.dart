import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/wellness_alert.dart';
import '../state/catchat_controller.dart';
import '../widgets/summary_metric_card.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final profile = controller.profile;
    final catName = controller.catDisplayName;
    final todayPlay = controller.todayPlayMinutes;
    final todayMeals = controller.todayMealsCount;
    final todayLitter = controller.todayLitterVisitsCount;
    final playProgress = profile.targetPlayMinutesPerDay == 0
        ? 0.0
        : todayPlay / profile.targetPlayMinutesPerDay;
    final mealsProgress = profile.targetMealsPerDay == 0
        ? 0.0
        : todayMeals / profile.targetMealsPerDay;
    final litterProgress = profile.targetLitterVisitsPerDay == 0
        ? 0.0
        : todayLitter / profile.targetLitterVisitsPerDay;
    final topAlert = controller.topActionableAlert;
    final actionableCount = controller.actionableAlertCount;
    final Color alertColor = topAlert == null
        ? status.normal
        : (topAlert.severity == AlertSeverity.urgent
            ? status.urgent
            : status.watch);
    final Color alertBg = topAlert == null
        ? status.normalContainer
        : (topAlert.severity == AlertSeverity.urgent
            ? status.urgentContainer
            : status.watchContainer);
    final IconData alertIcon = topAlert == null
        ? Icons.verified_user_outlined
        : (topAlert.severity == AlertSeverity.urgent
            ? Icons.local_hospital_outlined
            : Icons.visibility_outlined);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Icon(Icons.pets_rounded, color: colors.primary, size: 24),
            const SizedBox(width: 8),
            const Text(AppConstants.appName),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings & Cat Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            // Warm greeting hero card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Hello, $catName’s human!',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Track daily routines, decode subtle cues, and keep $catName curious and healthy.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            _HeroBadge(
                              icon: profile.isIndoor
                                  ? Icons.home_outlined
                                  : Icons.park_outlined,
                              label: profile.isIndoor ? 'Indoor cat' : 'Outdoor access',
                            ),
                            _HeroBadge(
                              icon: Icons.cake_outlined,
                              label: profile.ageYears == 0
                                  ? 'Kitten (<1 yr)'
                                  : '${profile.ageYears} yr${profile.ageYears == 1 ? '' : 's'}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colors.surface,
                    child: Icon(
                      Icons.pets_rounded,
                      size: 32,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text(
              'Today’s Wellness Snapshot',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Play',
                    valueText: '$todayPlay min',
                    targetText: 'Goal ${profile.targetPlayMinutesPerDay} min',
                    progress: playProgress,
                    icon: Icons.sports_tennis_rounded,
                    iconColor: status.accent,
                    iconBackground: status.accentContainer,
                    onTap: () => controller.setSelectedTab(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Feeding',
                    valueText: '$todayMeals',
                    targetText: 'Goal ${profile.targetMealsPerDay} meals',
                    progress: mealsProgress,
                    icon: Icons.restaurant_rounded,
                    iconColor: status.normal,
                    iconBackground: status.normalContainer,
                    onTap: () => controller.setSelectedTab(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryMetricCard(
                    label: 'Litter',
                    valueText: '$todayLitter',
                    targetText: 'Goal ${profile.targetLitterVisitsPerDay} visits',
                    progress: litterProgress,
                    icon: Icons.cleaning_services_rounded,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    onTap: () => controller.setSelectedTab(2),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            // Wellness status banner (links to Alerts tab)
            Card(
              color: alertBg,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => controller.setSelectedTab(3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        alertIcon,
                        color: alertColor,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              topAlert == null
                                  ? 'Patterns look steady'
                                  : topAlert.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: alertColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              topAlert == null
                                  ? 'Tap to view wellness notes. ${controller.logs.length} ${controller.logs.length == 1 ? 'log' : 'logs'} recorded so far.'
                                  : (actionableCount > 1
                                      ? '$actionableCount active notes — tap for calm next steps and vet guidance.'
                                      : 'Tap for baseline details and calm next steps.'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: alertColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            Text(
              'Explore CatChat',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _QuickActionCard(
              icon: Icons.hearing_rounded,
              iconColor: colors.primary,
              iconBg: colors.primaryContainer,
              title: 'Decode Body Language & Meows',
              subtitle: 'Look up tail, ear, purr, and litter-box signals.',
              onTap: () => controller.setSelectedTab(1),
            ),
            const SizedBox(height: 10),
            _QuickActionCard(
              icon: Icons.add_chart_rounded,
              iconColor: status.normal,
              iconBg: status.normalContainer,
              title: 'Log Play, Meals & Litter Visits',
              subtitle: 'Build a daily pattern to catch subtle health shifts.',
              onTap: () => controller.setSelectedTab(2),
            ),
            const SizedBox(height: 10),
            _QuickActionCard(
              icon: Icons.toys_outlined,
              iconColor: status.accent,
              iconBg: status.accentContainer,
              title:
                  'Featured DIY Idea: ${controller.featuredEnrichmentIdea.title}',
              subtitle:
                  '${controller.featuredEnrichmentIdea.category.label} • ${controller.featuredEnrichmentIdea.durationMinutes} min — ${controller.featuredEnrichmentIdea.summary}',
              onTap: () => controller.setSelectedTab(4),
            ),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                AppConstants.vetDisclaimer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surface.withAlpha(200),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
