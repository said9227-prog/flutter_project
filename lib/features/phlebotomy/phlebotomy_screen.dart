import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/icon_map.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// Educational phlebotomy module (not an institutional procedure).
class PhlebotomyScreen extends ConsumerWidget {
  const PhlebotomyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final cs = Theme.of(context).colorScheme;
    final sources = repo.sourcesFor(const ['who_phleb', 'clsi']);

    return PageScaffold(
      title: context.tr('phlebotomy_guide'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const NoticeBanner(text: kEducationalNote, icon: Icons.school_outlined),
          for (final topic in repo.phlebotomy)
            ExpandableSection(
              key: Key('topic_${topic.id}'),
              title: context.bi(topic.title),
              icon: iconFor(topic.icon),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BiText(topic.intro, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  for (var i = 0; i < topic.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: cs.primary.withValues(alpha: 0.18),
                            foregroundColor: cs.primary,
                            child: Text('${i + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: BiText(topic.steps[i])),
                        ],
                      ),
                    ),
                  if (topic.id == 'order_of_draw')
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.format_list_numbered),
                      label: Text(context.tr('order_of_draw')),
                      onPressed: () => context.push('/order-of-draw'),
                    ),
                ],
              ),
            ),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('section_sources'), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                for (final s in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${s.organization} — ${s.documentTitle}', style: const TextStyle(fontSize: 12.5)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
