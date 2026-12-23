import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';

Future<CareLogEntry?> showLogEntrySheet(
  BuildContext context, {
  CareLogEntry? existing,
  CareLogType initialType = CareLogType.play,
  DateTime? defaultDate,
}) {
  return showModalBottomSheet<CareLogEntry>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: LogEntrySheet(
        existing: existing,
        initialType: initialType,
        defaultDate: defaultDate,
      ),
    ),
  );
}

class LogEntrySheet extends StatefulWidget {
  const LogEntrySheet({
    super.key,
    this.existing,
    this.initialType = CareLogType.play,
    this.defaultDate,
  });

  final CareLogEntry? existing;
  final CareLogType initialType;
  final DateTime? defaultDate;

  @override
  State<LogEntrySheet> createState() => _LogEntrySheetState();
}

class _LogEntrySheetState extends State<LogEntrySheet> {
  static const List<int> _playPresets = <int>[5, 10, 15, 20, 30, 45];
  static const List<String> _portionOptions = <String>[
    'Small',
    'Normal',
    'Large',
    'Snack',
  ];

  late CareLogType _type;
  late DateTime _timestamp;
  late int _durationMinutes;
  late String _amountLabel;
  late AppetiteLevel _appetiteLevel;
  late LitterStatus _litterStatus;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final now = DateTime.now();
    final baseDate = widget.defaultDate ?? now;

    _type = existing?.type ?? widget.initialType;
    _timestamp = existing?.timestamp ??
        DateTime(
          baseDate.year,
          baseDate.month,
          baseDate.day,
          now.hour,
          now.minute,
        );
    _durationMinutes = existing?.durationMinutes ?? 15;
    _amountLabel = existing?.amountLabel ?? 'Normal';
    _appetiteLevel = existing?.appetiteLevel ?? AppetiteLevel.normal;
    _litterStatus = existing?.litterStatus ?? LitterStatus.normal;
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null) return;
    setState(() {
      _timestamp = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _timestamp.hour,
        _timestamp.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_timestamp),
    );
    if (picked == null) return;
    setState(() {
      _timestamp = DateTime(
        _timestamp.year,
        _timestamp.month,
        _timestamp.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _save() {
    final entry = CareLogEntry(
      id: widget.existing?.id ??
          'log_${DateTime.now().microsecondsSinceEpoch}',
      type: _type,
      timestamp: _timestamp,
      durationMinutes: _type == CareLogType.play ? _durationMinutes : null,
      amountLabel: _type == CareLogType.feeding ? _amountLabel : null,
      appetiteLevel: _type == CareLogType.feeding ? _appetiteLevel : null,
      litterStatus: _type == CareLogType.litter ? _litterStatus : null,
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final isEditing = widget.existing != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            isEditing ? 'Edit Log Entry' : 'Quick Log',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<CareLogType>(
            segments: const <ButtonSegment<CareLogType>>[
              ButtonSegment<CareLogType>(
                value: CareLogType.play,
                icon: Icon(Icons.sports_tennis_rounded),
                label: Text('Play'),
              ),
              ButtonSegment<CareLogType>(
                value: CareLogType.feeding,
                icon: Icon(Icons.restaurant_rounded),
                label: Text('Feeding'),
              ),
              ButtonSegment<CareLogType>(
                value: CareLogType.litter,
                icon: Icon(Icons.cleaning_services_rounded),
                label: Text('Litter'),
              ),
            ],
            selected: <CareLogType>{_type},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                setState(() => _type = selection.first);
              }
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(AppDateUtils.relativeDayLabel(_timestamp)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time_rounded, size: 18),
                  label: Text(AppDateUtils.formatTime(_timestamp)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_type == CareLogType.play) ...<Widget>[
            Text(
              'Duration: $_durationMinutes min',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _playPresets.map((minutes) {
                return ChoiceChip(
                  label: Text('$minutes min'),
                  selected: _durationMinutes == minutes,
                  onSelected: (_) => setState(() => _durationMinutes = minutes),
                );
              }).toList(),
            ),
            Slider(
              value: _durationMinutes.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              label: '$_durationMinutes min',
              onChanged: (value) =>
                  setState(() => _durationMinutes = value.round()),
            ),
          ] else if (_type == CareLogType.feeding) ...<Widget>[
            Text(
              'Portion size',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _portionOptions.map((option) {
                return ChoiceChip(
                  label: Text(option),
                  selected: _amountLabel == option,
                  onSelected: (_) => setState(() => _amountLabel = option),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              'Appetite',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: AppetiteLevel.values.map((level) {
                return ChoiceChip(
                  label: Text(level.label),
                  selected: _appetiteLevel == level,
                  selectedColor:
                      level.isWatch ? status.watchContainer : null,
                  onSelected: (_) => setState(() => _appetiteLevel = level),
                );
              }).toList(),
            ),
          ] else ...<Widget>[
            Text(
              'Litter observation',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: LitterStatus.values.map((option) {
                return ChoiceChip(
                  label: Text(option.label),
                  selected: _litterStatus == option,
                  selectedColor: option.isUrgent
                      ? status.urgentContainer
                      : (option.isWatch ? status.watchContainer : null),
                  onSelected: (_) => setState(() => _litterStatus = option),
                );
              }).toList(),
            ),
            if (_litterStatus.isUrgent) ...<Widget>[
              const SizedBox(height: 10),
              Card(
                color: status.urgentContainer,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.warning_amber_rounded, color: status.urgent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Straining or blood in the litter box needs prompt veterinary evaluation.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'e.g. Chased wand toy, wet food, unusual odor...',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(isEditing ? 'Update Entry' : 'Save Entry'),
          ),
        ],
      ),
    );
  }
}
