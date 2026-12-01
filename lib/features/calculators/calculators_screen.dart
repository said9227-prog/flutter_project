import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/bi.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/usecases/calculators.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// List of the medical calculators.
class CalculatorsScreen extends StatelessWidget {
  const CalculatorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PageScaffold(
      title: context.tr('calculators'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const NoticeBanner(),
          for (final c in kCalculators)
            GlassCard(
              key: Key('calc_${c.id}'),
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () => context.push('/calculator/${c.id}'),
              child: Row(
                children: [
                  Icon(Icons.calculate_outlined, color: cs.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.bi(c.name),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            c.equation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One calculator: validated inputs, formula, result, explanation, limits.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key, required this.calculatorId});

  final String calculatorId;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, double?> _choices = {};
  Map<String, Bi> _errors = {};
  CalcResult? _result;
  Bi? _calcError;

  CalculatorDef? get _def => calculatorById(widget.calculatorId);

  @override
  void initState() {
    super.initState();
    final def = _def;
    if (def == null) return;
    for (final f in def.fields) {
      if (f.choices != null) {
        _choices[f.key] = f.defaultValue;
      } else {
        _controllers[f.key] = TextEditingController(
          text: f.defaultValue == null ? '' : f.defaultValue.toString(),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    final def = _def!;
    final raw = <String, String>{};
    for (final f in def.fields) {
      if (f.choices != null) {
        final v = _choices[f.key];
        raw[f.key] = v == null ? '' : v.toString();
      } else {
        raw[f.key] = _controllers[f.key]!.text;
      }
    }
    final validation = validateCalcInputs(def, raw);
    CalcResult? result;
    Bi? error;
    if (validation.isValid) {
      try {
        result = def.compute(validation.values);
      } on CalcException catch (e) {
        error = e.message;
      }
    }
    setState(() {
      _errors = validation.errors;
      _result = result;
      _calcError = error;
    });
  }

  void _reset() {
    final def = _def!;
    setState(() {
      for (final f in def.fields) {
        if (f.choices != null) {
          _choices[f.key] = f.defaultValue;
        } else {
          _controllers[f.key]!.text = f.defaultValue == null ? '' : f.defaultValue.toString();
        }
      }
      _errors = {};
      _result = null;
      _calcError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = _def;
    if (def == null) {
      return PageScaffold(
        title: context.tr('calculators'),
        body: EmptyState(message: context.tr('not_found')),
      );
    }
    final repo = ref.watch(labRepositoryProvider);
    final sources = repo.sourcesFor(def.sourceIds);
    final cs = Theme.of(context).colorScheme;

    return PageScaffold(
      title: context.bi(def.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in def.fields) ...[
                  if (f.choices != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.bi(f.label), style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        SegmentedButton<double>(
                          key: Key('choice_${f.key}'),
                          emptySelectionAllowed: true,
                          showSelectedIcon: false,
                          segments: [
                            for (final c in f.choices!)
                              ButtonSegment(value: c.value, label: Text(context.bi(c.label))),
                          ],
                          selected: _choices[f.key] == null ? <double>{} : {_choices[f.key]!},
                          onSelectionChanged: (s) => setState(
                            () => _choices[f.key] = s.isEmpty ? null : s.first,
                          ),
                        ),
                        if (_errors[f.key] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              context.bi(_errors[f.key]),
                              style: TextStyle(color: cs.error, fontSize: 12),
                            ),
                          ),
                      ],
                    )
                  else
                    TextField(
                      key: Key('field_${f.key}'),
                      controller: _controllers[f.key],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: fieldDecoration(
                        context,
                        label: context.bi(f.label),
                        suffixText: f.unit,
                        error: _errors[f.key] == null ? null : context.bi(_errors[f.key]),
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('calculateButton'),
                        icon: const Icon(Icons.calculate),
                        label: Text(context.tr('calculate')),
                        onPressed: _calculate,
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(onPressed: _reset, child: Text(context.tr('reset'))),
                  ],
                ),
              ],
            ),
          ),
          if (_calcError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: GlassCard(
                accent: cs.error,
                child: Text(
                  context.bi(_calcError),
                  key: const Key('calcError'),
                  style: TextStyle(color: cs.error, fontWeight: FontWeight.w700, height: 1.5),
                ),
              ),
            ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: GlassCard(
                key: const Key('calcResult'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('result'),
                      style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary),
                    ),
                    const SizedBox(height: 8),
                    for (final line in _result!.lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(context.bi(line.label))),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${line.valueBi == null ? line.value : context.bi(line.valueBi)} ${line.unit}'.trim(),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_result!.note != null) ...[
                      const Divider(height: 20),
                      BiText(_result!.note, style: const TextStyle(fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          ExpandableSection(
            title: context.tr('formula'),
            icon: Icons.functions,
            initiallyExpanded: true,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(def.equation, style: const TextStyle(height: 1.6)),
            ),
          ),
          ExpandableSection(
            title: context.tr('explanation'),
            icon: Icons.info_outline,
            child: BiText(def.explanation),
          ),
          ExpandableSection(
            title: context.tr('limitations'),
            icon: Icons.warning_amber_rounded,
            child: BiText(def.limitations),
          ),
          ExpandableSection(
            title: context.tr('section_sources'),
            icon: Icons.menu_book_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${s.organization} — ${s.sourceName}: ${s.documentTitle}'),
                  ),
              ],
            ),
          ),
          const NoticeBanner(),
        ],
      ),
    );
  }
}
