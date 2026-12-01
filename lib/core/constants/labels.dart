import '../../domain/entities/entities.dart';
import '../utils/bi.dart';

Bi statusLabel(VerificationStatus status) {
  switch (status) {
    case VerificationStatus.verified:
      return const Bi('موثق', 'Verified');
    case VerificationStatus.needsReview:
      return const Bi('تحتاج مراجعة', 'Needs Review');
    case VerificationStatus.unverified:
      return const Bi('غير موثق', 'Unverified');
    case VerificationStatus.outdated:
      return const Bi('قديم', 'Outdated');
  }
}

Bi rangeKindLabel(RangeKind kind) {
  switch (kind) {
    case RangeKind.reference:
      return const Bi('فترة مرجعية', 'Reference interval');
    case RangeKind.decisionLimit:
      return const Bi('حد قرار سريري', 'Clinical decision limit');
    case RangeKind.diagnosticThreshold:
      return const Bi('عتبة تشخيصية', 'Diagnostic threshold');
    case RangeKind.critical:
      return const Bi('قيمة حرجة', 'Critical value');
  }
}

Bi rangeKindExplanation(RangeKind kind) {
  switch (kind) {
    case RangeKind.reference:
      return const Bi(
        'فترة تصف عادةً القيم الوسطى لـ 95٪ من فئة مرجعية سليمة محددة.',
        'Describes the central 95% of results of a defined healthy reference population.',
      );
    case RangeKind.decisionLimit:
      return const Bi(
        'عتبة تُستخدم لتوجيه قرار سريري؛ ليست فترة مرجعية.',
        'A threshold used to guide a clinical decision; it is not a reference interval.',
      );
    case RangeKind.diagnosticThreshold:
      return const Bi(
        'قيمة قطع محددة بإرشادات لتشخيص حالة، وتتطلب عادةً التأكيد.',
        'A guideline cut-off for a diagnosis; usually requires confirmation.',
      );
    case RangeKind.critical:
      return const Bi(
        'قيمة قد تهدد الحياة وتُبلَّغ فوراً وفق سياسة المؤسسة.',
        'A potentially life-threatening result reported urgently per local policy.',
      );
  }
}

Bi sexLabel(String sex) {
  switch (sex) {
    case 'M':
      return const Bi('ذكر', 'Male');
    case 'F':
      return const Bi('أنثى', 'Female');
    default:
      return const Bi('الجنسان', 'Any sex');
  }
}

Bi searchKindLabel(String kind) {
  switch (kind) {
    case 'test':
      return const Bi('فحص', 'Test');
    case 'department':
      return const Bi('قسم', 'Department');
    case 'tube':
      return const Bi('أنبوب', 'Tube');
    case 'specimen':
      return const Bi('عينة', 'Specimen');
    case 'range':
      return const Bi('فترة مرجعية', 'Reference range');
    case 'calculator':
      return const Bi('حاسبة', 'Calculator');
    case 'document':
      return const Bi('مستند', 'Document');
    default:
      return Bi(kind, kind);
  }
}
