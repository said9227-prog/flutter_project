import '../utils/bi.dart';

const String kAppNameAr = 'العوني لاب';
const String kAppNameEn = 'AL-AWNI LAB';
const String kAppVersion = '1.0.0';

/// Date on which the bundled seed content was authored / last edited.
const String kSeedDate = '2026-12-01';

/// SQLite schema version (see lib/database/migrations.dart).
const int kSchemaVersion = 2;

/// Bump when the bundled seed content changes: the database is re-seeded.
const int kSeedVersion = 1;

const Bi kDisclaimer = Bi(
  'العوني لاب تطبيق تعليمي ومرجعي مخبري. لا يغني عن الحكم الطبي المهني أو التقييم السريري أو الفترات المرجعية الخاصة بالمختبر أو بروتوكولات المؤسسة. يجب تفسير نتائج الفحوصات المخبرية ضمن السياق السريري للمريض. لا يقوم التطبيق بتشخيص الأمراض.',
  'AL-AWNI LAB is an educational and laboratory reference application. It does not replace professional medical judgment, clinical assessment, laboratory-specific reference intervals, or institutional protocols. Laboratory results must be interpreted within the patient\'s clinical context. The application does not diagnose diseases.',
);

const Bi kRangeWarning = Bi(
  'تختلف الفترات المرجعية بين المختبرات والأجهزة والطرق والفئات السكانية. لا توجد فترة عالمية؛ استخدم دائماً الفترة التي يعتمدها المختبر المنفذ للفحص.',
  'Reference intervals vary between laboratories, analytical methods, instruments and populations. No interval is universal; always use the interval of the performing laboratory.',
);

const Bi kEducationalNote = Bi(
  'محتوى تعليمي عام وليس إجراءً مؤسسياً. اتبع دائماً دليل المختبر وسياسات مؤسستك.',
  'General educational content, not an institutional procedure. Always follow your laboratory manual and institutional policies.',
);

/// Order in which optional test sections are displayed.
const List<String> kTestSectionOrder = [
  'preparation',
  'fasting',
  'volume',
  'collection',
  'handling',
  'storage',
  'stability',
  'transport',
  'processing',
  'significance',
  'high',
  'low',
  'factors',
  'errors',
];

const Map<String, Bi> kSectionLabels = {
  'volume': Bi('حجم العينة', 'Specimen volume'),
  'fasting': Bi('الصيام', 'Fasting requirements'),
  'preparation': Bi('تحضير المريض', 'Patient preparation'),
  'collection': Bi('إجراء السحب', 'Collection procedure'),
  'handling': Bi('التعامل مع العينة', 'Specimen handling'),
  'storage': Bi('ظروف التخزين', 'Storage conditions'),
  'stability': Bi('الثبات', 'Stability'),
  'transport': Bi('النقل', 'Transportation'),
  'processing': Bi('المعالجة', 'Processing procedure'),
  'significance': Bi('الأهمية السريرية', 'Clinical significance'),
  'high': Bi('تفسير النتيجة المرتفعة', 'High-result interpretation'),
  'low': Bi('تفسير النتيجة المنخفضة', 'Low-result interpretation'),
  'factors': Bi('العوامل المؤثرة في النتيجة', 'Factors affecting results'),
  'errors': Bi('الأخطاء الشائعة', 'Common errors'),
};

const Map<String, Bi> kDocCategories = {
  'hematology': Bi('أمراض الدم', 'Hematology'),
  'chemistry': Bi('الكيمياء السريرية', 'Chemistry'),
  'microbiology': Bi('الأحياء الدقيقة', 'Microbiology'),
  'immunology': Bi('المناعة', 'Immunology'),
  'phlebotomy': Bi('سحب الدم', 'Phlebotomy'),
  'safety': Bi('السلامة المخبرية', 'Laboratory Safety'),
  'specimen': Bi('جمع العينات', 'Specimen Collection'),
  'reference': Bi('أدلة مرجعية', 'Reference Guides'),
};

const Map<String, Bi> kAgeGroups = {
  'newborn': Bi('حديثو الولادة', 'Newborn'),
  'infant': Bi('الرضع', 'Infant'),
  'child': Bi('الأطفال', 'Child'),
  'adolescent': Bi('المراهقون', 'Adolescent'),
  'adult': Bi('البالغون', 'Adult'),
  'elderly': Bi('كبار السن', 'Elderly'),
  'all': Bi('كل الأعمار', 'All ages'),
};

/// Age boundaries (years) used by the seed data.
const double kNewbornMaxYears = 0.077; // 28 days
const double kInfantMaxYears = 1;
const double kChildMaxYears = 12;
const double kAdolescentMaxYears = 18;
const double kAdultMaxYears = 65;
const double kMaxAgeYears = 125;
