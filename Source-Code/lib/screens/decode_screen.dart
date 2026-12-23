import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/body_language_seed.dart';
import '../data/litter_habits_seed.dart';
import '../data/meow_decoder_seed.dart';
import '../models/guide_item.dart';
import '../widgets/guide_detail_sheet.dart';
import '../widgets/guide_item_card.dart';

class DecodeScreen extends StatefulWidget {
  const DecodeScreen({super.key});

  @override
  State<DecodeScreen> createState() => _DecodeScreenState();
}

class _DecodeScreenState extends State<DecodeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  GuideSeverity? _selectedSeverity;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<GuideItem> _filterItems(List<GuideItem> source) {
    return source.where((item) {
      final matchesSeverity =
          _selectedSeverity == null || item.severity == _selectedSeverity;
      return matchesSeverity && item.matchesQuery(_query);
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedSeverity = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    final bodyFiltered = _filterItems(bodyLanguageSeed);
    final meowFiltered = _filterItems(meowDecoderSeed);
    final litterFiltered = _filterItems(litterHabitsSeed);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Decode'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Tab>[
            Tab(text: 'Body Language'),
            Tab(text: 'Meows'),
            Tab(text: 'Litter Habits'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search tail, purr, yowl, blood, hiding...',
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
                    selected: _selectedSeverity == null,
                    onSelected: (_) => setState(() => _selectedSeverity = null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Normal'),
                    selected: _selectedSeverity == GuideSeverity.normal,
                    selectedColor: status.normalContainer,
                    onSelected: (_) => setState(
                      () => _selectedSeverity =
                          _selectedSeverity == GuideSeverity.normal
                              ? null
                              : GuideSeverity.normal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Watch'),
                    selected: _selectedSeverity == GuideSeverity.watch,
                    selectedColor: status.watchContainer,
                    onSelected: (_) => setState(
                      () => _selectedSeverity =
                          _selectedSeverity == GuideSeverity.watch
                              ? null
                              : GuideSeverity.watch,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Urgent'),
                    selected: _selectedSeverity == GuideSeverity.urgent,
                    selectedColor: status.urgentContainer,
                    onSelected: (_) => setState(
                      () => _selectedSeverity =
                          _selectedSeverity == GuideSeverity.urgent
                              ? null
                              : GuideSeverity.urgent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: <Widget>[
                  _GuideListView(
                    items: bodyFiltered,
                    totalCount: bodyLanguageSeed.length,
                    onClearFilters: _clearFilters,
                  ),
                  _GuideListView(
                    items: meowFiltered,
                    totalCount: meowDecoderSeed.length,
                    onClearFilters: _clearFilters,
                  ),
                  _GuideListView(
                    items: litterFiltered,
                    totalCount: litterHabitsSeed.length,
                    onClearFilters: _clearFilters,
                    headerBanner: Card(
                      color: status.urgentContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.emergency_outlined,
                              color: status.urgent,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Straining with no urine, visible blood, or 24h+ without output needs prompt veterinary care.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _GuideListView extends StatelessWidget {
  const _GuideListView({
    required this.items,
    required this.totalCount,
    required this.onClearFilters,
    this.headerBanner,
  });

  final List<GuideItem> items;
  final int totalCount;
  final VoidCallback onClearFilters;
  final Widget? headerBanner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.search_off_rounded,
                size: 44,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'No matching cues found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Try another keyword or clear your filters.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Clear filters'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      itemCount: items.length + 1 + (headerBanner != null ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        var cursor = index;
        if (headerBanner != null) {
          if (cursor == 0) return headerBanner!;
          cursor -= 1;
        }
        if (cursor == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(
              'Showing ${items.length} of $totalCount guides • Tap any card for details',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          );
        }
        final item = items[cursor - 1];
        return GuideItemCard(
          item: item,
          onTap: () => showGuideDetailSheet(context, item),
        );
      },
    );
  }
}
