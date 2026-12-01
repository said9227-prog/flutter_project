import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/labels.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/interpretation.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import 'range_tile.dart';

/// Reference interval database with filters and laboratory-specific intervals.
class ReferenceRangesScreen extends ConsumerStatefulWidget {
  const ReferenceRangesScreen({super.key});

  @override
  ConsumerState<ReferenceRangesScreen> createState() => _ReferenceRangesScreenState();
}

class _ReferenceRangesScreenState extends ConsumerState<ReferenceRangesScreen> {
  String _query = '';
  RangeKind? _kind;
  String _ageGroup = 'all';
  String _sex = 'all';

  Future<void> _editCustom(String analyteKey, String defaultUnit, CustomInterval? existing) async {
    final minC = TextEditingController(text: existing?.min?.toString() ?? '');
    final maxC = TextEditingController(text: existing?.max?.toString() ?? '');
    final unitC = TextEditingController(text: existing?.unit ?? defaultUnit);
    final labelC = TextEditingController(text: existing?.label ?? '');
    String? error;
    final saved = await showDialog<CustomInterval>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(ctx.tr('lab_interval_title')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: minC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: fieldDecoration(ctx, label: ctx.tr('minimum')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: maxC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: fieldDecoration(ctx, label: ctx.tr('maximum')),
                ),
                const SizedBox(height: 10),
                TextField(controller: unitC, decoration: fieldDecoration(ctx, label: ctx.tr('unit'))),
                const SizedBox(height: 10),
                TextField(controller: labelC, decoration: fieldDecoration(ctx, label: ctx.tr('lab_name_optional'))),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('cancel'))),
            FilledButton(
              onPressed: () {
                final min = parseNumber(minC.text);
                final max = parseNumber(maxC.text);
                if (min == null && max == null) {
                  setLocal(() => error = ctx.tr('err_enter_limit'));
                  return;
                }
                if (min != null && max != null && min > max) {
                  setLocal(() => error = ctx.tr('err_min_gt_max'));
                  return;
                }
                if (unitC.text.trim().isEmpty) {
                  setLocal(() => error = ctx.tr('err_unit_required'));
                  return;
                }
                Navigator.pop(
                  ctx,
                  CustomInterval(
                    analyteKey: analyteKey,
                    min: min,
                    max: max,
                    unit: unitC.text.trim(),
                    label: labelC.text.trim(),
                  ),
                );
              },
              child: Text(ctx.tr('save')),
            ),
          ],
        ),
      ),
    );
    if (saved != null) {
      await ref.read(customIntervalsProvider.notifier).upsert(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final custom = ref.watch(customIntervalsProvider);
    final cs = Theme.of(context).colorScheme;
    final q = normalizeText(_query);

    bool matches(ReferenceRange r) {
      if (_kind != null && r.kind != _kind) return false;
      if (_ageGroup != 'all' && r.ageGroup != _ageGroup) return false;
      if (_sex != 'all' && r.sex != _sex && r.sex != 'any') return false;
      if (q.isEmpty) return true;
      final t = repo.testById(r.testId);
      final hay = normalizeText(
        '${t?.name.ar ?? ''} ${t?.name.en ?? ''} ${t?.abbreviation ?? ''} ${r.analyte ?? ''}',
      );
      return hay.contains(q);
    }

    final byTest = <String, List<ReferenceRange>>{};
    for (final r in repo.ranges) {
      if (matches(r)) byTest.putIfAbsent(r.testId, () => []).add(r);
    }

    return PageScaffold(
      title: context.tr('reference_ranges'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const NoticeBanner(text: kRangeWarning, icon: Icons.warning_amber_rounded),
          ExpandableSection(
            title: context.tr('range_kinds'),
            icon: Icons.rule,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final k in RangeKind.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KindBadge(k),
                        const SizedBox(height: 4),
                        BiText(rangeKindExplanation(k), style: const TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          TextField(
            key: const Key('rangesSearchField'),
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
            runSpacing: 4,
            children: [
              ChoiceChip(
                label: Text(context.tr('all')),
                selected: _kind == null,
                onSelected: (_) => setState(() => _kind = null),
              ),
              for (final k in RangeKind.values)
                ChoiceChip(
                  label: Text(context.bi(rangeKindLabel(k))),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final g in ['all', ...kAgeGroups.keys.where((k) => k != 'all')])
                ChoiceChip(
                  label: Text(g == 'all' ? context.tr('all_ages') : context.bi(kAgeGroups[g])),
                  selected: _ageGroup == g,
                  onSelected: (_) => setState(() => _ageGroup = g),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final s in ['all', 'M', 'F'])
                ChoiceChip(
                  label: Text(s == 'all' ? context.tr('any_sex') : context.bi(sexLabel(s))),
                  selected: _sex == s,
                  onSelected: (_) => setState(() => _sex = s),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (byTest.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(context.tr('no_results'))),
            ),
          for (final entry in byTest.entries) ...[
            Builder(builder: (context) {
              final test = repo.testById(entry.key);
              final analyteKeys = <String, String>{};
              for (final r in entry.value) {
                analyteKeys.putIfAbsent(r.analyteKey, () => r.unit);
              }
              return Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: test == null ? null : () => context.push('/test/${test.id}'),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              test == null ? entry.key : '${context.bi(test.name)} (${test.abbreviation})',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: cs.primary),
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                    for (final e in analyteKeys.entries)
                      Builder(builder: (context) {
                        CustomInterval? existing;
                        for (final c in custom) {
                          if (c.analyteKey == e.key) existing = c;
                        }
                        final label = e.key.contains(':') ? e.key.split(':').last : context.tr('my_lab_interval');
                        return Row(
                          children: [
                            Expanded(
                              child: Text(
                                existing == null
                                    ? '${context.tr('my_lab_interval')}: ${context.tr('not_set')}'
                                    : '$label: ${existing.min ?? '–'} – ${existing.max ?? '–'} ${existing.unit}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _editCustom(e.key, e.value, existing),
                              child: Text(existing == null ? context.tr('add') : context.tr('edit')),
                            ),
                            if (existing != null)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20),
                                onPressed: () =>
                                    ref.read(customIntervalsProvider.notifier).remove(e.key),
                              ),
                          ],
                        );
                      }),
                  ],
                ),
              );
            }),
            for (final r in entry.value) RangeTile(r),
          ],
        ],
      ),
    );
  }
}
