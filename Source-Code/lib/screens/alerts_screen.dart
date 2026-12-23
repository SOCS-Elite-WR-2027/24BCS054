import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/wellness_alert.dart';
import '../state/catchat_controller.dart';
import '../widgets/alert_card.dart';

enum _AlertFilter {
  active('Active'),
  all('All'),
  urgent('Contact Vet'),
  watch('Monitor'),
  reviewed('Reviewed');

  const _AlertFilter(this.label);
  final String label;
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.active;

  List<WellnessAlert> _applyFilter(List<WellnessAlert> all) {
    return switch (_filter) {
      _AlertFilter.active => all.where((a) => !a.acknowledged).toList(),
      _AlertFilter.all => all,
      _AlertFilter.urgent =>
        all.where((a) => a.severity == AlertSeverity.urgent).toList(),
      _AlertFilter.watch =>
        all.where((a) => a.severity == AlertSeverity.watch).toList(),
      _AlertFilter.reviewed => all.where((a) => a.acknowledged).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allAlerts = widget.controller.activeAlerts;
        final filtered = _applyFilter(allAlerts);
        final urgentCount = allAlerts
            .where((a) => a.severity == AlertSeverity.urgent && !a.acknowledged)
            .length;
        final watchCount = allAlerts
            .where((a) => a.severity == AlertSeverity.watch && !a.acknowledged)
            .length;

        final hasUrgent = urgentCount > 0;
        final hasWatch = watchCount > 0;

        final summaryColor = hasUrgent
            ? status.urgent
            : (hasWatch ? status.watch : status.normal);
        final summaryBg = hasUrgent
            ? status.urgentContainer
            : (hasWatch ? status.watchContainer : status.normalContainer);
        final summaryTitle = hasUrgent
            ? '$urgentCount ${urgentCount == 1 ? 'sign' : 'signs'} to check with a vet'
            : (hasWatch
                ? '$watchCount ${watchCount == 1 ? 'pattern' : 'patterns'} to monitor calmly'
                : 'Patterns look steady');
        final summaryBody = hasUrgent
            ? 'Double-check logged details below and contact your veterinarian promptly if symptoms are really happening.'
            : (hasWatch
                ? 'Small day-to-day shifts are common. Keep logging over the next 24–48 hours to spot trends early.'
                : 'No unusual changes detected in your logged play, feeding, or litter-box routines.');

        return Scaffold(
          appBar: AppBar(title: const Text('Wellness Alerts')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: <Widget>[
                Card(
                  color: summaryBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          hasUrgent
                              ? Icons.local_hospital_outlined
                              : (hasWatch
                                  ? Icons.visibility_outlined
                                  : Icons.verified_user_outlined),
                          color: summaryColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                summaryTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: summaryColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                summaryBody,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _AlertFilter.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final option = _AlertFilter.values[index];
                      return FilterChip(
                        label: Text(option.label),
                        selected: _filter == option,
                        onSelected: (_) => setState(() => _filter = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.spa_outlined,
                            size: 38,
                            color: colors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Nothing in "${_filter.label}"',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Keep logging daily routines to keep your cat’s wellness baseline fresh.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (alert) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AlertCard(
                        alert: alert,
                        onToggleAcknowledge: () =>
                            widget.controller.toggleAlertAcknowledged(alert.id),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.medical_information_outlined,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'When to call a vet promptly',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const _ChecklistItem(
                          text: 'Straining in the litter box with little or no urine output.',
                        ),
                        const _ChecklistItem(
                          text: 'Visible blood in urine or stool, or crying while using the box.',
                        ),
                        const _ChecklistItem(
                          text: 'Refusing food completely for 24 hours or hiding/lethargy.',
                        ),
                        const _ChecklistItem(
                          text: 'Open-mouth breathing or repeated vomiting.',
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppConstants.vetDisclaimer,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Icon(
              Icons.circle,
              size: 6,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
