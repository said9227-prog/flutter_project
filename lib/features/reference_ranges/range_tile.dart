import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/labels.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// Human readable interval text, e.g. "13.5 – 17.5 g/dL" or "≤ 200 mg/dL".
String formatRange(ReferenceRange r) {
  final unit = r.unit.isEmpty ? '' : ' ${r.unit}';
  String n(double v) => formatNumber(v, maxDecimals: 3);
  if (r.min == null && r.max == null) return r.text ?? kNotVerified;
  if (r.min != null && r.max != null) return '${n(r.min!)} – ${n(r.max!)}$unit';
  if (r.max != null) return '≤ ${n(r.max!)}$unit';
  return '≥ ${n(r.min!)}$unit';
}

/// Card describing one reference record with its context and source.
class RangeTile extends ConsumerWidget {
  const RangeTile(this.range, {super.key});

  final ReferenceRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final source = repo.sourceById(range.sourceId);
    final cs = Theme.of(context).colorScheme;
    final context1 = <String>[
      if (range.analyte != null) range.analyte!,
      context.bi(kAgeGroups[range.ageGroup]),
      context.bi(sexLabel(range.sex)),
      if (range.pregnancy) context.tr('pregnancy'),
      range.specimen,
      if (range.method != null) range.method!,
    ].where((s) => s.isNotEmpty).join(' · ');

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [KindBadge(range.kind), StatusBadge(range.status)],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                formatRange(range),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(context1, style: const TextStyle(fontSize: 12.5, height: 1.5)),
          if (range.population != null) ...[
            const SizedBox(height: 6),
            BiText(range.population, style: const TextStyle(fontSize: 12.5)),
          ],
          if (range.note != null) ...[
            const SizedBox(height: 6),
            BiText(range.note, style: const TextStyle(fontSize: 12.5)),
          ],
          const SizedBox(height: 8),
          Text(
            '${context.tr('source')}: ${source?.organization ?? kNotVerified} · ${context.tr('last_reviewed')}: ${formatDate(range.lastReviewed, Localizations.localeOf(context).languageCode)}',
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
