import '../../core/utils/bi.dart';
import '../../domain/entities/entities.dart';

/// Bundled offline PDF documents. All are original AL-AWNI LAB summaries
/// (see tool/generate_pdfs.cjs); no copyrighted third-party PDF is bundled.
const List<MedicalDocument> seedDocuments = [
  MedicalDocument(
    id: 'doc_hematology_cbc',
    title: Bi('دليل سريع لتعداد الدم الكامل', 'CBC Quick Guide'),
    categoryId: 'hematology',
    assetPath: 'assets/pdf/hematology_cbc_guide.pdf',
    description: Bi('العينة والمؤشرات ومشكلات ما قبل التحليل.', 'Specimen, parameters and pre-analytical pitfalls.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_chemistry_integrity',
    title: Bi('سلامة العينة في الكيمياء السريرية', 'Specimen Integrity in Clinical Chemistry'),
    categoryId: 'chemistry',
    assetPath: 'assets/pdf/chemistry_specimen_integrity.pdf',
    description: Bi('الفصل والتخزين وانحلال الدم والتداخلات.', 'Separation, storage, hemolysis and interferences.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_micro_collection',
    title: Bi('أساسيات جمع عينات الأحياء الدقيقة', 'Microbiology Collection Basics'),
    categoryId: 'microbiology',
    assetPath: 'assets/pdf/microbiology_collection_basics.pdf',
    description: Bi('زرع الدم والبول والبلغم والسائل الدماغي الشوكي.', 'Blood culture, urine, sputum and CSF.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_immuno_basics',
    title: Bi('أساسيات المناعة والمصلية', 'Immunology and Serology Basics'),
    categoryId: 'immunology',
    assetPath: 'assets/pdf/immunology_serology_basics.pdf',
    description: Bi('الفحص مقابل التأكيد وفترة النافذة والنتائج الكاذبة.', 'Screening versus confirmation, window period and false results.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_order_of_draw',
    title: Bi('ترتيب السحب', 'Order of Draw'),
    categoryId: 'phlebotomy',
    assetPath: 'assets/pdf/phlebotomy_order_of_draw.pdf',
    description: Bi('تسلسل الأنابيب وسبب أهميته.', 'The tube sequence and why it matters.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_lab_safety',
    title: Bi('أساسيات السلامة المخبرية', 'Laboratory Safety Essentials'),
    categoryId: 'safety',
    assetPath: 'assets/pdf/laboratory_safety_essentials.pdf',
    description: Bi('الاحتياطات القياسية والأدوات الحادة والانسكابات والتعرض.', 'Standard precautions, sharps, spills and exposure.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_specimen_handling',
    title: Bi('قائمة تحقق جمع العينات ومناولتها', 'Specimen Collection and Handling Checklist'),
    categoryId: 'specimen',
    assetPath: 'assets/pdf/specimen_collection_handling.pdf',
    description: Bi('قبل الجمع وأثناءه وبعده ومعايير الرفض.', 'Before, during and after collection and rejection criteria.'),
    sourceId: 'alawni',
  ),
  MedicalDocument(
    id: 'doc_reference_interval',
    title: Bi('مدخل إلى الفترات المرجعية', 'Reference Interval Primer'),
    categoryId: 'reference',
    assetPath: 'assets/pdf/reference_interval_primer.pdf',
    description: Bi('الفرق بين الفترة المرجعية وحد القرار والعتبة التشخيصية والقيمة الحرجة.', 'Difference between reference interval, decision limit, diagnostic threshold and critical value.'),
    sourceId: 'alawni',
  ),
];
