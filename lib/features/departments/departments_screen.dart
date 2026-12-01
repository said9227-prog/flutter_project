import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/bi.dart';
import '../../core/utils/icon_map.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import '../tests/test_tile.dart';
import '../tests/tests_screen.dart';

/// All 15 laboratory departments with search.
class DepartmentsScreen extends ConsumerStatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  ConsumerState<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends ConsumerState<DepartmentsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final cs = Theme.of(context).colorScheme;
    final q = normalizeText(_query);
    final list = repo.departments.where((d) {
      if (q.isEmpty) return true;
      return normalizeText('${d.name.ar} ${d.name.en} ${d.description.ar} ${d.description.en}')
          .contains(q);
    }).toList();
    return PageScaffold(
      title: context.tr('departments'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: fieldDecoration(
                context,
                hint: context.tr('search_departments_hint'),
                prefix: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(message: context.tr('no_results'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final d = list[i];
                      final count = repo.testsForDepartment(d.id).length;
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        onTap: () => context.push('/department/${d.id}'),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(iconFor(d.icon), color: cs.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.bi(d.name),
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.bi(d.description),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5, height: 1.5),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '$count ${context.tr('tests_count')}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// One department: description, specimens, tubes and its tests (with filters).
class DepartmentDetailScreen extends ConsumerStatefulWidget {
  const DepartmentDetailScreen({super.key, required this.departmentId});

  final String departmentId;

  @override
  ConsumerState<DepartmentDetailScreen> createState() => _DepartmentDetailScreenState();
}

class _DepartmentDetailScreenState extends ConsumerState<DepartmentDetailScreen> {
  String _query = '';
  bool _popular = false;
  bool _favorites = false;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final favorites = ref.watch(favoritesProvider);
    final dept = repo.departmentById(widget.departmentId);
    if (dept == null) {
      return PageScaffold(
        title: context.tr('departments'),
        body: EmptyState(message: context.tr('not_found')),
      );
    }
    final cs = Theme.of(context).colorScheme;
    final all = repo.testsForDepartment(dept.id);
    final tests = filterTests(
      all,
      query: _query,
      onlyPopular: _popular,
      onlyFavorites: _favorites,
      favorites: favorites,
    );
    final specimens = [
      for (final id in dept.specimenIds)
        if (repo.specimenById(id) != null) repo.specimenById(id)!,
    ];
    final tubes = [
      for (final id in dept.tubeIds)
        if (repo.tubeById(id) != null) repo.tubeById(id)!,
    ];

    return PageScaffold(
      title: context.bi(dept.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(iconFor(dept.icon), color: cs.primary, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${all.length} ${context.tr('tests_count')}',
                        style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(context.bi(dept.description), style: const TextStyle(height: 1.6)),
                if (specimens.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    context.tr('related_specimens'),
                    style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final s in specimens)
                        ActionChip(
                          label: Text(context.bi(s.name)),
                          onPressed: () => context.push('/specimens'),
                        ),
                    ],
                  ),
                ],
                if (tubes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    context.tr('related_tubes'),
                    style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final t in tubes)
                        ActionChip(
                          avatar: TubeDot(Color(t.capColor), size: 16),
                          label: Text(context.bi(t.name)),
                          onPressed: () {
                            ref.read(selectedTubeProvider.notifier).select(t.id);
                            context.go('/tubes');
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: fieldDecoration(
              context,
              hint: context.tr('search_tests_hint'),
              prefix: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: Text(context.tr('popular_tests')),
                selected: _popular,
                onSelected: (v) => setState(() => _popular = v),
              ),
              FilterChip(
                label: Text(context.tr('favorites')),
                selected: _favorites,
                onSelected: (v) => setState(() => _favorites = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tests.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(context.tr('no_results'))),
            )
          else
            for (final t in tests) TestTile(test: t),
        ],
      ),
    );
  }
}
