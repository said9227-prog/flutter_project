import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import 'test_tile.dart';

/// Returns the tests matching the text query and filters.
List<LabTest> filterTests(
  List<LabTest> tests, {
  String query = '',
  String? departmentId,
  bool onlyFavorites = false,
  bool onlyPopular = false,
  Set<String> favorites = const {},
}) {
  final q = normalizeText(query);
  return tests.where((t) {
    if (departmentId != null && t.departmentId != departmentId) return false;
    if (onlyFavorites && !favorites.contains(t.id)) return false;
    if (onlyPopular && !t.popular) return false;
    if (q.isEmpty) return true;
    final hay = normalizeText(
      '${t.name.ar} ${t.name.en} ${t.abbreviation} ${t.synonyms.join(' ')}',
    );
    return q.split(' ').every(hay.contains);
  }).toList();
}

/// Tests tab: searchable, filterable list of all tests.
class TestsScreen extends ConsumerStatefulWidget {
  const TestsScreen({super.key});

  @override
  ConsumerState<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends ConsumerState<TestsScreen> {
  String _query = '';
  String? _departmentId;
  bool _onlyFavorites = false;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final favorites = ref.watch(favoritesProvider);
    final results = filterTests(
      repo.tests,
      query: _query,
      departmentId: _departmentId,
      onlyFavorites: _onlyFavorites,
      favorites: favorites,
    );
    return PageScaffold(
      title: context.tr('nav_tests'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('testsSearchField'),
              onChanged: (v) => setState(() => _query = v),
              decoration: fieldDecoration(
                context,
                hint: context.tr('search_tests_hint'),
                prefix: const Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(context.tr('favorites')),
                    avatar: const Icon(Icons.favorite, size: 16),
                    selected: _onlyFavorites,
                    onSelected: (v) => setState(() => _onlyFavorites = v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(context.tr('all')),
                    selected: _departmentId == null,
                    onSelected: (_) => setState(() => _departmentId = null),
                  ),
                ),
                for (final d in repo.departments)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(context.bi(d.name)),
                      selected: _departmentId == d.id,
                      onSelected: (_) => setState(() => _departmentId = d.id),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${results.length} ${context.tr('tests_count')}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(message: context.tr('no_results'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: results.length,
                    itemBuilder: (context, i) => TestTile(test: results[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
