import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';

class WeeklyPatternChart extends StatelessWidget {
  const WeeklyPatternChart({
    super.key,
    required this.type,
    required this.values,
    required this.goalValue,
    required this.onTypeChanged,
    this.endDate,
  });

  final CareLogType type;
  final List<int> values;
  final int goalValue;
  final ValueChanged<CareLogType> onTypeChanged;
  final DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final days = AppDateUtils.lastNDays(values.length, endDate: endDate);

    final barColor = switch (type) {
      CareLogType.play => status.accent,
      CareLogType.feeding => status.normal,
      CareLogType.litter => colors.primary,
    };
    final unitSuffix = type == CareLogType.play ? 'm' : '';
    final maxVal = values.fold<int>(
      goalValue < 1 ? 1 : goalValue,
      (current, item) => item > current ? item : current,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '7-Day Pattern',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Goal: $goalValue${type == CareLogType.play ? ' min' : ''}/day',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: CareLogType.values.map((option) {
                final selected = option == type;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) => onTypeChanged(option),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List<Widget>.generate(values.length, (index) {
                  final value = values[index];
                  final ratio = maxVal == 0 ? 0.0 : value / maxVal;
                  final barHeight = value == 0 ? 4.0 : (14.0 + ratio * 58.0);
                  final isToday = index == values.length - 1;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            '$value$unitSuffix',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight:
                                  isToday ? FontWeight.w800 : FontWeight.w500,
                              color: isToday
                                  ? colors.onSurface
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            height: barHeight,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: value == 0
                                  ? colors.surfaceContainerHighest.withAlpha(140)
                                  : (isToday
                                      ? barColor
                                      : barColor.withAlpha(175)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppDateUtils.shortWeekday(days[index]),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight:
                                  isToday ? FontWeight.w800 : FontWeight.w500,
                              color: isToday
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
