import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/enrichment_seed.dart';
import '../models/enrichment_idea.dart';
import '../state/catchat_controller.dart';
import '../widgets/enrichment_card.dart';
import '../widgets/enrichment_detail_sheet.dart';

class EnrichmentScreen extends StatefulWidget {
  const EnrichmentScreen({
    super.key,
    required this.controller,
  });

  final CatChatController controller;

  @override
  State<EnrichmentScreen> createState() => _EnrichmentScreenState();
}

class _EnrichmentScreenState extends State<EnrichmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  EnrichmentCategory? _selectedCategory;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
      _favoritesOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final filtered = enrichmentSeed.where((idea) {
          final matchesCategory =
              _selectedCategory == null || idea.category == _selectedCategory;
          final matchesFavorite =
              !_favoritesOnly || widget.controller.isIdeaFavorite(idea.id);
          return matchesCategory &&
              matchesFavorite &&
              idea.matchesQuery(_query);
        }).toList();

        final favoriteCount = widget.controller.favoriteIdeaCount;
        final totalTried = widget.controller.totalEnrichmentCompleted;

        return Scaffold(
          appBar: AppBar(title: const Text('DIY Play & Enrichment')),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatBadge(
                          icon: Icons.favorite_rounded,
                          color: status.accent,
                          background: status.accentContainer,
                          label: '$favoriteCount saved',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatBadge(
                          icon: Icons.check_circle_outline_rounded,
                          color: status.normal,
                          background: status.normalContainer,
                          label: '$totalTried sessions tried',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search cardboard, puzzle, sock, window...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: <Widget>[
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null && !_favoritesOnly,
                        onSelected: (_) => setState(() {
                          _selectedCategory = null;
                          _favoritesOnly = false;
                        }),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        avatar: Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: _favoritesOnly
                              ? status.accent
                              : colors.onSurfaceVariant,
                        ),
                        label: const Text('Favorites'),
                        selected: _favoritesOnly,
                        selectedColor: status.accentContainer,
                        onSelected: (selected) =>
                            setState(() => _favoritesOnly = selected),
                      ),
                      ...EnrichmentCategory.values.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: FilterChip(
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            onSelected: (_) => setState(
                              () => _selectedCategory =
                                  _selectedCategory == category
                                      ? null
                                      : category,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.toys_outlined,
                                  size: 42,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No DIY ideas match',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Try a different keyword or reset your filters.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: _clearFilters,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Clear filters'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                          itemCount: filtered.length + 1,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  'Showing ${filtered.length} of ${enrichmentSeed.length} low-cost ideas • Tap for steps & safety tips',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              );
                            }
                            final idea = filtered[index - 1];
                            return EnrichmentCard(
                              idea: idea,
                              isFavorite:
                                  widget.controller.isIdeaFavorite(idea.id),
                              timesCompleted:
                                  widget.controller.ideaTimesCompleted(idea.id),
                              onTap: () => showEnrichmentDetailSheet(
                                context,
                                idea: idea,
                                controller: widget.controller,
                              ),
                              onToggleFavorite: () => widget.controller
                                  .toggleIdeaFavorite(idea.id),
                            );
                          },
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

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.icon,
    required this.color,
    required this.background,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
