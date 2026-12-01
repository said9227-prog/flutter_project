import 'package:al_awni_lab/data/repositories/memory_lab_repository.dart';
import 'package:al_awni_lab/domain/entities/entities.dart';
import 'package:al_awni_lab/domain/usecases/interpretation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = MemoryLabRepository();

  List<IntervalOption> options(
    String key,
    double age,
    String sex, {
    bool pregnant = false,
    List<CustomInterval> custom = const [],
  }) =>
      InterpretationEngine.optionsFor(
        ranges: repo.ranges,
        analyteKey: key,
        ageYears: age,
        sex: sex,
        pregnant: pregnant,
        custom: custom,
      );

  group('interval selection', () {
    test('picks sex- and age-specific intervals, reference first', () {
      final male = options('cbc:Hemoglobin', 40, 'M');
      expect(male.first.id, 'hb_m');
      expect(male.map((o) => o.id), contains('hb_who_m'));
      expect(male.map((o) => o.id), isNot(contains('hb_f')));

      final female = options('cbc:Hemoglobin', 40, 'F');
      expect(female.first.id, 'hb_f');
    });

    test('pregnancy specific interval is preferred when pregnant', () {
      final o = options('cbc:Hemoglobin', 28, 'F', pregnant: true);
      expect(o.first.id, 'hb_who_preg');
      expect(o.map((x) => x.id), contains('hb_f'));
      expect(options('cbc:Hemoglobin', 28, 'F').map((x) => x.id), isNot(contains('hb_who_preg')));
    });

    test('newborn interval applies only to newborns', () {
      expect(options('cbc:Hemoglobin', 0.01, 'M').map((o) => o.id), contains('hb_newborn'));
      expect(options('cbc:Hemoglobin', 30, 'M').map((o) => o.id), isNot(contains('hb_newborn')));
    });

    test('a laboratory-specific interval is offered first', () {
      final o = options(
        'creat',
        40,
        'M',
        custom: const [CustomInterval(analyteKey: 'creat', min: 0.6, max: 1.2, unit: 'mg/dL', label: 'Lab X')],
      );
      expect(o.first.custom, isTrue);
      expect(o.first.max, 1.2);
    });

    test('unknown analyte has no interval', () {
      expect(options('does_not_exist', 40, 'M'), isEmpty);
    });
  });

  group('comparison', () {
    final hbMale = options('cbc:Hemoglobin', 40, 'M').first;

    InterpretationOutcome run(double v, String unit, [IntervalOption? o]) =>
        InterpretationEngine.interpret(
          value: v,
          unit: unit,
          interval: o ?? hbMale,
          analyteKey: 'cbc:Hemoglobin',
        );

    test('below / within / above', () {
      expect(run(11.0, 'g/dL').status, InterpStatus.below);
      expect(run(15.0, 'g/dL').status, InterpStatus.within);
      expect(run(18.5, 'g/dL').status, InterpStatus.above);
      // Boundaries are inclusive.
      expect(run(13.5, 'g/dL').status, InterpStatus.within);
      expect(run(17.5, 'g/dL').status, InterpStatus.within);
    });

    test('safe unit conversion g/L -> g/dL', () {
      final o = run(150, 'g/L');
      expect(o.comparedValue, closeTo(15.0, 0.001));
      expect(o.status, InterpStatus.within);
      expect(o.unitNote, isNotNull);
    });

    test('incompatible units are rejected, never assumed', () {
      expect(() => run(15, 'mmol/L'), throwsA(isA<InterpretationException>()));
      expect(() => run(15, ''), throwsA(isA<InterpretationException>()));
    });

    test('unit spelling variants are normalised', () {
      expect(normalizeUnit('×10⁹/L'), normalizeUnit('x10^9 / L'));
      expect(normalizeUnit('µmol/L'), normalizeUnit('umol/l'));
    });

    test('glucose in mmol/L is converted to mg/dL', () {
      final o = options('glucose', 40, 'M').first;
      final r = InterpretationEngine.interpret(
        value: 5.0,
        unit: 'mmol/L',
        interval: o,
        analyteKey: 'glucose',
      );
      expect(r.comparedValue, closeTo(90.08, 0.01));
      expect(r.status, InterpStatus.within);
    });

    test('interval kind changes the wording (decision limit is not a reference)', () {
      final tc = options('lipid:Total cholesterol', 45, 'M').first;
      expect(tc.kind, RangeKind.decisionLimit);
      final r = InterpretationEngine.interpret(
        value: 240,
        unit: 'mg/dL',
        interval: tc,
        analyteKey: 'lipid:Total cholesterol',
      );
      expect(r.status, InterpStatus.above);
      expect(InterpretationEngine.message(r).en, contains('decision limit'));
    });

    test('gauge position stays within 0..1', () {
      expect(run(0.1, 'g/dL').position, inInclusiveRange(0, 1));
      expect(run(99, 'g/dL').position, inInclusiveRange(0, 1));
      expect(run(15.5, 'g/dL').position, inInclusiveRange(0.3, 0.7));
    });
  });

  test('age helpers', () {
    expect(ageToYears(6, AgeUnit.months), 0.5);
    expect(ageToYears(365.25, AgeUnit.days), closeTo(1, 1e-9));
    expect(ageGroupForYears(0.02), 'newborn');
    expect(ageGroupForYears(0.5), 'infant');
    expect(ageGroupForYears(5), 'child');
    expect(ageGroupForYears(15), 'adolescent');
    expect(ageGroupForYears(40), 'adult');
    expect(ageGroupForYears(80), 'elderly');
  });
}
