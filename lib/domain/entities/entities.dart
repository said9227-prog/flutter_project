import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';

/// Verification state of a medical record or source.
enum VerificationStatus { verified, needsReview, unverified, outdated }

/// What kind of value a [ReferenceRange] record represents.
enum RangeKind { reference, decisionLimit, diagnosticThreshold, critical }

class Department {
  const Department({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.specimenIds = const [],
    this.tubeIds = const [],
  });

  final String id;
  final Bi name;
  final Bi description;
  final String icon;
  final List<String> specimenIds;
  final List<String> tubeIds;
}

class LabTest {
  const LabTest({
    required this.id,
    required this.departmentId,
    required this.name,
    required this.abbreviation,
    required this.purpose,
    required this.specimenId,
    this.measures,
    this.tubeId,
    this.method,
    this.units,
    this.synonyms = const [],
    this.related = const [],
    this.sourceIds = const [],
    this.sections = const {},
    this.lastReviewed = kSeedDate,
    this.status = VerificationStatus.needsReview,
    this.popular = false,
  });

  final String id;
  final String departmentId;
  final Bi name;
  final String abbreviation;
  final Bi purpose;
  final Bi? measures;
  final String specimenId;
  final String? tubeId;
  final String? method;
  final String? units;
  final List<String> synonyms;
  final List<String> related;
  final List<String> sourceIds;

  /// Optional detail sections keyed by [kTestSectionOrder] keys.
  /// A missing key means the information is not verified.
  final Map<String, Bi> sections;
  final String lastReviewed;
  final VerificationStatus status;
  final bool popular;
}

class CollectionTube {
  const CollectionTube({
    required this.id,
    required this.name,
    required this.capColor,
    required this.capColorName,
    required this.additive,
    required this.additiveCode,
    required this.specimen,
    required this.commonTests,
    required this.applications,
    required this.mixing,
    required this.precautions,
    required this.variations,
    required this.drawOrder,
    required this.modelAsset,
    this.testIds = const [],
    this.orderNote,
    this.sourceIds = const [],
    this.status = VerificationStatus.needsReview,
    this.lastReviewed = kSeedDate,
  });

  final String id;
  final Bi name;

  /// ARGB colour value of the cap.
  final int capColor;
  final Bi capColorName;
  final Bi additive;
  final String additiveCode;
  final Bi specimen;
  final Bi commonTests;
  final Bi applications;
  final Bi mixing;
  final Bi precautions;
  final Bi variations;

  /// Position in the order of draw (1-6); 0 when not applicable.
  final int drawOrder;
  final String modelAsset;
  final List<String> testIds;
  final Bi? orderNote;
  final List<String> sourceIds;
  final VerificationStatus status;
  final String lastReviewed;

  /// Copy of this tube with the related test identifiers set.
  CollectionTube withTests(List<String> ids) => CollectionTube(
        id: id,
        name: name,
        capColor: capColor,
        capColorName: capColorName,
        additive: additive,
        additiveCode: additiveCode,
        specimen: specimen,
        commonTests: commonTests,
        applications: applications,
        mixing: mixing,
        precautions: precautions,
        variations: variations,
        drawOrder: drawOrder,
        modelAsset: modelAsset,
        testIds: ids,
        orderNote: orderNote,
        sourceIds: sourceIds,
        status: status,
        lastReviewed: lastReviewed,
      );
}

class ReferenceRange {
  const ReferenceRange({
    required this.id,
    required this.testId,
    required this.unit,
    required this.specimen,
    required this.sourceId,
    this.analyte,
    this.min,
    this.max,
    this.ageGroup = 'adult',
    this.ageMinYears = 18,
    this.ageMaxYears = kMaxAgeYears,
    this.sex = 'any',
    this.pregnancy = false,
    this.method,
    this.kind = RangeKind.reference,
    this.population,
    this.note,
    this.text,
    this.status = VerificationStatus.needsReview,
    this.lastReviewed = kSeedDate,
  });

  final String id;
  final String testId;
  final String? analyte;
  final double? min;
  final double? max;
  final String unit;
  final String ageGroup;
  final double ageMinYears;
  final double ageMaxYears;

  /// 'any', 'M' or 'F'.
  final String sex;
  final bool pregnancy;
  final String specimen;
  final String? method;
  final RangeKind kind;
  final Bi? population;
  final Bi? note;

  /// Qualitative interpretation (for example "Non-reactive").
  final String? text;
  final String sourceId;
  final VerificationStatus status;
  final String lastReviewed;

  /// Identifier used for unit conversions and custom laboratory intervals.
  String get analyteKey => analyte == null ? testId : '$testId:$analyte';
}

class SpecimenType {
  const SpecimenType({
    required this.id,
    required this.name,
    required this.icon,
    required this.container,
    required this.method,
    required this.transport,
    required this.storage,
    required this.stability,
    required this.rejection,
    this.volume,
    this.testIds = const [],
    this.sourceIds = const [],
  });

  final String id;
  final Bi name;
  final String icon;
  final Bi container;
  final Bi method;
  final Bi? volume;
  final Bi transport;
  final Bi storage;
  final Bi stability;
  final Bi rejection;
  final List<String> testIds;
  final List<String> sourceIds;
}

class MedicalSource {
  const MedicalSource({
    required this.id,
    required this.organization,
    required this.sourceName,
    required this.documentTitle,
    this.url,
    this.publicationDate,
    this.accessDate,
    this.relatedRecord,
    this.status = VerificationStatus.needsReview,
    this.reviewerNotes,
  });

  final String id;
  final String organization;
  final String sourceName;
  final String documentTitle;
  final String? url;
  final String? publicationDate;
  final String? accessDate;
  final String? relatedRecord;
  final VerificationStatus status;
  final String? reviewerNotes;
}

class MedicalDocument {
  const MedicalDocument({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.assetPath,
    required this.description,
    required this.sourceId,
    this.status = VerificationStatus.needsReview,
  });

  final String id;
  final Bi title;
  final String categoryId;
  final String assetPath;
  final Bi description;
  final String sourceId;
  final VerificationStatus status;
}

class PhlebotomyTopic {
  const PhlebotomyTopic({
    required this.id,
    required this.title,
    required this.intro,
    required this.steps,
    required this.icon,
  });

  final String id;
  final Bi title;
  final Bi intro;
  final List<Bi> steps;
  final String icon;
}

class SearchResult {
  const SearchResult({
    required this.kind,
    required this.id,
    required this.title,
    this.subtitle,
  });

  /// test, department, tube, specimen, range, calculator or document.
  final String kind;
  final String id;
  final Bi title;
  final Bi? subtitle;
}

class DatabaseInfo {
  const DatabaseInfo({
    required this.engine,
    required this.schemaVersion,
    required this.searchMode,
    required this.counts,
  });

  /// 'sqlite' or 'memory' (recovery mode).
  final String engine;
  final int schemaVersion;

  /// 'fts5', 'like' or 'memory'.
  final String searchMode;
  final Map<String, int> counts;
}
