import 'package:flutter_test/flutter_test.dart';
import '../services/urban_calc.dart';
import '../services/pdf_text.dart';

void main() {
  const p22 = UrbanInput(
    surface: 472, ces: 0.84, cos: 1.68, maxHeight: 15, projectLevels: 2,
    front: 3, rear: 4, left: 2, right: 2, rulesProvisional: true,
    levelAreas: [378, 378], existingFootprint: null, projectType: 'extension',
  );

  test('CES / COS parcelle 22', () {
    final r = UrbanService.analyse(p22);
    expect(r.cesLimit, closeTo(396.48, .01));
    expect(r.cosLimit, closeTo(792.96, .01));
    expect(r.floorArea, 756);
    expect(r.remainingCos, closeTo(36.96, .01));
    expect(r.limiting, 'COS'); // et non la hauteur (R+4)
  });

  test('dimensions manquantes : pas d\'invention', () {
    final r = UrbanService.analyse(p22);
    expect(r.geometricArea, isNull);
    expect(r.reliability['dimensions'], Reliability.missing);
  });

  test('dimensions incohérentes (25x25 vs 472 m²)', () {
    final r = UrbanService.analyse(const UrbanInput(
        surface: 472, ces: .84, cos: 1.68, width: 25, depth: 25));
    expect(r.geometryConsistent, false);
  });

  test('géométrie 16x29.5, mitoyens sans retrait latéral', () {
    final r = UrbanService.analyse(const UrbanInput(
        surface: 472, ces: .84, cos: 1.68, width: 16, depth: 29.5,
        front: 3, rear: 4, left: 2, right: 2, leftShared: true, rightShared: true));
    expect(r.geometricArea, 360);
    expect(r.finalFootprint, 360);
  });

  test('solaire', () {
    final s = SolarService.distance(n: 3, a: .9, hDeg: 29.64, actualDistance: 9);
    expect(s.requiredL, closeTo(12.65, .02));
    expect(s.access, Access.notRespected);
    expect(SolarService.distance(n: 3, a: .9, hDeg: 0).requiredL, isNull);
  });

  test('ventilation : NE mitoyen exclu', () {
    final v = VentilationService.analyse(facades: const [
      Facade('SE', 'rue', FacadeState.free),
      Facade('NO', 'fond', FacadeState.free),
      Facade('NE', 'latérale droite', FacadeState.blind),
      Facade('SO', 'latérale gauche', FacadeState.unknown),
    ], summerWind: 'NE', winterWind: 'NO');
    expect(v.available.contains('NE'), false);
    expect(v.crossAxis, 'NO–SE');
  });

  test('verdict + pluriels', () {
    final u = UrbanService.analyse(p22);
    expect(FeasibilityService.assess(p22, u).verdict, Verdict.favorableSousReserve);
    expect(PdfText.plural(1, 'contrainte'), '1\u00A0contrainte');
    expect(PdfText.plural(3, 'niveau'), '3\u00A0niveaux');
    expect(PdfText.clean('a\u202Fb'), 'a\u00A0b');
  });
}