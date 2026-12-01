import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../entities/entities.dart';

enum InterpStatus { below, within, above }

enum AgeUnit { years, months, days }

double ageToYears(double value, AgeUnit unit) {
  switch (unit) {
    case AgeUnit.years:
      return value;
    case AgeUnit.months:
      return value / 12;
    case AgeUnit.days:
      return value / 365.25;
  }
}

/// Group name used for display, derived from age in years.
String ageGroupForYears(double years) {
  if (years < 0.077) return 'newborn';
  if (years < 1) return 'infant';
  if (years < 12) return 'child';
  if (years < 18) return 'adolescent';
  if (years < 65) return 'adult';
  return 'elderly';
}

/// An interval entered by the user to reflect their own laboratory.
class CustomInterval {
  const CustomInterval({
    required this.analyteKey,
    required this.unit,
    this.min,
    this.max,
    this.label = '',
  });

  final String analyteKey;
  final double? min;
  final double? max;
  final String unit;
  final String label;

  Map<String, dynamic> toJson() => {
        'analyteKey': analyteKey,
        'min': min,
        'max': max,
        'unit': unit,
        'label': label,
      };

  factory CustomInterval.fromJson(Map<String, dynamic> j) => CustomInterval(
        analyteKey: j['analyteKey'] as String,
        min: (j['min'] as num?)?.toDouble(),
        max: (j['max'] as num?)?.toDouble(),
        unit: (j['unit'] ?? '') as String,
        label: (j['label'] ?? '') as String,
      );
}

/// One selectable interval (either a built-in range or a custom one).
class IntervalOption {
  const IntervalOption({
    required this.id,
    required this.label,
    required this.unit,
    required this.kind,
    this.min,
    this.max,
    this.range,
    this.custom = false,
  });

  final String id;
  final Bi label;
  final double? min;
  final double? max;
  final String unit;
  final RangeKind kind;
  final ReferenceRange? range;
  final bool custom;
}

class UnitConversion {
  const UnitConversion(this.from, this.to, this.factor);

  final String from;
  final String to;

  /// value in [to] = value in [from] × factor
  final double factor;
}

/// Linear unit conversions that are safe to apply automatically.
const Map<String, List<UnitConversion>> kUnitConversions = {
  'glucose': [UnitConversion('mmol/L', 'mg/dL', 18.016)],
  'creatinine': [UnitConversion('µmol/L', 'mg/dL', 0.011312)],
  'calcium': [UnitConversion('mmol/L', 'mg/dL', 4.008)],
  'urea': [UnitConversion('mmol/L', 'mg/dL', 2.801)],
  'albumin': [UnitConversion('g/L', 'g/dL', 0.1)],
  'cbc:Hemoglobin': [UnitConversion('g/L', 'g/dL', 0.1)],
  'cbc:WBC': [UnitConversion('cells/µL', '×10⁹/L', 0.001)],
  'cbc:Platelets': [UnitConversion('cells/µL', '×10⁹/L', 0.001)],
  'lipid:Total cholesterol': [UnitConversion('mmol/L', 'mg/dL', 38.67)],
  'lipid:LDL cholesterol': [UnitConversion('mmol/L', 'mg/dL', 38.67)],
  'lipid:HDL cholesterol': [UnitConversion('mmol/L', 'mg/dL', 38.67)],
  'lipid:Triglycerides': [UnitConversion('mmol/L', 'mg/dL', 88.57)],
};

/// Units the user may enter for an analyte (for suggestion chips).
List<String> compatibleUnits(String analyteKey, String intervalUnit) {
  final list = <String>[intervalUnit];
  for (final c in kUnitConversions[analyteKey] ?? const <UnitConversion>[]) {
    if (normalizeUnit(c.to) == normalizeUnit(intervalUnit)) list.add(c.from);
  }
  return list;
}

String normalizeUnit(String unit) {
  var u = toLatinDigits(unit).toLowerCase().replaceAll(' ', '');
  u = u.replaceAll('µ', 'u').replaceAll('μ', 'u').replaceAll('×', 'x').replaceAll('*', 'x');
  u = u.replaceAll('⁹', '^9').replaceAll('¹²', '^12').replaceAll('³', '^3');
  if (u.startsWith('x')) u = u.substring(1);
  return u;
}

class InterpretationException implements Exception {
  const InterpretationException(this.message);
  final Bi message;
}

class InterpretationOutcome {
  const InterpretationOutcome({
    required this.status,
    required this.comparedValue,
    required this.interval,
    required this.position,
    this.unitNote,
  });

  final InterpStatus status;

  /// Value expressed in the interval's unit.
  final double comparedValue;
  final IntervalOption interval;

  /// 0..1 position used by the gauge.
  final double position;
  final Bi? unitNote;
}

class InterpretationEngine {
  /// Intervals applicable to the patient, best match first.
  static List<IntervalOption> optionsFor({
    required List<ReferenceRange> ranges,
    required String analyteKey,
    required double ageYears,
    required String sex,
    required bool pregnant,
    List<CustomInterval> custom = const [],
  }) {
    final out = <IntervalOption>[];
    for (final c in custom) {
      if (c.analyteKey != analyteKey) continue;
      out.add(IntervalOption(
        id: 'custom:${c.analyteKey}',
        label: Bi(
          'فترة مختبري${c.label.isEmpty ? '' : ' (${c.label})'}',
          'My laboratory interval${c.label.isEmpty ? '' : ' (${c.label})'}',
        ),
        min: c.min,
        max: c.max,
        unit: c.unit,
        kind: RangeKind.reference,
        custom: true,
      ));
    }
    final matches = <ReferenceRange>[];
    for (final r in ranges) {
      if (r.analyteKey != analyteKey) continue;
      if (r.min == null && r.max == null) continue;
      if (ageYears < r.ageMinYears || ageYears >= r.ageMaxYears) continue;
      if (r.sex != 'any' && r.sex != sex) continue;
      if (r.pregnancy && !pregnant) continue;
      matches.add(r);
    }
    matches.sort((a, b) {
      final pa = (pregnant && a.pregnancy) ? 0 : 1;
      final pb = (pregnant && b.pregnancy) ? 0 : 1;
      if (pa != pb) return pa.compareTo(pb);
      if (a.kind != b.kind) return a.kind.index.compareTo(b.kind.index);
      return a.id.compareTo(b.id);
    });
    for (final r in matches) {
      out.add(IntervalOption(
        id: r.id,
        label: Bi(_rangeLabelAr(r), _rangeLabelEn(r)),
        min: r.min,
        max: r.max,
        unit: r.unit,
        kind: r.kind,
        range: r,
      ));
    }
    return out;
  }

  static String _rangeLabelEn(ReferenceRange r) {
    final parts = <String>[
      if (r.analyte != null) r.analyte!,
      r.ageGroup,
      if (r.sex != 'any') (r.sex == 'M' ? 'male' : 'female'),
      if (r.pregnancy) 'pregnancy',
    ];
    return parts.join(' · ');
  }

  static String _rangeLabelAr(ReferenceRange r) {
    final parts = <String>[
      if (r.analyte != null) r.analyte!,
      r.ageGroup,
      if (r.sex != 'any') (r.sex == 'M' ? 'ذكر' : 'أنثى'),
      if (r.pregnancy) 'حمل',
    ];
    return parts.join(' · ');
  }

  /// Compares [value] against [interval]. Throws [InterpretationException]
  /// when the units are not compatible; units are never assumed.
  static InterpretationOutcome interpret({
    required double value,
    required String unit,
    required IntervalOption interval,
    required String analyteKey,
  }) {
    final entered = normalizeUnit(unit);
    final target = normalizeUnit(interval.unit);
    if (entered.isEmpty) {
      throw const InterpretationException(
        Bi('الرجاء إدخال وحدة القياس', 'Please enter the measurement unit'),
      );
    }
    var compared = value;
    Bi? note;
    if (entered != target) {
      UnitConversion? conv;
      for (final c in kUnitConversions[analyteKey] ?? const <UnitConversion>[]) {
        if (normalizeUnit(c.from) == entered && normalizeUnit(c.to) == target) {
          conv = c;
        }
      }
      if (conv == null) {
        throw InterpretationException(Bi(
          'الوحدة "$unit" غير متوافقة مع وحدة الفترة (${interval.unit}) ولا يوجد تحويل آمن. أعد إدخال القيمة بوحدة الفترة.',
          'Unit "$unit" is not compatible with the interval unit (${interval.unit}) and no safe conversion exists. Re-enter the value in the interval unit.',
        ));
      }
      compared = value * conv.factor;
      note = Bi(
        'حُوّلت القيمة من ${conv.from} إلى ${conv.to}: ${formatNumber(compared, maxDecimals: 2)}',
        'Value converted from ${conv.from} to ${conv.to}: ${formatNumber(compared, maxDecimals: 2)}',
      );
    }
    InterpStatus status;
    if (interval.min != null && compared < interval.min!) {
      status = InterpStatus.below;
    } else if (interval.max != null && compared > interval.max!) {
      status = InterpStatus.above;
    } else {
      status = InterpStatus.within;
    }
    return InterpretationOutcome(
      status: status,
      comparedValue: compared,
      interval: interval,
      position: _position(compared, interval.min, interval.max),
      unitNote: note,
    );
  }

  static double _position(double v, double? min, double? max) {
    double pos;
    if (min != null && max != null && max > min) {
      final span = max - min;
      pos = (v - (min - span)) / (span * 3);
    } else if (max != null && max > 0) {
      pos = v / (max * 2);
    } else if (min != null && min > 0) {
      pos = v / (min * 2);
    } else {
      pos = 0.5;
    }
    if (pos < 0) return 0;
    if (pos > 1) return 1;
    return pos;
  }

  /// Short text describing the outcome, adapted to the interval kind.
  static Bi message(InterpretationOutcome o) {
    switch (o.interval.kind) {
      case RangeKind.reference:
        switch (o.status) {
          case InterpStatus.below:
            return const Bi('أقل من الفترة المرجعية', 'Below the reference interval');
          case InterpStatus.within:
            return const Bi('ضمن الفترة المرجعية', 'Within the reference interval');
          case InterpStatus.above:
            return const Bi('أعلى من الفترة المرجعية', 'Above the reference interval');
        }
      case RangeKind.decisionLimit:
        switch (o.status) {
          case InterpStatus.below:
            return const Bi('أقل من حد القرار السريري', 'Below the clinical decision limit');
          case InterpStatus.within:
            return const Bi('ضمن حد القرار السريري', 'Within the clinical decision limit');
          case InterpStatus.above:
            return const Bi('أعلى من حد القرار السريري', 'Above the clinical decision limit');
        }
      case RangeKind.diagnosticThreshold:
        switch (o.status) {
          case InterpStatus.below:
            return const Bi('أقل من العتبة التشخيصية', 'Below the diagnostic threshold');
          case InterpStatus.within:
            return const Bi('عند العتبة التشخيصية أو فوقها بحسب نوعها', 'Meets the criterion of the diagnostic threshold range');
          case InterpStatus.above:
            return const Bi('أعلى من العتبة التشخيصية', 'Above the diagnostic threshold');
        }
      case RangeKind.critical:
        switch (o.status) {
          case InterpStatus.below:
            return const Bi('أقل من حد القيمة الحرجة', 'Below the critical-value limit');
          case InterpStatus.within:
            return const Bi('ضمن حدود القيمة الحرجة', 'Within the critical-value limits');
          case InterpStatus.above:
            return const Bi('أعلى من حد القيمة الحرجة', 'Above the critical-value limit');
        }
    }
  }
}
