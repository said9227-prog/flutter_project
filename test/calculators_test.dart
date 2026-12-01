import 'package:al_awni_lab/domain/usecases/calculators.dart';
import 'package:flutter_test/flutter_test.dart';

CalcResult run(String id, Map<String, double> values) =>
    calculatorById(id)!.compute(values);

String first(CalcResult r) => r.lines.first.value;

void main() {
  test('all eleven calculators exist with formula, limits and sources', () {
    expect(kCalculators.length, 11);
    for (final c in kCalculators) {
      expect(c.equation, isNotEmpty, reason: c.id);
      expect(c.limitations.isEmpty, isFalse, reason: c.id);
      expect(c.explanation.isEmpty, isFalse, reason: c.id);
      expect(c.sourceIds, isNotEmpty, reason: c.id);
      expect(c.fields, isNotEmpty, reason: c.id);
    }
  });

  group('formulas', () {
    test('BMI', () {
      final r = run('bmi', {'weight': 70, 'height': 175});
      expect(first(r), '22.9');
    });

    test('corrected calcium', () {
      final r = run('corrected_calcium', {'calcium': 8.0, 'albumin': 2.0});
      expect(first(r), '9.6');
    });

    test('anion gap with and without albumin', () {
      final r = run('anion_gap', {'na': 140, 'cl': 104, 'hco3': 24});
      expect(first(r), '12');
      expect(r.lines.length, 1);
      expect(r.note, isNotNull); // explains that albumin was not entered

      final r2 = run('anion_gap', {'na': 140, 'cl': 104, 'hco3': 24, 'albumin': 2.0});
      expect(r2.lines.length, 2);
      expect(r2.lines[1].value, '17');
    });

    test('Cockcroft-Gault', () {
      expect(first(run('crcl', {'age': 60, 'weight': 70, 'scr': 1.0, 'sex': 0})), '77.8');
      expect(first(run('crcl', {'age': 60, 'weight': 70, 'scr': 1.0, 'sex': 1})), '66.1');
    });

    test('CKD-EPI 2021 eGFR', () {
      final male = double.parse(first(run('egfr', {'age': 60, 'scr': 1.0, 'sex': 0})));
      expect(male, inInclusiveRange(85, 87));
      final female = double.parse(first(run('egfr', {'age': 60, 'scr': 0.8, 'sex': 1})));
      expect(female, inInclusiveRange(83, 86));
      // Higher creatinine gives a lower eGFR.
      final high = double.parse(first(run('egfr', {'age': 60, 'scr': 3.0, 'sex': 0})));
      expect(high, lessThan(male));
    });

    test('absolute neutrophil count', () {
      final r = run('anc', {'wbc': 5.0, 'neut': 50, 'bands': 5});
      expect(first(r), '2.75');
      expect(r.lines[1].value, '2,750');
      expect(
        () => run('anc', {'wbc': 5.0, 'neut': 80, 'bands': 30}),
        throwsA(isA<CalcException>()),
      );
    });

    test('corrected reticulocyte count and RPI', () {
      final r = run('corrected_retic', {'retic': 4.0, 'hct': 30, 'normalHct': 45});
      expect(first(r), '2.67');
      expect(r.lines[2].value, '1.78');
    });

    test('Mentzer index', () {
      final r = run('mentzer', {'mcv': 70, 'rbc': 5.5});
      expect(first(r), '12.7');
      expect(r.note!.en, contains('thalassemia'));
    });

    test('Friedewald LDL and its validity limit', () {
      expect(first(run('ldl', {'tc': 200, 'hdl': 50, 'tg': 150})), '120');
      expect(
        () => run('ldl', {'tc': 250, 'hdl': 40, 'tg': 450}),
        throwsA(isA<CalcException>()),
      );
    });

    test('corrected sodium requires an explicit factor choice', () {
      expect(first(run('corrected_sodium', {'na': 130, 'glucose': 600, 'factor': 1.6})), '138');
      expect(first(run('corrected_sodium', {'na': 130, 'glucose': 600, 'factor': 2.4})), '142');
      final unchanged = run('corrected_sodium', {'na': 130, 'glucose': 90, 'factor': 1.6});
      expect(first(unchanged), '130');
    });

    test('calculated osmolality and osmolar gap', () {
      expect(first(run('osmolality', {'na': 140, 'glucose': 90, 'bun': 14})), '290');
      final r = run('osmolality', {'na': 140, 'glucose': 90, 'bun': 14, 'measured': 295});
      expect(r.lines[1].value, '5');
    });
  });

  group('input validation', () {
    final bmi = calculatorById('bmi')!;

    test('missing required inputs are reported, never assumed', () {
      final v = validateCalcInputs(bmi, {'weight': '70'});
      expect(v.isValid, isFalse);
      expect(v.errors.containsKey('height'), isTrue);
      expect(v.errors.containsKey('weight'), isFalse);
    });

    test('non numeric and out-of-range values', () {
      final v = validateCalcInputs(bmi, {'weight': 'abc', 'height': '9999'});
      expect(v.errors['weight']!.en, contains('valid number'));
      expect(v.errors['height']!.en, contains('exceed'));
      final low = validateCalcInputs(bmi, {'weight': '0', 'height': '170'});
      expect(low.errors['weight']!.en, contains('at least'));
    });

    test('accepts Arabic digits and decimal commas', () {
      final v = validateCalcInputs(bmi, {'weight': '٧٠', 'height': '175,5'});
      expect(v.isValid, isTrue);
      expect(v.values['weight'], 70);
      expect(v.values['height'], 175.5);
    });

    test('optional fields may be empty', () {
      final ag = calculatorById('anion_gap')!;
      final v = validateCalcInputs(ag, {'na': '140', 'cl': '104', 'hco3': '24', 'albumin': ''});
      expect(v.isValid, isTrue);
      expect(v.values.containsKey('albumin'), isFalse);
    });
  });
}
