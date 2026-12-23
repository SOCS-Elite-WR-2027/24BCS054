import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/enrichment_idea.dart';
import '../state/catchat_controller.dart';
import 'enrichment_card.dart';

Future<void> showEnrichmentDetailSheet(
  BuildContext context, {
  required EnrichmentIdea idea,
  required CatChatController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => EnrichmentDetailSheet(
      idea: idea,
      controller: controller,
    ),
  );
}

class EnrichmentDetailSheet extends StatefulWidget {
  const EnrichmentDetailSheet({
    super.key,
    required this.idea,
    required this.controller,
  });

  final EnrichmentIdea idea;
  final CatChatController controller;

  @override
  State<EnrichmentDetailSheet> createState() => _EnrichmentDetailSheetState();
}

class _EnrichmentDetailSheetState extends State<EnrichmentDetailSheet> {
  final Set<int> _checkedMaterials = <int>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final idea = widget.idea;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isFavorite = widget.controller.isIdeaFavorite(idea.id);
        final timesCompleted = widget.controller.ideaTimesCompleted(idea.id);

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    Chip(
                      avatar: Icon(
                        enrichmentCategoryIcon(idea.category),
                        size: 16,
                        color: colors.primary,
                      ),
                      label: Text(idea.category.label),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      label: Text(idea.difficulty.label),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      label: Text('${idea.durationMinutes} min setup'),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      label: Text(idea.energyLevel.label),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        idea.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                      onPressed: () =>
                          widget.controller.toggleIdeaFavorite(idea.id),
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite
                            ? status.accent
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  idea.summary,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                if (timesCompleted > 0) ...<Widget>[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status.normalContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tried $timesCompleted ${timesCompleted == 1 ? 'time' : 'times'}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: status.normal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Materials Needed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: List<Widget>.generate(idea.materials.length, (i) {
                      final checked = _checkedMaterials.contains(i);
                      return CheckboxListTile(
                        dense: true,
                        value: checked,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          idea.materials[i],
                          style: TextStyle(
                            decoration:
                                checked ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        onChanged: (_) {
                          setState(() {
                            if (checked) {
                              _checkedMaterials.remove(i);
                            } else {
                              _checkedMaterials.add(i);
                            }
                          });
                        },
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Step-by-Step Instructions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ...List<Widget>.generate(idea.steps.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: colors.primaryContainer,
                              child: Text(
                                '${i + 1}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                idea.steps[i],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Card(
                  color: status.watchContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.shield_outlined,
                          color: status.watch,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Safety tip',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: status.watch,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                idea.safetyTip,
                                style: theme.textTheme.bodySmall?.copyWith(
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
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await widget.controller.markIdeaTried(idea.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Marked "${idea.title}" as tried!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Mark Tried'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}
