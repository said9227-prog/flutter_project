import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../domain/entities/entities.dart';

const Bi _typical = Bi(
  'فترة منشورة شائعة للبالغين وليست منسوخة من مختبر محدد؛ تختلف بين المختبرات. استخدم فترة مختبرك.',
  'Commonly published adult interval, not copied from a specific laboratory; varies between laboratories. Use your own laboratory interval.',
);
const Bi _assayDependent = Bi(
  'القيمة تعتمد على الكاشف والجهاز؛ استخدم الفترة المطبوعة في تقرير مختبرك.',
  'The value depends on the reagent and instrument; use the interval printed on your laboratory report.',
);

ReferenceRange _r(
  String id,
  String testId,
  double? min,
  double? max,
  String unit, {
  String? analyte,
  String ageGroup = 'adult',
  double ageMin = 18,
  double ageMax = kMaxAgeYears,
  String sex = 'any',
  bool pregnancy = false,
  String specimen = 'Serum',
  String? method,
  RangeKind kind = RangeKind.reference,
  Bi? population,
  Bi? note = _typical,
  String? text,
  String source = 'labtests',
}) {
  return ReferenceRange(
    id: id,
    testId: testId,
    analyte: analyte,
    min: min,
    max: max,
    unit: unit,
    ageGroup: ageGroup,
    ageMinYears: ageMin,
    ageMaxYears: ageMax,
    sex: sex,
    pregnancy: pregnancy,
    specimen: specimen,
    method: method,
    kind: kind,
    population: population,
    note: note,
    text: text,
    sourceId: source,
  );
}

const String _edta = 'EDTA whole blood';

/// Reference intervals, clinical decision limits and diagnostic thresholds.
///
/// Every record is "Needs Review". Reference intervals are NOT universal.
final List<ReferenceRange> seedRanges = [
  // ---------------------------------------------------------- hemoglobin
  _r('hb_newborn', 'cbc', 14.0, 24.0, 'g/dL', analyte: 'Hemoglobin', ageGroup: 'newborn', ageMin: 0, ageMax: kNewbornMaxYears, specimen: _edta, note: const Bi('يتغير الهيموغلوبين بسرعة في الأيام الأولى؛ استخدم الفترات الخاصة بالمواليد في مختبرك.', 'Hemoglobin changes rapidly in the first days; use your laboratory neonatal intervals.')),
  _r('hb_child', 'cbc', 11.5, 15.5, 'g/dL', analyte: 'Hemoglobin', ageGroup: 'child', ageMin: 2, ageMax: 12, specimen: _edta),
  _r('hb_m', 'cbc', 13.5, 17.5, 'g/dL', analyte: 'Hemoglobin', sex: 'M', specimen: _edta),
  _r('hb_f', 'cbc', 12.0, 15.5, 'g/dL', analyte: 'Hemoglobin', sex: 'F', specimen: _edta),
  _r('hb_who_m', 'cbc', 13.0, null, 'g/dL', analyte: 'Hemoglobin', sex: 'M', ageMin: 15, specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'who_anemia', note: const Bi('عتبة WHO لتشخيص فقر الدم عند الرجال ≥15 سنة (أقل منها يُعدّ فقر دم).', 'WHO anemia threshold for men aged ≥15 years (values below indicate anemia).')),
  _r('hb_who_f', 'cbc', 12.0, null, 'g/dL', analyte: 'Hemoglobin', sex: 'F', ageMin: 15, specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'who_anemia', note: const Bi('عتبة WHO لتشخيص فقر الدم عند النساء غير الحوامل ≥15 سنة.', 'WHO anemia threshold for non-pregnant women aged ≥15 years.')),
  _r('hb_who_preg', 'cbc', 11.0, null, 'g/dL', analyte: 'Hemoglobin', sex: 'F', pregnancy: true, ageMin: 15, specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'who_anemia', note: const Bi('عتبة WHO لفقر الدم في الحمل؛ قد تختلف بحسب الثلث والارتفاع والتدخين.', 'WHO anemia threshold in pregnancy; may differ by trimester, altitude and smoking.')),
  _r('hb_who_child', 'cbc', 11.5, null, 'g/dL', analyte: 'Hemoglobin', ageGroup: 'child', ageMin: 5, ageMax: 12, specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'who_anemia', note: const Bi('عتبة WHO لفقر الدم للأطفال 5–11 سنة.', 'WHO anemia threshold for children 5–11 years.')),
  _r('hct_m', 'cbc', 41, 53, '%', analyte: 'Hematocrit', sex: 'M', specimen: _edta),
  _r('hct_f', 'cbc', 36, 46, '%', analyte: 'Hematocrit', sex: 'F', specimen: _edta),
  _r('wbc', 'cbc', 4.5, 11.0, '×10⁹/L', analyte: 'WBC', specimen: _edta),
  _r('plt', 'cbc', 150, 400, '×10⁹/L', analyte: 'Platelets', specimen: _edta),
  _r('rbc_m', 'cbc', 4.5, 5.9, '×10¹²/L', analyte: 'RBC', sex: 'M', specimen: _edta),
  _r('rbc_f', 'cbc', 4.1, 5.1, '×10¹²/L', analyte: 'RBC', sex: 'F', specimen: _edta),
  _r('mcv', 'cbc', 80, 100, 'fL', analyte: 'MCV', specimen: _edta),
  _r('mch', 'cbc', 27, 33, 'pg', analyte: 'MCH', specimen: _edta),
  _r('mchc', 'cbc', 32, 36, 'g/dL', analyte: 'MCHC', specimen: _edta),
  _r('rdw', 'cbc', 11.5, 14.5, '%', analyte: 'RDW', specimen: _edta),
  _r('retic', 'retic', 0.5, 2.5, '%', specimen: _edta),
  _r('esr_m_u50', 'esr', 0, 15, 'mm/h', sex: 'M', ageMin: 18, ageMax: 50, specimen: 'Citrated / EDTA whole blood', method: 'Westergren'),
  _r('esr_m_o50', 'esr', 0, 20, 'mm/h', sex: 'M', ageGroup: 'elderly', ageMin: 50, specimen: 'Citrated / EDTA whole blood', method: 'Westergren'),
  _r('esr_f_u50', 'esr', 0, 20, 'mm/h', sex: 'F', ageMin: 18, ageMax: 50, specimen: 'Citrated / EDTA whole blood', method: 'Westergren'),
  _r('esr_f_o50', 'esr', 0, 30, 'mm/h', sex: 'F', ageGroup: 'elderly', ageMin: 50, specimen: 'Citrated / EDTA whole blood', method: 'Westergren'),
  _r('ferritin_m', 'ferritin', 24, 336, 'ng/mL', sex: 'M', method: 'Immunoassay'),
  _r('ferritin_f', 'ferritin', 11, 307, 'ng/mL', sex: 'F', method: 'Immunoassay'),
  // ----------------------------------------------------------- chemistry
  _r('glu_fasting', 'glucose', 70, 99, 'mg/dL', specimen: 'Fasting plasma', source: 'ada', note: const Bi('الفترة الصيامية: الحد العلوي 99 يوافق تصنيف ADA لغير المصابين؛ الحد السفلي نموذجي.', 'Fasting interval: the upper limit of 99 matches the ADA normal category; the lower limit is typical.')),
  _r('glu_ifg', 'glucose', 100, 125, 'mg/dL', specimen: 'Fasting plasma', kind: RangeKind.diagnosticThreshold, source: 'ada', note: const Bi('نطاق ضعف السكر الصيامي (ما قبل السكري) وفق ADA.', 'Impaired fasting glucose (prediabetes) range per ADA.')),
  _r('glu_dm', 'glucose', 126, null, 'mg/dL', specimen: 'Fasting plasma', kind: RangeKind.diagnosticThreshold, source: 'ada', note: const Bi('عتبة تشخيص السكري الصيامية وفق ADA؛ تتطلب التأكيد بقياس ثانٍ عند غياب أعراض واضحة.', 'ADA fasting diagnostic threshold for diabetes; requires confirmation with a second measurement when unequivocal symptoms are absent.')),
  _r('a1c_normal', 'hba1c', null, 5.6, '%', specimen: _edta, kind: RangeKind.decisionLimit, source: 'ada', note: const Bi('أقل من 5.7٪ يُصنَّف طبيعياً وفق ADA.', 'Below 5.7% is classed as normal per ADA.')),
  _r('a1c_pre', 'hba1c', 5.7, 6.4, '%', specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'ada', note: const Bi('نطاق ما قبل السكري وفق ADA.', 'Prediabetes range per ADA.')),
  _r('a1c_dm', 'hba1c', 6.5, null, '%', specimen: _edta, kind: RangeKind.diagnosticThreshold, source: 'ada', note: const Bi('عتبة تشخيص السكري وفق ADA؛ تتطلب التأكيد؛ تتأثر بمتغيرات الهيموغلوبين وفقر الدم.', 'ADA diagnostic threshold for diabetes; requires confirmation; affected by hemoglobin variants and anemia.')),
  _r('urea', 'urea', 7, 20, 'mg/dL'),
  _r('creat_m', 'creat', 0.74, 1.35, 'mg/dL', sex: 'M', method: 'Enzymatic / Jaffe'),
  _r('creat_f', 'creat', 0.59, 1.04, 'mg/dL', sex: 'F', method: 'Enzymatic / Jaffe'),
  _r('na', 'na', 135, 145, 'mmol/L'),
  _r('k', 'k', 3.5, 5.1, 'mmol/L'),
  _r('ca', 'ca', 8.6, 10.2, 'mg/dL'),
  _r('alb', 'alb', 3.5, 5.0, 'g/dL'),
  _r('alt_m', 'alt', 7, 55, 'U/L', sex: 'M', note: _assayDependent),
  _r('alt_f', 'alt', 7, 45, 'U/L', sex: 'F', note: _assayDependent),
  _r('ast_m', 'ast', 8, 48, 'U/L', sex: 'M', note: _assayDependent),
  _r('ast_f', 'ast', 8, 43, 'U/L', sex: 'F', note: _assayDependent),
  _r('tc', 'lipid', null, 200, 'mg/dL', analyte: 'Total cholesterol', kind: RangeKind.decisionLimit, source: 'ncep2001', note: const Bi('مرغوب: أقل من 200 ملغ/ديسيلتر (NCEP ATP III). حد قرار وليس فترة مرجعية.', 'Desirable: below 200 mg/dL (NCEP ATP III). A decision limit, not a reference interval.')),
  _r('ldl', 'lipid', null, 100, 'mg/dL', analyte: 'LDL cholesterol', kind: RangeKind.decisionLimit, source: 'ncep2001', note: const Bi('أمثل: أقل من 100 ملغ/ديسيلتر (NCEP ATP III). الأهداف الحالية تعتمد على الخطر القلبي.', 'Optimal: below 100 mg/dL (NCEP ATP III). Current targets depend on cardiovascular risk.')),
  _r('hdl', 'lipid', 40, null, 'mg/dL', analyte: 'HDL cholesterol', kind: RangeKind.decisionLimit, source: 'ncep2001', note: const Bi('أقل من 40 ملغ/ديسيلتر يُعدّ منخفضاً (NCEP ATP III).', 'Below 40 mg/dL is considered low (NCEP ATP III).')),
  _r('tg', 'lipid', null, 150, 'mg/dL', analyte: 'Triglycerides', kind: RangeKind.decisionLimit, source: 'ncep2001', note: const Bi('طبيعي: أقل من 150 ملغ/ديسيلتر (NCEP ATP III).', 'Normal: below 150 mg/dL (NCEP ATP III).')),
  // ------------------------------------------------- immunology / urine
  _r('crp', 'crp', null, 10, 'mg/L', note: const Bi('حد شائع للفحص الروتيني؛ تستخدم مختبرات كثيرة حدوداً أقل. فحص hs-CRP مختلف.', 'A common cut-off for the routine assay; many laboratories use lower limits. hs-CRP is a different assay.')),
  _r('ua_sg', 'ua', 1.005, 1.030, 'SG', analyte: 'Specific gravity', specimen: 'Urine'),
  _r('ua_ph', 'ua', 4.5, 8.0, 'pH', analyte: 'pH', specimen: 'Urine'),
  _r('acr', 'acr', null, 30, 'mg/g', specimen: 'Urine', kind: RangeKind.decisionLimit, source: 'kdigo', note: const Bi('أقل من 30 ملغ/غ يوافق الفئة A1 (طبيعي إلى زيادة طفيفة) في KDIGO.', 'Below 30 mg/g corresponds to KDIGO category A1 (normal to mildly increased).')),
  // ------------------------------------------------------ semen (WHO 6th)
  _r('sem_vol', 'semen', 1.4, null, 'mL', analyte: 'Volume', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  _r('sem_conc', 'semen', 16, null, '×10⁶/mL', analyte: 'Concentration', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  _r('sem_total', 'semen', 39, null, '×10⁶/ejaculate', analyte: 'Total sperm number', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  _r('sem_mot', 'semen', 42, null, '%', analyte: 'Total motility', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  _r('sem_prog', 'semen', 30, null, '%', analyte: 'Progressive motility', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  _r('sem_morph', 'semen', 4, null, '%', analyte: 'Normal forms', sex: 'M', specimen: 'Semen', source: 'who_semen', note: const Bi('الحد المرجعي الأدنى (المئين 5) من دليل WHO الطبعة السادسة.', 'Lower reference limit (5th percentile) from the WHO 6th edition manual.')),
  // ----------------------------------------------------------- coagulation
  _r('pt', 'pt', 11.0, 13.5, 'seconds', analyte: 'PT', specimen: 'Citrated plasma', note: _assayDependent),
  _r('inr', 'pt', 0.8, 1.1, 'ratio', analyte: 'INR', specimen: 'Citrated plasma', note: const Bi('لغير المعالَجين بمضادات التخثر الفموية. يعتمد INR على ISI الكاشف.', 'For people not on oral anticoagulants. INR depends on the reagent ISI.')),
  _r('inr_target', 'pt', 2.0, 3.0, 'ratio', analyte: 'INR target', specimen: 'Citrated plasma', kind: RangeKind.decisionLimit, note: const Bi('هدف شائع للعلاج بمضادات فيتامين K في كثير من الاستطبابات؛ الهدف يحدده الطبيب.', 'A common target for vitamin K antagonist therapy for many indications; the target is set by the prescriber.')),
  _r('aptt', 'aptt', 25, 35, 'seconds', specimen: 'Citrated plasma', note: _assayDependent),
  _r('fib', 'fib', 200, 400, 'mg/dL', specimen: 'Citrated plasma', method: 'Clauss'),
  _r('ddimer', 'ddimer', null, 0.50, 'µg/mL FEU', specimen: 'Citrated plasma', kind: RangeKind.decisionLimit, note: const Bi('حد شائع لاستبعاد الخثار الوريدي عند احتمال منخفض؛ يعتمد على الفحص وقد يُعدَّل حسب العمر.', 'A common limit to help exclude VTE at low probability; assay dependent and may be age-adjusted.')),
  // ------------------------------------------------- endocrine / hormones
  _r('tsh', 'tsh', 0.4, 4.0, 'mIU/L', note: const Bi('فترة نموذجية للبالغين غير الحوامل؛ الحمل يتطلب فترات خاصة بكل ثلث وتختلف الفترات بين الكواشف.', 'Typical interval for non-pregnant adults; pregnancy needs trimester-specific intervals and intervals differ between assays.')),
  _r('ft4', 'ft4', 0.8, 1.8, 'ng/dL', note: _assayDependent),
  _r('vitd_def', 'vitd', null, 20, 'ng/mL', kind: RangeKind.diagnosticThreshold, source: 'endocrine_vitd', note: const Bi('تعريف النقص (<20 ng/mL) وفق Endocrine Society؛ هيئات أخرى تستخدم حدوداً مختلفة.', 'Deficiency definition (<20 ng/mL) per the Endocrine Society; other bodies use different limits.')),
  _r('vitd_suf', 'vitd', 30, null, 'ng/mL', kind: RangeKind.decisionLimit, source: 'endocrine_vitd', note: const Bi('حد الكفاية (≥30 ng/mL) وفق Endocrine Society؛ يختلف بين الهيئات.', 'Sufficiency limit (≥30 ng/mL) per the Endocrine Society; differs between bodies.')),
  _r('cortisol', 'cortisol', 6, 23, 'µg/dL', specimen: 'Morning serum', note: const Bi('فترة نموذجية لعينة الصباح؛ تعتمد على الطريقة والتوقيت.', 'Typical interval for a morning sample; depends on method and timing.')),
  _r('bhcg', 'bhcg', null, 5, 'mIU/mL', sex: 'F', note: const Bi('غير حامل: أقل من نحو 5 mIU/mL بحسب الفحص.', 'Non-pregnant: below about 5 mIU/mL depending on the assay.')),
  // ---------------------------------------------------------- tumor markers
  _r('psa', 'psa', null, 4.0, 'ng/mL', sex: 'M', kind: RangeKind.decisionLimit, note: const Bi('حد قرار تاريخي وليس تشخيصياً؛ تُستخدم قيم خاصة بالعمر.', 'A historical decision limit, not diagnostic; age-specific values are used.')),
  _r('cea', 'cea', null, 3.0, 'ng/mL', note: const Bi('غير المدخنين؛ يرتفع الحد عند المدخنين وتختلف الفترات بين الكواشف.', 'Non-smokers; the limit is higher in smokers and intervals differ between assays.')),
  _r('afp', 'afp', null, 10, 'ng/mL', note: const Bi('غير الحوامل؛ الحمل يرفع AFP طبيعياً.', 'Non-pregnant adults; pregnancy physiologically raises AFP.')),
  _r('ca125', 'ca125', null, 35, 'U/mL', sex: 'F', note: const Bi('حد شائع؛ يرتفع في حالات حميدة عديدة.', 'A common limit; raised in many benign conditions.')),
  // ------------------------------------------------------------------ special
  _r('abg_ph', 'abg', 7.35, 7.45, 'pH', analyte: 'pH', specimen: 'Arterial blood'),
  _r('abg_pco2', 'abg', 35, 45, 'mmHg', analyte: 'PaCO2', specimen: 'Arterial blood'),
  _r('abg_po2', 'abg', 80, 100, 'mmHg', analyte: 'PaO2', specimen: 'Arterial blood', note: const Bi('عند الهواء الغرفي لدى البالغين الأصغر سناً؛ تنخفض مع التقدم في العمر والارتفاع.', 'On room air in younger adults; decreases with age and altitude.')),
  _r('abg_hco3', 'abg', 22, 26, 'mmol/L', analyte: 'HCO3', specimen: 'Arterial blood'),
  _r('sweat_low', 'sweat', null, 29, 'mmol/L', specimen: 'Sweat', kind: RangeKind.decisionLimit, source: 'cff_sweat', note: const Bi('أقل من 30: التليف الكيسي غير مرجح (عمر >6 أشهر) وفق إرشادات CFF.', 'Below 30: cystic fibrosis unlikely (age >6 months) per CFF guidance.')),
  _r('sweat_high', 'sweat', 60, null, 'mmol/L', specimen: 'Sweat', kind: RangeKind.diagnosticThreshold, source: 'cff_sweat', note: const Bi('60 فأكثر: مؤيد للتليف الكيسي؛ يؤكَّد سريرياً ووراثياً.', '60 or above: supports cystic fibrosis; confirmed clinically and genetically.')),
  _r('lithium', 'lithium', 0.6, 1.2, 'mmol/L', kind: RangeKind.decisionLimit, note: const Bi('نطاق علاجي شائع للصيانة؛ يحدد الطبيب الهدف وقد يختلف عند كبار السن.', 'A common maintenance therapeutic range; the prescriber sets the target and it may differ in older adults.')),
];
