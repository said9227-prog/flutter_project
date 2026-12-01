import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import '../reference_ranges/range_tile.dart';

/// Section groups (keys from [kTestSectionOrder]) shown as expandable cards.
const List<(String, List<String>)> _groups = [
  ('section_prep', ['preparation', 'fasting', 'volume', 'collection']),
  ('section_handling', ['handling', 'storage', 'stability', 'transport', 'processing']),
  ('section_significance', ['significance', 'high', 'low']),
  ('section_factors', ['factors', 'errors']),
];

/// Detailed test page with expandable sections.
class TestDetailScreen extends ConsumerStatefulWidget {
  const TestDetailScreen({super.key, required this.testId});

  final String testId;

  @override
  ConsumerState<TestDetailScreen> createState() => _TestDetailScreenState();
}

class _TestDetailScreenState extends ConsumerState<TestDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(recentTestsProvider.notifier).view(widget.testId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final test = repo.testById(widget.testId);
    if (test == null) {
      return PageScaffold(
        title: context.tr('nav_tests'),
        body: EmptyState(message: context.tr('not_found')),
      );
    }
    final isFavorite = ref.watch(favoritesProvider).contains(test.id);
    final dept = repo.departmentById(test.departmentId);
    final specimen = repo.specimenById(test.specimenId);
    final tube = repo.tubeById(test.tubeId);
    final ranges = repo.rangesForTest(test.id);
    final sources = repo.sourcesFor(test.sourceIds);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;

    return PageScaffold(
      title: test.abbreviation,
      actions: [
        IconButton(
          key: const Key('favoriteButton'),
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.pinkAccent : null,
          ),
          onPressed: () => ref.read(favoritesProvider.notifier).toggle(test.id),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.bi(test.name),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  // Show the other language as a secondary title.
                  context.isAr ? test.name.en : test.name.ar,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(test.status),
                    if (dept != null)
                      ActionChip(
                        label: Text(context.bi(dept.name)),
                        onPressed: () => context.push('/department/${dept.id}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const NoticeBanner(),
          ExpandableSection(
            title: context.tr('section_overview'),
            icon: Icons.info_outline,
            initiallyExpanded: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(label: context.tr('clinical_purpose'), value: BiText(test.purpose)),
                InfoRow(label: context.tr('what_measures'), value: BiText(test.measures)),
                InfoRow(label: context.tr('methodology'), value: PlainText(test.method)),
                InfoRow(label: context.tr('units'), value: PlainText(test.units)),
              ],
            ),
          ),
          ExpandableSection(
            title: context.tr('section_specimen_tube'),
            icon: Icons.bloodtype_outlined,
            initiallyExpanded: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  label: context.tr('specimen_type'),
                  value: specimen == null
                      ? const PlainText(null)
                      : TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => context.push('/specimens'),
                          child: Text(context.bi(specimen.name)),
                        ),
                ),
                InfoRow(
                  label: context.tr('collection_tube'),
                  value: tube == null
                      ? Text(context.tr('no_tube_required'))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                TubeDot(Color(tube.capColor)),
                                const SizedBox(width: 8),
                                Expanded(child: Text(context.bi(tube.name))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${context.tr('additive')}: ${context.bi(tube.additive)}',
                              style: const TextStyle(fontSize: 12.5, height: 1.5),
                            ),
                            TextButton.icon(
                              key: const Key('viewTube3dButton'),
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                              icon: const Icon(Icons.view_in_ar, size: 18),
                              label: Text(context.tr('view_in_3d')),
                              onPressed: () {
                                ref.read(selectedTubeProvider.notifier).select(tube.id);
                                context.go('/tubes');
                              },
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          for (final g in _groups)
            ExpandableSection(
              title: context.tr(g.$1),
              icon: Icons.article_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final key in g.$2)
                    InfoRow(
                      label: context.bi(kSectionLabels[key]),
                      value: BiText(test.sections[key]),
                    ),
                ],
              ),
            ),
          ExpandableSection(
            title: context.tr('section_ranges'),
            icon: Icons.straighten,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NoticeBanner(text: kRangeWarning, icon: Icons.warning_amber_rounded),
                if (ranges.isEmpty)
                  Text(kNotVerified, style: const TextStyle(fontStyle: FontStyle.italic))
                else
                  for (final r in ranges) RangeTile(r),
              ],
            ),
          ),
          if (test.related.isNotEmpty)
            ExpandableSection(
              title: context.tr('related_tests'),
              icon: Icons.link,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final id in test.related)
                    if (repo.testById(id) != null)
                      ActionChip(
                        label: Text(repo.testById(id)!.abbreviation),
                        onPressed: () => context.push('/test/$id'),
                      ),
                ],
              ),
            ),
          ExpandableSection(
            title: context.tr('section_sources'),
            icon: Icons.menu_book_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  label: context.tr('last_reviewed'),
                  value: Text(formatDate(test.lastReviewed, lang)),
                ),
                InfoRow(
                  label: context.tr('verification_status'),
                  value: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StatusBadge(test.status),
                  ),
                ),
                if (sources.isEmpty)
                  const PlainText(null)
                else
                  for (final s in sources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.organization, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(s.documentTitle, style: const TextStyle(fontSize: 12.5)),
                          if (s.url != null)
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: SelectableText(
                                s.url!,
                                style: TextStyle(fontSize: 12, color: cs.primary),
                              ),
                            ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
