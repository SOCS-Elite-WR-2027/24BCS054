import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../state/catchat_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late int _ageYears;
  late bool _isIndoor;
  late int _playTarget;
  late int _mealsTarget;
  late int _litterTarget;

  int _currentPage = 0;
  bool _isSaving = false;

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
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int page) async {
    await _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    await widget.controller.completeOnboarding(
      name: _nameController.text.trim(),
      ageYears: _ageYears,
      isIndoor: _isIndoor,
      targetPlayMinutesPerDay: _playTarget,
      targetMealsPerDay: _mealsTarget,
      targetLitterVisitsPerDay: _litterTarget,
    );
    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.pets_rounded, color: colors.primary),
                      const SizedBox(width: 8),
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: List<Widget>.generate(2, (index) {
                      final active = _currentPage == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: active ? 24 : 8,
                        decoration: BoxDecoration(
                          color: active
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: <Widget>[
                  _WelcomePage(onNext: () => _goToPage(1)),
                  _CatSetupPage(
                    formKey: _formKey,
                    nameController: _nameController,
                    ageYears: _ageYears,
                    isIndoor: _isIndoor,
                    playTarget: _playTarget,
                    mealsTarget: _mealsTarget,
                    litterTarget: _litterTarget,
                    isSaving: _isSaving,
                    onAgeChanged: (value) => setState(() => _ageYears = value),
                    onIndoorChanged: (value) =>
                        setState(() => _isIndoor = value),
                    onPlayTargetChanged: (value) =>
                        setState(() => _playTarget = value),
                    onMealsTargetChanged: (value) =>
                        setState(() => _mealsTarget = value),
                    onLitterTargetChanged: (value) =>
                        setState(() => _litterTarget = value),
                    onBack: () => _goToPage(0),
                    onSubmit: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.pets_rounded,
                        size: 48,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppConstants.appTagline,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _FeatureTile(
                icon: Icons.hearing_rounded,
                title: 'Decode Cues & Meows',
                subtitle:
                    'Translate tail positions, ear tilts, vocalizations, and litter habits.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.calendar_today_rounded,
                title: 'Track Daily Routines',
                subtitle:
                    'Log play sessions, meals, and litter-box visits offline in seconds.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.health_and_safety_outlined,
                title: 'Spot Changes Early',
                subtitle:
                    'Flag unusual pattern shifts that may mean your cat needs a vet check.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.toys_outlined,
                title: 'Indoor DIY Enrichment',
                subtitle:
                    'Keep indoor cats active with safe homemade toys and puzzle games.',
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Set Up Your Cat'),
              ),
              const SizedBox(height: 10),
              Text(
                '100% offline — your cat’s data stays right on this device.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colors.onSecondaryContainer, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatSetupPage extends StatelessWidget {
  const _CatSetupPage({
    required this.formKey,
    required this.nameController,
    required this.ageYears,
    required this.isIndoor,
    required this.playTarget,
    required this.mealsTarget,
    required this.litterTarget,
    required this.isSaving,
    required this.onAgeChanged,
    required this.onIndoorChanged,
    required this.onPlayTargetChanged,
    required this.onMealsTargetChanged,
    required this.onLitterTargetChanged,
    required this.onBack,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final int ageYears;
  final bool isIndoor;
  final int playTarget;
  final int mealsTarget;
  final int litterTarget;
  final bool isSaving;
  final ValueChanged<int> onAgeChanged;
  final ValueChanged<bool> onIndoorChanged;
  final ValueChanged<int> onPlayTargetChanged;
  final ValueChanged<int> onMealsTargetChanged;
  final ValueChanged<int> onLitterTargetChanged;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Meet your cat',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'We’ll use these targets as a calm starting baseline. You can update them anytime in Settings.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Cat’s name',
                    hintText: 'e.g. Miso, Luna, Oliver',
                    prefixIcon: Icon(Icons.pets_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your cat’s name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Age',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              ageYears == 0
                                  ? 'Kitten (< 1 yr)'
                                  : '$ageYears ${ageYears == 1 ? 'year' : 'years'}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: ageYears.toDouble(),
                          min: 0,
                          max: 20,
                          divisions: 20,
                          onChanged: (v) => onAgeChanged(v.round()),
                        ),
                        const Divider(height: 24),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Indoor cat'),
                          subtitle: const Text(
                            'Prioritize indoor enrichment and DIY play ideas',
                          ),
                          value: isIndoor,
                          onChanged: onIndoorChanged,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Daily Baseline Targets',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _StepperRow(
                          label: 'Playtime',
                          valueText: '$playTarget min',
                          onDecrement: playTarget > 10
                              ? () => onPlayTargetChanged(playTarget - 5)
                              : null,
                          onIncrement: playTarget < 90
                              ? () => onPlayTargetChanged(playTarget + 5)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        _StepperRow(
                          label: 'Meals per day',
                          valueText: '$mealsTarget',
                          onDecrement: mealsTarget > 1
                              ? () => onMealsTargetChanged(mealsTarget - 1)
                              : null,
                          onIncrement: mealsTarget < 6
                              ? () => onMealsTargetChanged(mealsTarget + 1)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        _StepperRow(
                          label: 'Litter visits per day',
                          valueText: '$litterTarget',
                          onDecrement: litterTarget > 1
                              ? () => onLitterTargetChanged(litterTarget - 1)
                              : null,
                          onIncrement: litterTarget < 8
                              ? () => onLitterTargetChanged(litterTarget + 1)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: isSaving ? null : onBack,
                      child: const Text('Back'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: isSaving ? null : onSubmit,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(isSaving ? 'Saving...' : 'Start CatChat'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueText;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(label, style: theme.textTheme.bodyMedium),
        ),
        IconButton.outlined(
          onPressed: onDecrement,
          icon: const Icon(Icons.remove_rounded, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 66,
          child: Text(
            valueText,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton.outlined(
          onPressed: onIncrement,
          icon: const Icon(Icons.add_rounded, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
