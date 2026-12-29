import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/smart_alert.dart';
import '../providers/budget_provider.dart';
import '../theme/theme.dart';
import '../widgets/empty_state.dart';

enum _AlertFilter { active, dismissed }

/// Smart Alerts screen dynamically generating offline student alerts for
/// low Safe-to-Spend, high spending categories, pending IOUs, and stash milestones.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.active;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    final allAlerts = provider.generateSmartAlerts();
    final activeAlerts = allAlerts.where((a) => !a.isDismissed).toList();
    final dismissedAlerts = allAlerts.where((a) => a.isDismissed).toList();
    final visible =
        _filter == _AlertFilter.active ? activeAlerts : dismissedAlerts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          if (_filter == _AlertFilter.active && activeAlerts.isNotEmpty)
            TextButton(
              onPressed: () =>
                  provider.dismissAlerts(activeAlerts.map((a) => a.id)),
              child: const Text('Mark all read'),
            )
          else if (_filter == _AlertFilter.dismissed &&
              dismissedAlerts.isNotEmpty)
            TextButton(
              onPressed: provider.restoreAllAlerts,
              child: const Text('Restore all'),
            ),
          IconButton(
            tooltip: theme.brightness == Brightness.dark
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () => provider.setThemeMode(
              theme.brightness == Brightness.dark
                  ? ThemeMode.light
                  : ThemeMode.dark,
            ),
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 20,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.loadFromStorage(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              AppSpacing.xxl,
            ),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm + 2),
                        decoration: BoxDecoration(
                          color: activeAlerts.isEmpty
                              ? colors.successContainer
                              : colors.warningContainer,
                          borderRadius: AppRadii.input,
                        ),
                        child: Icon(
                          activeAlerts.isEmpty
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_rounded,
                          color: activeAlerts.isEmpty
                              ? colors.success
                              : colors.warning,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              !provider.alertsEnabled
                                  ? 'Smart alerts paused'
                                  : activeAlerts.isEmpty
                                      ? 'All caught up'
                                      : '${activeAlerts.length} unread ${activeAlerts.length == 1 ? 'alert' : 'alerts'}',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'Computed offline from your balance, spending, IOUs & stashes.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: provider.alertsEnabled,
                        onChanged: provider.setAlertsEnabled,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  ChoiceChip(
                    label: Text('Unread (${activeAlerts.length})'),
                    selected: _filter == _AlertFilter.active,
                    onSelected: (_) =>
                        setState(() => _filter = _AlertFilter.active),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text('Dismissed (${dismissedAlerts.length})'),
                    selected: _filter == _AlertFilter.dismissed,
                    onSelected: (_) =>
                        setState(() => _filter = _AlertFilter.dismissed),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: !provider.alertsEnabled
                    ? const EmptyStateCard(
                        key: ValueKey<String>('alerts_paused'),
                        icon: Icons.notifications_off_outlined,
                        title: 'Alerts are turned off',
                        message:
                            'Toggle the switch above anytime to re-enable offline budget reminders.',
                      )
                    : visible.isEmpty
                        ? EmptyStateCard(
                            key: ValueKey<String>('alerts_empty_${_filter.name}'),
                            icon: _filter == _AlertFilter.active
                                ? Icons.check_circle_outline_rounded
                                : Icons.inbox_outlined,
                            iconColor: _filter == _AlertFilter.active
                                ? colors.success
                                : colors.mutedText,
                            iconContainerColor: _filter == _AlertFilter.active
                                ? colors.successContainer
                                : colors.cardMuted,
                            title: _filter == _AlertFilter.active
                                ? 'All clear — no smart alerts right now.'
                                : 'No dismissed alerts.',
                            message: _filter == _AlertFilter.active
                                ? 'Add spending entries, split bills, or savings stashes to receive smart insights.'
                                : 'Alerts you mark as read appear here so you can restore them anytime.',
                            secondaryLabel:
                                _filter == _AlertFilter.active &&
                                        provider.transactions.isEmpty
                                    ? 'Load Demo Data'
                                    : null,
                            onSecondary:
                                _filter == _AlertFilter.active &&
                                        provider.transactions.isEmpty
                                    ? () => provider.loadSampleData()
                                    : null,
                          )
                        : Column(
                            key: ValueKey<String>(
                              'alerts_list_${_filter.name}_${visible.length}',
                            ),
                            children: [
                              for (final alert in visible) ...[
                                _SmartAlertCard(
                                  alert: alert,
                                  onDismiss: () =>
                                      provider.dismissAlert(alert.id),
                                  onRestore: () =>
                                      provider.restoreAlert(alert.id),
                                ),
                                const SizedBox(height: AppSpacing.sm + 2),
                              ],
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmartAlertCard extends StatelessWidget {
  const _SmartAlertCard({
    required this.alert,
    required this.onDismiss,
    required this.onRestore,
  });

  final SmartAlert alert;
  final VoidCallback onDismiss;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;

    final Color accent;
    final Color container;
    final IconData icon;

    switch (alert.severity) {
      case SmartAlertSeverity.critical:
        accent = colors.danger;
        container = colors.dangerContainer;
        icon = Icons.error_outline_rounded;
      case SmartAlertSeverity.warning:
        accent = colors.warning;
        container = colors.warningContainer;
        icon = Icons.warning_amber_rounded;
      case SmartAlertSeverity.info:
        accent = colors.stashAccent;
        container = colors.stashContainer;
        icon = Icons.info_outline_rounded;
      case SmartAlertSeverity.success:
        accent = colors.success;
        container = colors.successContainer;
        icon = Icons.celebration_outlined;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: container,
                    borderRadius: AppRadii.input,
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (alert.route != null && alert.actionLabel != null)
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(alert.route!),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text(alert.actionLabel!),
                  ),
                const Spacer(),
                if (alert.isDismissed)
                  TextButton.icon(
                    onPressed: onRestore,
                    icon: const Icon(Icons.restore_rounded, size: 16),
                    label: const Text('Restore'),
                  )
                else
                  TextButton.icon(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Mark read'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
