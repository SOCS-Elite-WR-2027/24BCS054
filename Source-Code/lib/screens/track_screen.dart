import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';
import '../state/catchat_controller.dart';
import '../widgets/log_entry_card.dart';
import '../widgets/log_entry_sheet.dart';
import '../widgets/weekly_pattern_chart.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  DateTime _selectedDay = AppDateUtils.startOfDay(DateTime.now());
  CareLogType? _filterType;
  CareLogType _chartType = CareLogType.play;

  bool get _isToday => AppDateUtils.isSameDay(_selectedDay, DateTime.now());

  void _shiftDay(int deltaDays) {
    final next = _selectedDay.add(Duration(days: deltaDays));
    final today = AppDateUtils.startOfDay(DateTime.now());
    if (next.isAfter(today)) return;
    setState(() => _selectedDay = next);
  }

  Future<void> _openCreateSheet({CareLogType type = CareLogType.play}) async {
    final entry = await showLogEntrySheet(
      context,
      initialType: type,
      defaultDate: _selectedDay,
    );
    if (entry == null) return;
    await widget.controller.addLog(entry);
    if (!mounted) return;
    setState(() => _selectedDay = AppDateUtils.startOfDay(entry.timestamp));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged ${entry.type.label.toLowerCase()} entry.')),
    );
  }

  Future<void> _openEditSheet(CareLogEntry existing) async {
    final updated = await showLogEntrySheet(context, existing: existing);
    if (updated == null) return;
    await widget.controller.updateLog(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry updated.')),
    );
  }

  Future<void> _deleteEntry(CareLogEntry entry) async {
    final removed = await widget.controller.deleteLog(entry.id);
    if (removed == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted ${removed.headline}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.restoreLog(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final dayLogs = widget.controller.logsForDay(
          _selectedDay,
          type: _filterType,
        );
        final playMinutes = widget.controller.playMinutesForDay(_selectedDay);
        final mealsCount = widget.controller.mealsCountForDay(_selectedDay);
        final litterCount = widget.controller.litterVisitsForDay(_selectedDay);
        final chartValues = widget.controller.dailyTotalsForLastDays(
          _chartType,
          days: 7,
          endDate: _selectedDay,
        );
        final chartGoal = switch (_chartType) {
          CareLogType.play => widget.controller.profile.targetPlayMinutesPerDay,
          CareLogType.feeding => widget.controller.profile.targetMealsPerDay,
          CareLogType.litter =>
            widget.controller.profile.targetLitterVisitsPerDay,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Track'),
            actions: <Widget>[
              if (!_isToday)
                TextButton(
                  onPressed: () => setState(
                    () => _selectedDay = AppDateUtils.startOfDay(DateTime.now()),
                  ),
                  child: const Text('Today'),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreateSheet(type: _filterType ?? CareLogType.play),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log Event'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
              children: <Widget>[
                // Day switcher
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Previous day',
                          onPressed: () => _shiftDay(-1),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              Text(
                                AppDateUtils.relativeDayLabel(_selectedDay),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                AppDateUtils.formatShortDate(_selectedDay),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next day',
                          onPressed: _isToday ? null : () => _shiftDay(1),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Quick-log buttons
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _QuickLogButton(
                        label: 'Play',
                        value: '$playMinutes min',
                        icon: Icons.sports_tennis_rounded,
                        color: status.accent,
                        background: status.accentContainer,
                        onTap: () => _openCreateSheet(type: CareLogType.play),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickLogButton(
                        label: 'Feeding',
                        value: '$mealsCount logged',
                        icon: Icons.restaurant_rounded,
                        color: status.normal,
                        background: status.normalContainer,
                        onTap: () => _openCreateSheet(type: CareLogType.feeding),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickLogButton(
                        label: 'Litter',
                        value: '$litterCount logged',
                        icon: Icons.cleaning_services_rounded,
                        color: colors.primary,
                        background: colors.primaryContainer,
                        onTap: () => _openCreateSheet(type: CareLogType.litter),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 7-day bar chart
                WeeklyPatternChart(
                  type: _chartType,
                  values: chartValues,
                  goalValue: chartGoal,
                  endDate: _selectedDay,
                  onTypeChanged: (next) => setState(() => _chartType = next),
                ),
                const SizedBox(height: 16),

                // Filter chips
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Daily Timeline',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${dayLogs.length} ${dayLogs.length == 1 ? 'entry' : 'entries'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    FilterChip(
                      label: const Text('All'),
                      selected: _filterType == null,
                      onSelected: (_) => setState(() => _filterType = null),
                    ),
                    ...CareLogType.values.map((type) {
                      return FilterChip(
                        label: Text(type.label),
                        selected: _filterType == type,
                        onSelected: (_) => setState(
                          () => _filterType = _filterType == type ? null : type,
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),

                if (dayLogs.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.pets_rounded,
                            size: 38,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No logs for ${AppDateUtils.relativeDayLabel(_selectedDay)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap a quick tile above or Log Event to record play, meals, or litter-box habits.',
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
                  ...dayLogs.map(
                    (entry) => LogEntryCard(
                      entry: entry,
                      onTap: () => _openEditSheet(entry),
                      onDelete: () => _deleteEntry(entry),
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

class _QuickLogButton extends StatelessWidget {
  const _QuickLogButton({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                '+ $label',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
