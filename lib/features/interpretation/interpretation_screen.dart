import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/interpretation.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// Result interpretation tool: compares a result with a selected interval.
/// It never diagnoses; it only reports the position relative to the interval.
class InterpretationScreen extends ConsumerStatefulWidget {
  const InterpretationScreen({super.key, this.initialTestId});

  final String? initialTestId;

  @override
  ConsumerState<InterpretationScreen> createState() => _InterpretationScreenState();
}

class _InterpretationScreenState extends ConsumerState<InterpretationScreen> {
  LabTest? _test;
  String? _analyteKey;
  final _value = TextEditingController();
  final _unit = TextEditingController();
  final _age = TextEditingController();
  final _contextNote = TextEditingController();
  AgeUnit _ageUnit = AgeUnit.years;
  String _sex = 'M';
  bool _pregnant = false;
  String? _intervalId;

  final Map<String, String> _errors = {};
  InterpretationOutcome? _outcome;
  String? _noteText;

  @override
  void initState() {
    super.initState();
    final id = widget.initialTestId;
    if (id != null) {
      final t = ref.read(labRepositoryProvider).testById(id);
      if (t != null) _selectTest(t);
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _unit.dispose();
    _age.dispose();
    _contextNote.dispose();
    super.dispose();
  }

  List<ReferenceRange> _numericRanges(LabTest t) => ref
      .read(labRepositoryProvider)
      .rangesForTest(t.id)
      .where((r) => r.min != null || r.max != null)
      .toList();

  List<String> _analyteKeys(LabTest t) {
    final keys = <String>[];
    for (final r in _numericRanges(t)) {
      if (!keys.contains(r.analyteKey)) keys.add(r.analyteKey);
    }
    return keys;
  }

  void _selectTest(LabTest t) {
    _test = t;
    final keys = _analyteKeys(t);
    _analyteKey = keys.isEmpty ? null : keys.first;
    _afterAnalyteChange();
    _outcome = null;
  }

  void _afterAnalyteChange() {
    final t = _test;
    final key = _analyteKey;
    if (t == null || key == null) return;
    final r = _numericRanges(t).firstWhere((r) => r.analyteKey == key);
    _unit.text = r.unit;
    _intervalId = null;
    _outcome = null;
  }

  double? get _ageYears {
    final v = parseNumber(_age.text);
    if (v == null || v < 0 || v > kMaxAgeYears * 12) return null;
    final years = ageToYears(v, _ageUnit);
    return years > kMaxAgeYears ? null : years;
  }

  List<IntervalOption> _options() {
    final t = _test;
    final key = _analyteKey;
    final age = _ageYears;
    if (t == null || key == null || age == null) return const [];
    return InterpretationEngine.optionsFor(
      ranges: _numericRanges(t),
      analyteKey: key,
      ageYears: age,
      sex: _sex,
      pregnant: _sex == 'F' && _pregnant,
      custom: ref.read(customIntervalsProvider),
    );
  }

  void _interpret() {
    final errors = <String, String>{};
    String? note;
    InterpretationOutcome? outcome;

    final t = _test;
    final key = _analyteKey;
    if (t == null || key == null) {
      errors['test'] = context.tr('err_select_test');
    }
    final value = parseNumber(_value.text);
    if (value == null) {
      errors['value'] = context.tr('err_value_number');
    } else if (value < 0) {
      errors['value'] = context.tr('err_value_negative');
    }
    if (_unit.text.trim().isEmpty) errors['unit'] = context.tr('err_unit_required');
    final ageRaw = parseNumber(_age.text);
    if (ageRaw == null) {
      errors['age'] = context.tr('err_age_number');
    } else if (_ageYears == null) {
      errors['age'] = context.tr('err_age_range');
    }

    if (errors.isEmpty && t != null && key != null && value != null) {
      final options = _options();
      if (options.isEmpty) {
        errors['interval'] = context.tr('err_no_interval');
      } else {
        final chosen = options.firstWhere(
          (o) => o.id == _intervalId,
          orElse: () => options.first,
        );
        _intervalId = chosen.id;
        try {
          outcome = InterpretationEngine.interpret(
            value: value,
            unit: _unit.text,
            interval: chosen,
            analyteKey: key,
          );
        } on InterpretationException catch (e) {
          errors['unit'] = context.bi(e.message);
        }
      }
    }
    if (_contextNote.text.trim().isNotEmpty) note = _contextNote.text.trim();

    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _outcome = outcome;
      _noteText = note;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    ref.watch(customIntervalsProvider);
    final tests = repo.testsWithRanges;
    final options = _options();
    final analyteKeys = _test == null ? <String>[] : _analyteKeys(_test!);
    final selectedOption = options.isEmpty
        ? null
        : options.firstWhere((o) => o.id == _intervalId, orElse: () => options.first);

    return PageScaffold(
      title: context.tr('interpretation'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const NoticeBanner(
            text: Bi(
              'تقارن هذه الأداة النتيجة بفترة محددة فقط. لا تُشخّص الأمراض، والنتيجة خارج الفترة ليست تشخيصاً مؤكداً.',
              'This tool only compares a result with a selected interval. It does not diagnose diseases, and a result outside the interval is not a confirmed diagnosis.',
            ),
            icon: Icons.fact_check_outlined,
          ),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  key: const Key('interpTestDropdown'),
                  isExpanded: true,
                  value: _test?.id,
                  decoration: fieldDecoration(
                    context,
                    label: context.tr('test_name'),
                    error: _errors['test'],
                  ),
                  items: [
                    for (final t in tests)
                      DropdownMenuItem(
                        value: t.id,
                        child: Text(
                          '${context.bi(t.name)} (${t.abbreviation})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    if (id == null) return;
                    setState(() => _selectTest(repo.testById(id)!));
                  },
                ),
                if (analyteKeys.length > 1) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('analyte_${_test?.id}'),
                    isExpanded: true,
                    value: _analyteKey,
                    decoration: fieldDecoration(context, label: context.tr('analyte')),
                    items: [
                      for (final k in analyteKeys)
                        DropdownMenuItem(
                          value: k,
                          child: Text(k.contains(':') ? k.split(':').last : k),
                        ),
                    ],
                    onChanged: (k) {
                      if (k == null) return;
                      setState(() {
                        _analyteKey = k;
                        _afterAnalyteChange();
                      });
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        key: const Key('interpValueField'),
                        controller: _value,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: fieldDecoration(
                          context,
                          label: context.tr('result_value'),
                          error: _errors['value'],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        key: const Key('interpUnitField'),
                        controller: _unit,
                        decoration: fieldDecoration(
                          context,
                          label: context.tr('unit'),
                          error: _errors['unit'],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_test != null && _analyteKey != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      children: [
                        for (final u in compatibleUnits(
                          _analyteKey!,
                          _numericRanges(_test!).firstWhere((r) => r.analyteKey == _analyteKey).unit,
                        ))
                          ActionChip(
                            label: Text(u),
                            onPressed: () => setState(() => _unit.text = u),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        key: const Key('interpAgeField'),
                        controller: _age,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: fieldDecoration(
                          context,
                          label: context.tr('age'),
                          error: _errors['age'],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<AgeUnit>(
                        value: _ageUnit,
                        decoration: fieldDecoration(context, label: context.tr('age_unit')),
                        items: [
                          DropdownMenuItem(value: AgeUnit.years, child: Text(context.tr('years'))),
                          DropdownMenuItem(value: AgeUnit.months, child: Text(context.tr('months'))),
                          DropdownMenuItem(value: AgeUnit.days, child: Text(context.tr('days'))),
                        ],
                        onChanged: (u) => setState(() => _ageUnit = u ?? AgeUnit.years),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 'M', label: Text(context.tr('male'))),
                    ButtonSegment(value: 'F', label: Text(context.tr('female'))),
                  ],
                  selected: {_sex},
                  onSelectionChanged: (s) => setState(() => _sex = s.first),
                ),
                if (_sex == 'F')
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('pregnant')),
                    value: _pregnant,
                    onChanged: (v) => setState(() => _pregnant = v),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _contextNote,
                  maxLines: 2,
                  decoration: fieldDecoration(
                    context,
                    label: context.tr('clinical_context'),
                    hint: context.tr('clinical_context_hint'),
                  ),
                ),
                const SizedBox(height: 12),
                if (options.isEmpty)
                  Text(
                    _ageYears == null
                        ? context.tr('enter_age_for_interval')
                        : context.tr('err_no_interval'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65)),
                  )
                else
                  DropdownButtonFormField<String>(
                    key: ValueKey('interval_${options.length}_${_analyteKey}_$_sex$_pregnant'),
                    isExpanded: true,
                    value: selectedOption?.id,
                    decoration: fieldDecoration(
                      context,
                      label: context.tr('selected_interval'),
                      error: _errors['interval'],
                    ),
                    items: [
                      for (final o in options)
                        DropdownMenuItem(
                          value: o.id,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${_intervalText(o)} · ${context.bi(o.label)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() => _intervalId = id),
                  ),
                if (_errors['interval'] != null && options.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _errors['interval']!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('interpretButton'),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(context.tr('interpret')),
                    onPressed: _interpret,
                  ),
                ),
              ],
            ),
          ),
          if (_outcome != null) _ResultCard(outcome: _outcome!, test: _test!, note: _noteText),
        ],
      ),
    );
  }

  String _intervalText(IntervalOption o) {
    String n(double v) => formatNumber(v, maxDecimals: 3);
    if (o.min != null && o.max != null) return '${n(o.min!)} – ${n(o.max!)} ${o.unit}';
    if (o.max != null) return '≤ ${n(o.max!)} ${o.unit}';
    return '≥ ${n(o.min!)} ${o.unit}';
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.outcome, required this.test, this.note});

  final InterpretationOutcome outcome;
  final LabTest test;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color color;
    IconData icon;
    switch (outcome.status) {
      case InterpStatus.below:
        color = AppColors.blue;
        icon = Icons.arrow_downward;
      case InterpStatus.within:
        color = AppColors.ok;
        icon = Icons.check_circle_outline;
      case InterpStatus.above:
        color = AppColors.danger;
        icon = Icons.arrow_upward;
    }
    final msg = InterpretationEngine.message(outcome);
    final interval = outcome.interval;
    String n(double v) => formatNumber(v, maxDecimals: 3);
    final intervalText = interval.min != null && interval.max != null
        ? '${n(interval.min!)} – ${n(interval.max!)} ${interval.unit}'
        : interval.max != null
            ? '≤ ${n(interval.max!)} ${interval.unit}'
            : '≥ ${n(interval.min!)} ${interval.unit}';
    final association = outcome.status == InterpStatus.above
        ? test.sections['high']
        : outcome.status == InterpStatus.below
            ? test.sections['low']
            : null;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GlassCard(
        key: const Key('interpretationResult'),
        accent: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.bi(msg),
                    key: const Key('interpretationMessage'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Gauge(position: outcome.position, color: color),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${formatNumber(outcome.comparedValue, maxDecimals: 3)} ${interval.unit}   |   $intervalText',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [KindBadge(interval.kind)],
            ),
            if (outcome.unitNote != null) ...[
              const SizedBox(height: 8),
              BiText(outcome.unitNote, style: const TextStyle(fontSize: 12.5)),
            ],
            if (interval.range?.note != null) ...[
              const SizedBox(height: 8),
              BiText(interval.range!.note, style: const TextStyle(fontSize: 12.5)),
            ],
            if (association != null) ...[
              const Divider(height: 24),
              Text(
                context.tr('possible_associations'),
                style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary),
              ),
              const SizedBox(height: 4),
              BiText(association),
            ],
            if (note != null) ...[
              const Divider(height: 24),
              Text(
                '${context.tr('clinical_context')}: $note',
                style: const TextStyle(fontSize: 12.5),
              ),
            ],
            const Divider(height: 24),
            Text(
              context.tr('not_a_diagnosis'),
              style: const TextStyle(fontSize: 12.5, height: 1.55, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge({required this.position, required this.color});

  final double position;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          return SizedBox(
            height: 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 8,
                  child: Row(
                    children: [
                      Expanded(child: Container(height: 8, color: AppColors.blue.withValues(alpha: 0.6))),
                      Expanded(child: Container(height: 8, color: AppColors.ok.withValues(alpha: 0.7))),
                      Expanded(child: Container(height: 8, color: AppColors.danger.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Positioned(
                  left: (w * position - 8).clamp(0.0, w - 16).toDouble(),
                  top: 0,
                  child: Container(
                    width: 16,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
