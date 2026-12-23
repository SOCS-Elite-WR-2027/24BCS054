import 'package:flutter/material.dart';

import '../state/catchat_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _ageYears;
  late bool _isIndoor;
  late int _playTarget;
  late int _mealsTarget;
  late int _litterTarget;

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.profile;
    _nameController = TextEditingController(text: profile.name);
    _ageYears = profile.ageYears;
    _isIndoor = profile.isIndoor;
    _playTarget = profile.targetPlayMinutesPerDay;
    _mealsTarget = profile.targetMealsPerDay;
    _litterTarget = profile.targetLitterVisitsPerDay;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final updated = widget.controller.profile.copyWith(
      name: _nameController.text.trim(),
      ageYears: _ageYears,
      isIndoor: _isIndoor,
      targetPlayMinutesPerDay: _playTarget,
      targetMealsPerDay: _mealsTarget,
      targetLitterVisitsPerDay: _litterTarget,
    );
    await widget.controller.updateProfile(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cat profile saved locally.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Profile')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text(
                    'Appearance',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Theme Mode',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<ThemeMode>(
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_outlined),
                                label: Text('Light'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto_outlined),
                                label: Text('System'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_outlined),
                                label: Text('Dark'),
                              ),
                            ],
                            selected: <ThemeMode>{widget.controller.themeMode},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                widget.controller.setThemeMode(selection.first);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Cat Profile & Daily Goals',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Cat’s name',
                              prefixIcon: Icon(Icons.pets_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter a name for your cat';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              const Text('Age (years)'),
                              Text(
                                _ageYears == 0 ? '< 1 yr' : '$_ageYears yrs',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _ageYears.toDouble(),
                            min: 0,
                            max: 20,
                            divisions: 20,
                            onChanged: (v) =>
                                setState(() => _ageYears = v.round()),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Indoor cat'),
                            value: _isIndoor,
                            onChanged: (value) =>
                                setState(() => _isIndoor = value),
                          ),
                          const Divider(height: 20),
                          _TargetDropdownRow(
                            label: 'Play goal (minutes/day)',
                            value: _playTarget,
                            options: const <int>[10, 15, 20, 25, 30, 45, 60],
                            onChanged: (v) => setState(() => _playTarget = v),
                          ),
                          const SizedBox(height: 10),
                          _TargetDropdownRow(
                            label: 'Meals per day',
                            value: _mealsTarget,
                            options: const <int>[1, 2, 3, 4, 5, 6],
                            onChanged: (v) => setState(() => _mealsTarget = v),
                          ),
                          const SizedBox(height: 10),
                          _TargetDropdownRow(
                            label: 'Litter visits per day',
                            value: _litterTarget,
                            options: const <int>[1, 2, 3, 4, 5, 6, 7, 8],
                            onChanged: (v) => setState(() => _litterTarget = v),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: _saveProfile,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save Changes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await widget.controller.resetOnboarding();
                      navigator.pop();
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Re-run Onboarding'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TargetDropdownRow extends StatelessWidget {
  const _TargetDropdownRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = options.contains(value) ? value : options.first;
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        DropdownButton<int>(
          value: safeValue,
          items: options
              .map(
                (v) => DropdownMenuItem<int>(
                  value: v,
                  child: Text('$v'),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
