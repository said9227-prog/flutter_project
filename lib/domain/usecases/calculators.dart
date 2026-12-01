import 'dart:math';

import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';

class CalcChoice {
  const CalcChoice(this.value, this.label);
  final double value;
  final Bi label;
}

class CalcField {
  const CalcField({
    required this.key,
    required this.label,
    required this.unit,
    this.min,
    this.max,
    this.optional = false,
    this.defaultValue,
    this.choices,
  });

  final String key;
  final Bi label;
  final String unit;
  final double? min;
  final double? max;
  final bool optional;
  final double? defaultValue;
  final List<CalcChoice>? choices;
}

class CalcLine {
  const CalcLine(this.label, this.value, [this.unit = '', this.valueBi]);
  final Bi label;
  final String value;
  final String unit;

  /// Optional bilingual value (for category names).
  final Bi? valueBi;
}

class CalcResult {
  const CalcResult(this.lines, {this.note});
  final List<CalcLine> lines;
  final Bi? note;
}

/// Raised when inputs are valid numbers but the formula is not applicable.
class CalcException implements Exception {
  const CalcException(this.message);
  final Bi message;
}

class CalculatorDef {
  const CalculatorDef({
    required this.id,
    required this.name,
    required this.fields,
    required this.equation,
    required this.explanation,
    required this.limitations,
    required this.sourceIds,
    required this.compute,
  });

  final String id;
  final Bi name;
  final List<CalcField> fields;

  /// Formula in plain text (kept identical in both languages).
  final String equation;
  final Bi explanation;
  final Bi limitations;
  final List<String> sourceIds;
  final CalcResult Function(Map<String, double> values) compute;
}

class CalcValidation {
  const CalcValidation(this.values, this.errors);
  final Map<String, double> values;
  final Map<String, Bi> errors;
  bool get isValid => errors.isEmpty;
}

/// Validates raw text inputs. Missing required inputs are never assumed.
CalcValidation validateCalcInputs(
  CalculatorDef def,
  Map<String, String> raw,
) {
  final values = <String, double>{};
  final errors = <String, Bi>{};
  for (final f in def.fields) {
    final text = (raw[f.key] ?? '').trim();
    if (text.isEmpty) {
      if (!f.optional) {
        errors[f.key] = const Bi('هذا الحقل مطلوب', 'This field is required');
      }
      continue;
    }
    final v = parseNumber(text);
    if (v == null) {
      errors[f.key] = const Bi('أدخل رقماً صحيحاً', 'Enter a valid number');
      continue;
    }
    if (f.min != null && v < f.min!) {
      errors[f.key] = Bi(
        'القيمة يجب ألا تقل عن ${formatNumber(f.min!)}',
        'Value must be at least ${formatNumber(f.min!)}',
      );
      continue;
    }
    if (f.max != null && v > f.max!) {
      errors[f.key] = Bi(
        'القيمة يجب ألا تزيد عن ${formatNumber(f.max!)}',
        'Value must not exceed ${formatNumber(f.max!)}',
      );
      continue;
    }
    values[f.key] = v;
  }
  return CalcValidation(values, errors);
}

const _sexChoices = [
  CalcChoice(0, Bi('ذكر', 'Male')),
  CalcChoice(1, Bi('أنثى', 'Female')),
];

String _f(double v, [int d = 1]) => formatNumber(v, maxDecimals: d);

// ---------------------------------------------------------------- formulas

CalcResult computeBmi(Map<String, double> v) {
  final h = v['height']! / 100;
  final bmi = v['weight']! / (h * h);
  Bi cat;
  if (bmi < 18.5) {
    cat = const Bi('نقص الوزن', 'Underweight');
  } else if (bmi < 25) {
    cat = const Bi('وزن طبيعي', 'Normal weight');
  } else if (bmi < 30) {
    cat = const Bi('زيادة الوزن', 'Overweight');
  } else if (bmi < 35) {
    cat = const Bi('سمنة - الدرجة 1', 'Obesity class I');
  } else if (bmi < 40) {
    cat = const Bi('سمنة - الدرجة 2', 'Obesity class II');
  } else {
    cat = const Bi('سمنة - الدرجة 3', 'Obesity class III');
  }
  return CalcResult(
    [
      CalcLine(const Bi('مؤشر كتلة الجسم', 'Body mass index'), _f(bmi, 1), 'kg/m²'),
      CalcLine(const Bi('تصنيف البالغين (WHO)', 'Adult category (WHO)'), cat.en, '', cat),
    ],
    note: Bi('التصنيف: ${cat.ar}', 'Category: ${cat.en}'),
  );
}

CalcResult computeCorrectedCalcium(Map<String, double> v) {
  final ca = v['calcium']!;
  final alb = v['albumin']!;
  final corrected = ca + 0.8 * (4.0 - alb);
  return CalcResult([
    CalcLine(const Bi('الكالسيوم المصحح', 'Corrected calcium'), _f(corrected, 2), 'mg/dL'),
    CalcLine(const Bi('بالوحدات الدولية', 'In SI units'), _f(corrected * 0.2495, 2), 'mmol/L'),
  ]);
}

CalcResult computeAnionGap(Map<String, double> v) {
  final ag = v['na']! - (v['cl']! + v['hco3']!);
  final lines = <CalcLine>[
    CalcLine(const Bi('فجوة الأنيون', 'Anion gap'), _f(ag, 1), 'mmol/L'),
  ];
  Bi? note;
  if (v.containsKey('albumin')) {
    final corr = ag + 2.5 * (4.0 - v['albumin']!);
    lines.add(CalcLine(const Bi('فجوة الأنيون المصححة بالألبومين', 'Albumin-corrected anion gap'), _f(corr, 1), 'mmol/L'));
  } else {
    note = const Bi(
      'لم يُدخل الألبومين: لم تُحسب الفجوة المصححة.',
      'Albumin not entered: the albumin-corrected gap was not calculated.',
    );
  }
  return CalcResult(lines, note: note);
}

CalcResult computeCrCl(Map<String, double> v) {
  final female = v['sex'] == 1;
  final crcl = ((140 - v['age']!) * v['weight']!) / (72 * v['scr']!) * (female ? 0.85 : 1.0);
  return CalcResult([
    CalcLine(const Bi('تصفية الكرياتينين', 'Creatinine clearance'), _f(crcl, 1), 'mL/min'),
  ]);
}

CalcResult computeEgfr(Map<String, double> v) {
  final female = v['sex'] == 1;
  final kappa = female ? 0.7 : 0.9;
  final alpha = female ? -0.241 : -0.302;
  final ratio = v['scr']! / kappa;
  final egfr = (142 *
          pow(min(ratio, 1.0), alpha) *
          pow(max(ratio, 1.0), -1.200) *
          pow(0.9938, v['age']!) *
          (female ? 1.012 : 1.0))
      .toDouble();
  String stage;
  if (egfr >= 90) {
    stage = 'G1';
  } else if (egfr >= 60) {
    stage = 'G2';
  } else if (egfr >= 45) {
    stage = 'G3a';
  } else if (egfr >= 30) {
    stage = 'G3b';
  } else if (egfr >= 15) {
    stage = 'G4';
  } else {
    stage = 'G5';
  }
  return CalcResult(
    [
      CalcLine(const Bi('معدل الترشيح الكبيبي المقدّر', 'Estimated GFR'), _f(egfr, 0), 'mL/min/1.73 m²'),
      CalcLine(const Bi('فئة KDIGO حسب eGFR فقط', 'KDIGO GFR category (eGFR only)'), stage),
    ],
    note: const Bi(
      'تصنيف مرض الكلى المزمن يتطلب استمرار الشذوذ أكثر من 3 أشهر وتقييم الألبومين البولي.',
      'CKD staging requires abnormalities persisting more than 3 months and assessment of albuminuria.',
    ),
  );
}

CalcResult computeAnc(Map<String, double> v) {
  final neut = v['neut']!;
  final bands = v['bands'] ?? 0;
  if (neut + bands > 100) {
    throw const CalcException(Bi(
      'مجموع العدلات والأشرطة لا يمكن أن يتجاوز 100٪',
      'Neutrophils plus bands cannot exceed 100%',
    ));
  }
  final anc = v['wbc']! * (neut + bands) / 100; // x10^9/L
  final perUl = anc * 1000;
  Bi cat;
  if (perUl >= 1500) {
    cat = const Bi('ضمن النطاق غير المصاب بنقص العدلات (≥1500/µL)', 'Not neutropenic by the common threshold (≥1500/µL)');
  } else if (perUl >= 1000) {
    cat = const Bi('نقص عدلات خفيف (1000–1499/µL)', 'Mild neutropenia (1000–1499/µL)');
  } else if (perUl >= 500) {
    cat = const Bi('نقص عدلات متوسط (500–999/µL)', 'Moderate neutropenia (500–999/µL)');
  } else {
    cat = const Bi('نقص عدلات شديد (<500/µL)', 'Severe neutropenia (<500/µL)');
  }
  return CalcResult(
    [
      CalcLine(const Bi('العدد المطلق للعدلات', 'Absolute neutrophil count'), _f(anc, 2), '×10⁹/L'),
      CalcLine(const Bi('بالخلايا/ميكرولتر', 'In cells/µL'), _f(perUl, 0), 'cells/µL'),
      CalcLine(const Bi('التصنيف الشائع', 'Common category'), cat.en, '', cat),
    ],
    note: v.containsKey('bands')
        ? cat
        : Bi('لم تُدخل الأشرطة: لم تُحتسب. ${cat.ar}', 'Bands not entered: not included. ${cat.en}'),
  );
}

CalcResult computeCorrectedRetic(Map<String, double> v) {
  final corrected = v['retic']! * (v['hct']! / v['normalHct']!);
  final hct = v['hct']!;
  double factor;
  if (hct >= 40) {
    factor = 1.0;
  } else if (hct >= 30) {
    factor = 1.5;
  } else if (hct >= 20) {
    factor = 2.0;
  } else {
    factor = 2.5;
  }
  final rpi = corrected / factor;
  return CalcResult(
    [
      CalcLine(const Bi('عدّ الشبكيات المصحح', 'Corrected reticulocyte count'), _f(corrected, 2), '%'),
      CalcLine(const Bi('عامل النضج المستخدم', 'Maturation factor used'), _f(factor, 1)),
      CalcLine(const Bi('مؤشر إنتاج الشبكيات (RPI)', 'Reticulocyte production index (RPI)'), _f(rpi, 2)),
    ],
    note: const Bi(
      'عوامل النضج تقريبية تعليمية؛ يُفضّل استخدام تفسير المختبر.',
      'Maturation factors are teaching approximations; prefer your laboratory\'s interpretation.',
    ),
  );
}

CalcResult computeMentzer(Map<String, double> v) {
  final idx = v['mcv']! / v['rbc']!;
  Bi note;
  if (idx < 13) {
    note = const Bi('أقل من 13: يميل لسمة الثلاسيميا (فحص أولي فقط).', 'Below 13: favours thalassemia trait (screening only).');
  } else if (idx > 13) {
    note = const Bi('أكثر من 13: يميل لنقص الحديد (فحص أولي فقط).', 'Above 13: favours iron deficiency (screening only).');
  } else {
    note = const Bi('يساوي 13: غير حاسم.', 'Equal to 13: indeterminate.');
  }
  return CalcResult(
    [CalcLine(const Bi('مؤشر مينتزر', 'Mentzer index'), _f(idx, 1))],
    note: note,
  );
}

CalcResult computeLdl(Map<String, double> v) {
  final tg = v['tg']!;
  if (tg >= 400) {
    throw const CalcException(Bi(
      'معادلة فريدوالد غير صالحة عندما يكون الدهون الثلاثية ≥ 400 ملغ/ديسيلتر. استخدم قياساً مباشراً.',
      'The Friedewald equation is not valid when triglycerides are ≥ 400 mg/dL. Use a direct LDL measurement.',
    ));
  }
  final ldl = v['tc']! - v['hdl']! - tg / 5;
  if (ldl < 0) {
    throw const CalcException(Bi(
      'القيمة المحسوبة سالبة وغير صالحة. راجع المدخلات أو استخدم قياساً مباشراً.',
      'The calculated value is negative and not valid. Check the inputs or use a direct LDL measurement.',
    ));
  }
  return CalcResult([
    CalcLine(const Bi('LDL المحسوب', 'Calculated LDL cholesterol'), _f(ldl, 0), 'mg/dL'),
    CalcLine(const Bi('بالوحدات الدولية', 'In SI units'), _f(ldl / 38.67, 2), 'mmol/L'),
  ]);
}

CalcResult computeCorrectedSodium(Map<String, double> v) {
  final na = v['na']!;
  final glu = v['glucose']!;
  final factor = v['factor']!;
  if (glu <= 100) {
    return CalcResult(
      [CalcLine(const Bi('الصوديوم المصحح', 'Corrected sodium'), _f(na, 1), 'mmol/L')],
      note: const Bi(
        'الجلوكوز ≤ 100 ملغ/ديسيلتر: لا يوجد تصحيح (القيمة كما هي).',
        'Glucose ≤ 100 mg/dL: no correction applied (value unchanged).',
      ),
    );
  }
  final corrected = na + factor * ((glu - 100) / 100);
  return CalcResult(
    [
      CalcLine(const Bi('الصوديوم المصحح', 'Corrected sodium'), _f(corrected, 1), 'mmol/L'),
      CalcLine(const Bi('معامل التصحيح المستخدم', 'Correction factor used'), _f(factor, 1), 'mmol/L per 100 mg/dL'),
    ],
  );
}

CalcResult computeOsmolality(Map<String, double> v) {
  final calc = 2 * v['na']! + v['glucose']! / 18 + v['bun']! / 2.8;
  final lines = <CalcLine>[
    CalcLine(const Bi('الأسمولية المحسوبة', 'Calculated osmolality'), _f(calc, 1), 'mOsm/kg'),
  ];
  Bi? note;
  if (v.containsKey('measured')) {
    final gap = v['measured']! - calc;
    lines.add(CalcLine(const Bi('الفجوة الأسمولية', 'Osmolar gap'), _f(gap, 1), 'mOsm/kg'));
    note = const Bi(
      'تُعدّ فجوة أقل من 10 طبيعية عادةً، لكن الفترة تعتمد على الطريقة والمختبر.',
      'A gap below about 10 is commonly regarded as normal, but the interval depends on the method and laboratory.',
    );
  } else {
    note = const Bi(
      'لم تُدخل الأسمولية المقاسة: لم تُحسب الفجوة الأسمولية.',
      'Measured osmolality not entered: the osmolar gap was not calculated.',
    );
  }
  return CalcResult(lines, note: note);
}

// ------------------------------------------------------------ definitions

final List<CalculatorDef> kCalculators = [
  CalculatorDef(
    id: 'bmi',
    name: const Bi('مؤشر كتلة الجسم', 'Body Mass Index (BMI)'),
    fields: const [
      CalcField(key: 'weight', label: Bi('الوزن', 'Weight'), unit: 'kg', min: 1, max: 500),
      CalcField(key: 'height', label: Bi('الطول', 'Height'), unit: 'cm', min: 30, max: 260),
    ],
    equation: 'BMI = weight (kg) / height (m)²',
    explanation: const Bi(
      'يقدّر نسبة الوزن إلى الطول ويُستخدم للتصنيف العام للبالغين.',
      'Estimates weight relative to height and is used for general adult weight classification.',
    ),
    limitations: const Bi(
      'لا يميز بين الكتلة العضلية والدهنية ولا ينطبق على الأطفال بنفس الجداول. فئات WHO للبالغين فقط.',
      'Does not distinguish muscle from fat and does not apply to children with the same cut-offs. WHO categories are for adults.',
    ),
    sourceIds: const ['who_bmi'],
    compute: computeBmi,
  ),
  CalculatorDef(
    id: 'corrected_calcium',
    name: const Bi('الكالسيوم المصحح', 'Corrected Calcium'),
    fields: const [
      CalcField(key: 'calcium', label: Bi('الكالسيوم الكلي', 'Total calcium'), unit: 'mg/dL', min: 1, max: 25),
      CalcField(key: 'albumin', label: Bi('الألبومين', 'Serum albumin'), unit: 'g/dL', min: 0.5, max: 7),
    ],
    equation: 'Corrected Ca (mg/dL) = measured Ca + 0.8 × (4.0 − albumin g/dL)',
    explanation: const Bi(
      'يقدّر الكالسيوم الكلي عند ألبومين طبيعي (4.0 غ/دل) لأن جزءاً من الكالسيوم مرتبط بالألبومين.',
      'Estimates total calcium at a normal albumin (4.0 g/dL) because part of calcium is albumin-bound.',
    ),
    limitations: const Bi(
      'غير موثوق في المرضى الحرجين أو اضطرابات الحموضة؛ يفضّل قياس الكالسيوم المتأين.',
      'Unreliable in critically ill patients or acid-base disorders; measuring ionized calcium is preferred.',
    ),
    sourceIds: const ['payne1973'],
    compute: computeCorrectedCalcium,
  ),
  CalculatorDef(
    id: 'anion_gap',
    name: const Bi('فجوة الأنيون', 'Anion Gap'),
    fields: const [
      CalcField(key: 'na', label: Bi('الصوديوم', 'Sodium'), unit: 'mmol/L', min: 100, max: 200),
      CalcField(key: 'cl', label: Bi('الكلوريد', 'Chloride'), unit: 'mmol/L', min: 50, max: 150),
      CalcField(key: 'hco3', label: Bi('البيكربونات', 'Bicarbonate (total CO₂)'), unit: 'mmol/L', min: 2, max: 60),
      CalcField(key: 'albumin', label: Bi('الألبومين (اختياري)', 'Albumin (optional)'), unit: 'g/dL', min: 0.5, max: 7, optional: true),
    ],
    equation: 'AG = Na − (Cl + HCO₃); albumin-corrected AG = AG + 2.5 × (4.0 − albumin g/dL)',
    explanation: const Bi(
      'تساعد في تصنيف الحماض الاستقلابي. الصيغة هنا لا تتضمن البوتاسيوم.',
      'Helps classify metabolic acidosis. This formula does not include potassium.',
    ),
    limitations: const Bi(
      'الفترة المرجعية تعتمد على الطريقة التحليلية (الأقطاب الانتقائية الحديثة تعطي قيماً أقل). نقص الألبومين يخفض الفجوة.',
      'The reference interval depends on the analytical method (modern ion-selective electrodes give lower values). Hypoalbuminemia lowers the gap.',
    ),
    sourceIds: const ['labtests'],
    compute: computeAnionGap,
  ),
  CalculatorDef(
    id: 'crcl',
    name: const Bi('تصفية الكرياتينين (كوكروفت-غولت)', 'Creatinine Clearance (Cockcroft–Gault)'),
    fields: const [
      CalcField(key: 'age', label: Bi('العمر', 'Age'), unit: 'years', min: 18, max: 120),
      CalcField(key: 'weight', label: Bi('الوزن الفعلي', 'Actual body weight'), unit: 'kg', min: 20, max: 400),
      CalcField(key: 'scr', label: Bi('كرياتينين المصل', 'Serum creatinine'), unit: 'mg/dL', min: 0.1, max: 20),
      CalcField(key: 'sex', label: Bi('الجنس', 'Sex'), unit: '', choices: _sexChoices, min: 0, max: 1),
    ],
    equation: 'CrCl (mL/min) = [(140 − age) × weight kg] / (72 × SCr mg/dL) × 0.85 if female',
    explanation: const Bi(
      'تقدّر تصفية الكرياتينين وتُستخدم تاريخياً لتعديل جرعات الأدوية.',
      'Estimates creatinine clearance and has historically been used for drug dose adjustment.',
    ),
    limitations: const Bi(
      'مشتقة من فئة محدودة؛ تتأثر بالسمنة ونقص العضل وعدم استقرار الكرياتينين. لا تنطبق على الأطفال أو الحمل.',
      'Derived from a limited population; affected by obesity, low muscle mass and unstable creatinine. Not for children or pregnancy.',
    ),
    sourceIds: const ['cockcroft1976'],
    compute: computeCrCl,
  ),
  CalculatorDef(
    id: 'egfr',
    name: const Bi('معدل الترشيح الكبيبي (CKD-EPI 2021)', 'eGFR (CKD-EPI 2021, creatinine)'),
    fields: const [
      CalcField(key: 'age', label: Bi('العمر', 'Age'), unit: 'years', min: 18, max: 120),
      CalcField(key: 'scr', label: Bi('كرياتينين المصل', 'Serum creatinine'), unit: 'mg/dL', min: 0.1, max: 20),
      CalcField(key: 'sex', label: Bi('الجنس', 'Sex'), unit: '', choices: _sexChoices, min: 0, max: 1),
    ],
    equation:
        'eGFR = 142 × min(SCr/κ,1)^α × max(SCr/κ,1)^−1.200 × 0.9938^age × 1.012 [if female]; κ = 0.7 (F) / 0.9 (M); α = −0.241 (F) / −0.302 (M)',
    explanation: const Bi(
      'معادلة CKD-EPI 2021 للكرياتينين بدون عامل العِرق، للبالغين.',
      'The race-free 2021 CKD-EPI creatinine equation, for adults.',
    ),
    limitations: const Bi(
      'للبالغين فقط وغير صالحة في الفشل الكلوي الحاد أو الحمل أو الحالات الشاذة للكتلة العضلية. قد يُفضّل السيستاتين C.',
      'Adults only; not valid in acute kidney injury, pregnancy or extreme muscle mass. Cystatin C may be preferred in some cases.',
    ),
    sourceIds: const ['inker2021', 'kdigo'],
    compute: computeEgfr,
  ),
  CalculatorDef(
    id: 'anc',
    name: const Bi('العدد المطلق للعدلات', 'Absolute Neutrophil Count (ANC)'),
    fields: const [
      CalcField(key: 'wbc', label: Bi('كريات الدم البيضاء', 'WBC count'), unit: '×10⁹/L', min: 0.1, max: 500),
      CalcField(key: 'neut', label: Bi('العدلات المجزأة', 'Segmented neutrophils'), unit: '%', min: 0, max: 100),
      CalcField(key: 'bands', label: Bi('الأشرطة (اختياري)', 'Bands (optional)'), unit: '%', min: 0, max: 100, optional: true),
    ],
    equation: 'ANC = WBC × (segmented neutrophils % + bands %) / 100',
    explanation: const Bi(
      'يحسب العدد المطلق للعدلات من العدد الكلي للكريات البيضاء ونسبة العدلات.',
      'Calculates the absolute neutrophil count from the WBC count and the neutrophil percentage.',
    ),
    limitations: const Bi(
      'قد تختلف الفترات المرجعية بين الأعراق (مثل Duffy-null) والعمر. التصنيفات الشائعة مبسطة.',
      'Reference limits can vary with ancestry (for example Duffy-null) and age. The common categories are simplified.',
    ),
    sourceIds: const ['labtests'],
    compute: computeAnc,
  ),
  CalculatorDef(
    id: 'corrected_retic',
    name: const Bi('الشبكيات المصححة', 'Corrected Reticulocyte Count'),
    fields: const [
      CalcField(key: 'retic', label: Bi('الشبكيات', 'Reticulocytes'), unit: '%', min: 0, max: 100),
      CalcField(key: 'hct', label: Bi('هيماتوكريت المريض', 'Patient hematocrit'), unit: '%', min: 5, max: 70),
      CalcField(key: 'normalHct', label: Bi('الهيماتوكريت المرجعي', 'Reference hematocrit'), unit: '%', min: 30, max: 60, defaultValue: 45),
    ],
    equation: 'Corrected retic % = retic % × (patient Hct / reference Hct); RPI = corrected retic % / maturation factor',
    explanation: const Bi(
      'يصحح عدّ الشبكيات لدرجة فقر الدم لتقدير استجابة نقي العظم.',
      'Corrects the reticulocyte count for the degree of anemia to estimate bone-marrow response.',
    ),
    limitations: const Bi(
      'عوامل النضج تقريبية ولا تصلح لكل الحالات (مثل بعد نقل الدم). الهيماتوكريت المرجعي تعتمد قيمته على الجنس والعمر.',
      'Maturation factors are approximations and not valid in all situations (for example after transfusion). The reference hematocrit depends on sex and age.',
    ),
    sourceIds: const ['labtests'],
    compute: computeCorrectedRetic,
  ),
  CalculatorDef(
    id: 'mentzer',
    name: const Bi('مؤشر مينتزر', 'Mentzer Index'),
    fields: const [
      CalcField(key: 'mcv', label: Bi('حجم الكرية المتوسط', 'MCV'), unit: 'fL', min: 40, max: 150),
      CalcField(key: 'rbc', label: Bi('عدد الكريات الحمراء', 'RBC count'), unit: '×10¹²/L', min: 1, max: 10),
    ],
    equation: 'Mentzer index = MCV (fL) / RBC (×10¹²/L)',
    explanation: const Bi(
      'مؤشر فحص أولي للتمييز بين نقص الحديد وسمة الثلاسيميا في فقر الدم صغير الكريات.',
      'A screening index to help separate iron deficiency from thalassemia trait in microcytic anemia.',
    ),
    limitations: const Bi(
      'ليس اختباراً تشخيصياً؛ يتطلب التأكيد بدراسة الحديد والهيموغلوبين. دقته محدودة.',
      'Not diagnostic; confirmation with iron studies and hemoglobin analysis is required. Accuracy is limited.',
    ),
    sourceIds: const ['mentzer1973'],
    compute: computeMentzer,
  ),
  CalculatorDef(
    id: 'ldl',
    name: const Bi('LDL المحسوب (فريدوالد)', 'LDL Cholesterol (Friedewald)'),
    fields: const [
      CalcField(key: 'tc', label: Bi('الكوليسترول الكلي', 'Total cholesterol'), unit: 'mg/dL', min: 50, max: 800),
      CalcField(key: 'hdl', label: Bi('HDL', 'HDL cholesterol'), unit: 'mg/dL', min: 5, max: 200),
      CalcField(key: 'tg', label: Bi('الدهون الثلاثية', 'Triglycerides'), unit: 'mg/dL', min: 10, max: 5000),
    ],
    equation: 'LDL-C (mg/dL) = total cholesterol − HDL-C − triglycerides / 5',
    explanation: const Bi(
      'تقدّر LDL من صورة دهنية صيامية عندما تكون الدهون الثلاثية أقل من 400 ملغ/ديسيلتر.',
      'Estimates LDL from a lipid panel when triglycerides are below 400 mg/dL.',
    ),
    limitations: const Bi(
      'غير صالحة عند TG ≥ 400 ملغ/ديسيلتر؛ تقلّ دقتها عند انخفاض LDL أو ارتفاع TG. مدخلات بوحدة ملغ/ديسيلتر فقط.',
      'Not valid at TG ≥ 400 mg/dL; accuracy falls at low LDL or high TG. Inputs must be in mg/dL.',
    ),
    sourceIds: const ['friedewald1972', 'ncep2001'],
    compute: computeLdl,
  ),
  CalculatorDef(
    id: 'corrected_sodium',
    name: const Bi('الصوديوم المصحح (ارتفاع السكر)', 'Corrected Sodium (hyperglycemia)'),
    fields: const [
      CalcField(key: 'na', label: Bi('الصوديوم المقاس', 'Measured sodium'), unit: 'mmol/L', min: 100, max: 200),
      CalcField(key: 'glucose', label: Bi('الجلوكوز', 'Glucose'), unit: 'mg/dL', min: 10, max: 1500),
      CalcField(
        key: 'factor',
        label: Bi('معامل التصحيح', 'Correction factor'),
        unit: '',
        min: 1.6,
        max: 2.4,
        choices: [
          CalcChoice(1.6, Bi('1.6 (كلاسيكي)', '1.6 (classic)')),
          CalcChoice(2.4, Bi('2.4 (بديل)', '2.4 (alternative)')),
        ],
      ),
    ],
    equation: 'Corrected Na = measured Na + factor × (glucose − 100) / 100   (factor 1.6 or 2.4)',
    explanation: const Bi(
      'يقدّر الصوديوم بعد تصحيح أثر ارتفاع الجلوكوز المسبب لانخفاض الصوديوم التمددي.',
      'Estimates sodium after correcting for the dilutional effect of hyperglycemia.',
    ),
    limitations: const Bi(
      'المعامل المثالي مختلف عليه؛ يجب اختيار المعامل صراحةً. لا يغني عن التقييم السريري لحالة السوائل.',
      'The optimal factor is debated, so it must be chosen explicitly. It does not replace clinical assessment of volume status.',
    ),
    sourceIds: const ['katz1973', 'hillier1999'],
    compute: computeCorrectedSodium,
  ),
  CalculatorDef(
    id: 'osmolality',
    name: const Bi('الأسمولية المحسوبة', 'Calculated Osmolality'),
    fields: const [
      CalcField(key: 'na', label: Bi('الصوديوم', 'Sodium'), unit: 'mmol/L', min: 100, max: 200),
      CalcField(key: 'glucose', label: Bi('الجلوكوز', 'Glucose'), unit: 'mg/dL', min: 10, max: 1500),
      CalcField(key: 'bun', label: Bi('نيتروجين اليوريا (BUN)', 'Blood urea nitrogen (BUN)'), unit: 'mg/dL', min: 1, max: 300),
      CalcField(key: 'measured', label: Bi('الأسمولية المقاسة (اختياري)', 'Measured osmolality (optional)'), unit: 'mOsm/kg', min: 100, max: 600, optional: true),
    ],
    equation: 'Osm = 2 × Na + glucose / 18 + BUN / 2.8 ; osmolar gap = measured − calculated',
    explanation: const Bi(
      'تقدّر أسمولية المصل من الصوديوم والجلوكوز واليوريا، وتُستخدم لحساب الفجوة الأسمولية.',
      'Estimates serum osmolality from sodium, glucose and urea and is used to calculate the osmolar gap.',
    ),
    limitations: const Bi(
      'لا تشمل الإيثانول وغيره من المواد الأسمولية. توجد معادلات بديلة؛ المعادلة المستخدمة موضحة أعلاه.',
      'Does not include ethanol or other osmotically active substances. Alternative equations exist; the equation used is shown above.',
    ),
    sourceIds: const ['labtests'],
    compute: computeOsmolality,
  ),
];

CalculatorDef? calculatorById(String id) {
  for (final c in kCalculators) {
    if (c.id == id) return c;
  }
  return null;
}
