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

/// Specimen collection and handling guide.
class SpecimensScreen extends ConsumerStatefulWidget {
  const SpecimensScreen({super.key});

  @override
  ConsumerState<SpecimensScreen> createState() => _SpecimensScreenState();
}

class _SpecimensScreenState extends ConsumerState<SpecimensScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final q = normalizeText(_query);
    final list = repo.specimens.where((s) {
      if (q.isEmpty) return true;
      return normalizeText('${s.name.ar} ${s.name.en} ${s.container.en} ${s.container.ar}').contains(q);
    }).toList();

    return PageScaffold(
      title: context.tr('specimen_guide'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: fieldDecoration(
              context,
              hint: context.tr('search_specimens_hint'),
              prefix: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty) EmptyState(message: context.tr('no_results')),
          for (final s in list)
            ExpandableSection(
              key: Key('specimen_${s.id}'),
              title: context.bi(s.name),
              icon: iconFor(s.icon),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(label: context.tr('collection_container'), value: BiText(s.container)),
                  InfoRow(label: context.tr('collection_method'), value: BiText(s.method)),
                  InfoRow(label: context.tr('required_volume'), value: BiText(s.volume)),
                  InfoRow(label: context.tr('transport'), value: BiText(s.transport)),
                  InfoRow(label: context.tr('storage'), value: BiText(s.storage)),
                  InfoRow(label: context.tr('stability'), value: BiText(s.stability)),
                  InfoRow(label: context.tr('rejection_criteria'), value: BiText(s.rejection)),
                  if (s.testIds.isNotEmpty)
                    InfoRow(
                      label: context.tr('related_tests'),
                      value: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final id in s.testIds)
                            if (repo.testById(id) != null)
                              ActionChip(
                                label: Text(repo.testById(id)!.abbreviation),
                                onPressed: () => context.push('/test/$id'),
                              ),
                        ],
                      ),
                    ),
                  InfoRow(
                    label: context.tr('section_sources'),
                    value: Text(
                      repo.sourcesFor(s.sourceIds).map((x) => x.organization).join(' · '),
                      style: const TextStyle(fontSize: 12.5, height: 1.5),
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
