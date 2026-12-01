import '../../core/utils/bi.dart';
import '../../domain/entities/entities.dart';

/// JSON codecs used to store full entities in the `data_json` columns.

Bi _bi(Object? v) => Bi.tryFrom(v) ?? const Bi('', '');

List<String> _strings(Object? v) =>
    ((v as List?) ?? const []).map((e) => e as String).toList();

VerificationStatus _status(Object? v) => VerificationStatus.values.firstWhere(
      (e) => e.name == v,
      orElse: () => VerificationStatus.unverified,
    );

Map<String, dynamic> departmentToJson(Department d) => {
      'id': d.id,
      'name': d.name.toJson(),
      'description': d.description.toJson(),
      'icon': d.icon,
      'specimenIds': d.specimenIds,
      'tubeIds': d.tubeIds,
    };

Department departmentFromJson(Map<String, dynamic> j) => Department(
      id: j['id'] as String,
      name: _bi(j['name']),
      description: _bi(j['description']),
      icon: j['icon'] as String,
      specimenIds: _strings(j['specimenIds']),
      tubeIds: _strings(j['tubeIds']),
    );

Map<String, dynamic> testToJson(LabTest t) => {
      'id': t.id,
      'departmentId': t.departmentId,
      'name': t.name.toJson(),
      'abbreviation': t.abbreviation,
      'purpose': t.purpose.toJson(),
      'measures': t.measures?.toJson(),
      'specimenId': t.specimenId,
      'tubeId': t.tubeId,
      'method': t.method,
      'units': t.units,
      'synonyms': t.synonyms,
      'related': t.related,
      'sourceIds': t.sourceIds,
      'sections': {for (final e in t.sections.entries) e.key: e.value.toJson()},
      'lastReviewed': t.lastReviewed,
      'status': t.status.name,
      'popular': t.popular,
    };

LabTest testFromJson(Map<String, dynamic> j) => LabTest(
      id: j['id'] as String,
      departmentId: j['departmentId'] as String,
      name: _bi(j['name']),
      abbreviation: (j['abbreviation'] ?? '') as String,
      purpose: _bi(j['purpose']),
      measures: Bi.tryFrom(j['measures']),
      specimenId: j['specimenId'] as String,
      tubeId: j['tubeId'] as String?,
      method: j['method'] as String?,
      units: j['units'] as String?,
      synonyms: _strings(j['synonyms']),
      related: _strings(j['related']),
      sourceIds: _strings(j['sourceIds']),
      sections: {
        for (final e in ((j['sections'] as Map?) ?? const {}).entries)
          e.key as String: _bi(e.value),
      },
      lastReviewed: (j['lastReviewed'] ?? '') as String,
      status: _status(j['status']),
      popular: (j['popular'] ?? false) as bool,
    );

Map<String, dynamic> tubeToJson(CollectionTube t) => {
      'id': t.id,
      'name': t.name.toJson(),
      'capColor': t.capColor,
      'capColorName': t.capColorName.toJson(),
      'additive': t.additive.toJson(),
      'additiveCode': t.additiveCode,
      'specimen': t.specimen.toJson(),
      'commonTests': t.commonTests.toJson(),
      'applications': t.applications.toJson(),
      'mixing': t.mixing.toJson(),
      'precautions': t.precautions.toJson(),
      'variations': t.variations.toJson(),
      'drawOrder': t.drawOrder,
      'modelAsset': t.modelAsset,
      'testIds': t.testIds,
      'orderNote': t.orderNote?.toJson(),
      'sourceIds': t.sourceIds,
      'status': t.status.name,
      'lastReviewed': t.lastReviewed,
    };

CollectionTube tubeFromJson(Map<String, dynamic> j) => CollectionTube(
      id: j['id'] as String,
      name: _bi(j['name']),
      capColor: j['capColor'] as int,
      capColorName: _bi(j['capColorName']),
      additive: _bi(j['additive']),
      additiveCode: (j['additiveCode'] ?? '') as String,
      specimen: _bi(j['specimen']),
      commonTests: _bi(j['commonTests']),
      applications: _bi(j['applications']),
      mixing: _bi(j['mixing']),
      precautions: _bi(j['precautions']),
      variations: _bi(j['variations']),
      drawOrder: (j['drawOrder'] ?? 0) as int,
      modelAsset: j['modelAsset'] as String,
      testIds: _strings(j['testIds']),
      orderNote: Bi.tryFrom(j['orderNote']),
      sourceIds: _strings(j['sourceIds']),
      status: _status(j['status']),
      lastReviewed: (j['lastReviewed'] ?? '') as String,
    );

Map<String, dynamic> rangeToJson(ReferenceRange r) => {
      'id': r.id,
      'testId': r.testId,
      'analyte': r.analyte,
      'min': r.min,
      'max': r.max,
      'unit': r.unit,
      'ageGroup': r.ageGroup,
      'ageMinYears': r.ageMinYears,
      'ageMaxYears': r.ageMaxYears,
      'sex': r.sex,
      'pregnancy': r.pregnancy,
      'specimen': r.specimen,
      'method': r.method,
      'kind': r.kind.name,
      'population': r.population?.toJson(),
      'note': r.note?.toJson(),
      'text': r.text,
      'sourceId': r.sourceId,
      'status': r.status.name,
      'lastReviewed': r.lastReviewed,
    };

ReferenceRange rangeFromJson(Map<String, dynamic> j) => ReferenceRange(
      id: j['id'] as String,
      testId: j['testId'] as String,
      analyte: j['analyte'] as String?,
      min: (j['min'] as num?)?.toDouble(),
      max: (j['max'] as num?)?.toDouble(),
      unit: (j['unit'] ?? '') as String,
      ageGroup: (j['ageGroup'] ?? 'adult') as String,
      ageMinYears: (j['ageMinYears'] as num).toDouble(),
      ageMaxYears: (j['ageMaxYears'] as num).toDouble(),
      sex: (j['sex'] ?? 'any') as String,
      pregnancy: (j['pregnancy'] ?? false) as bool,
      specimen: (j['specimen'] ?? '') as String,
      method: j['method'] as String?,
      kind: RangeKind.values.firstWhere(
        (e) => e.name == j['kind'],
        orElse: () => RangeKind.reference,
      ),
      population: Bi.tryFrom(j['population']),
      note: Bi.tryFrom(j['note']),
      text: j['text'] as String?,
      sourceId: (j['sourceId'] ?? '') as String,
      status: _status(j['status']),
      lastReviewed: (j['lastReviewed'] ?? '') as String,
    );

Map<String, dynamic> specimenToJson(SpecimenType s) => {
      'id': s.id,
      'name': s.name.toJson(),
      'icon': s.icon,
      'container': s.container.toJson(),
      'method': s.method.toJson(),
      'volume': s.volume?.toJson(),
      'transport': s.transport.toJson(),
      'storage': s.storage.toJson(),
      'stability': s.stability.toJson(),
      'rejection': s.rejection.toJson(),
      'testIds': s.testIds,
      'sourceIds': s.sourceIds,
    };

SpecimenType specimenFromJson(Map<String, dynamic> j) => SpecimenType(
      id: j['id'] as String,
      name: _bi(j['name']),
      icon: (j['icon'] ?? '') as String,
      container: _bi(j['container']),
      method: _bi(j['method']),
      volume: Bi.tryFrom(j['volume']),
      transport: _bi(j['transport']),
      storage: _bi(j['storage']),
      stability: _bi(j['stability']),
      rejection: _bi(j['rejection']),
      testIds: _strings(j['testIds']),
      sourceIds: _strings(j['sourceIds']),
    );

Map<String, dynamic> sourceToJson(MedicalSource s) => {
      'id': s.id,
      'organization': s.organization,
      'sourceName': s.sourceName,
      'documentTitle': s.documentTitle,
      'url': s.url,
      'publicationDate': s.publicationDate,
      'accessDate': s.accessDate,
      'relatedRecord': s.relatedRecord,
      'status': s.status.name,
      'reviewerNotes': s.reviewerNotes,
    };

MedicalSource sourceFromJson(Map<String, dynamic> j) => MedicalSource(
      id: j['id'] as String,
      organization: (j['organization'] ?? '') as String,
      sourceName: (j['sourceName'] ?? '') as String,
      documentTitle: (j['documentTitle'] ?? '') as String,
      url: j['url'] as String?,
      publicationDate: j['publicationDate'] as String?,
      accessDate: j['accessDate'] as String?,
      relatedRecord: j['relatedRecord'] as String?,
      status: _status(j['status']),
      reviewerNotes: j['reviewerNotes'] as String?,
    );

Map<String, dynamic> documentToJson(MedicalDocument d) => {
      'id': d.id,
      'title': d.title.toJson(),
      'categoryId': d.categoryId,
      'assetPath': d.assetPath,
      'description': d.description.toJson(),
      'sourceId': d.sourceId,
      'status': d.status.name,
    };

MedicalDocument documentFromJson(Map<String, dynamic> j) => MedicalDocument(
      id: j['id'] as String,
      title: _bi(j['title']),
      categoryId: (j['categoryId'] ?? '') as String,
      assetPath: (j['assetPath'] ?? '') as String,
      description: _bi(j['description']),
      sourceId: (j['sourceId'] ?? '') as String,
      status: _status(j['status']),
    );

Map<String, dynamic> topicToJson(PhlebotomyTopic t) => {
      'id': t.id,
      'title': t.title.toJson(),
      'intro': t.intro.toJson(),
      'steps': t.steps.map((s) => s.toJson()).toList(),
      'icon': t.icon,
    };

PhlebotomyTopic topicFromJson(Map<String, dynamic> j) => PhlebotomyTopic(
      id: j['id'] as String,
      title: _bi(j['title']),
      intro: _bi(j['intro']),
      steps: ((j['steps'] as List?) ?? const []).map(_bi).toList(),
      icon: (j['icon'] ?? '') as String,
    );
