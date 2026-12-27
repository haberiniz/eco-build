// lib/services/urban_calc.dart
// Calculs génériques (aucune valeur propre à la parcelle 22) :
// tout dépend de ce que l'utilisateur / la base fournit. Donnée absente => null + avertissement.
import 'dart:math' as math;

enum Reliability { verified, estimated, provisional, missing, fieldCheck }
enum Verdict { favorable, favorableSousReserve, defavorable, insuffisant }
enum Access { respected, notRespected, insufficient }

extension ReliabilityFr on Reliability {
  String get fr => const {
        Reliability.verified: 'Vérifié',
        Reliability.estimated: 'Estimé',
        Reliability.provisional: 'Provisoire',
        Reliability.missing: 'Manquant',
        Reliability.fieldCheck: 'À relever sur site',
      }[this]!;
}

extension VerdictFr on Verdict {
  String get fr => const {
        Verdict.favorable: 'Favorable',
        Verdict.favorableSousReserve: 'Favorable sous réserve',
        Verdict.defavorable: 'Défavorable',
        Verdict.insuffisant: 'Données insuffisantes',
      }[this]!;
}

class Warn {
  const Warn(this.code, this.msg);
  final String code, msg;
}

// ============================ 1. EMPRISE / CES / COS ===========================
class UrbanInput {
  const UrbanInput({
    required this.surface,
    this.ces,
    this.cos,
    this.maxHeight,
    this.maxLevelsRule,
    this.floorHeight = 3.0, // dataset : hauteur_par_niveau_m
    this.width,
    this.depth,
    this.dimsMeasured = false,
    this.front = 0,
    this.rear = 0,
    this.left = 0,
    this.right = 0,
    this.leftShared = false,
    this.rightShared = false,
    this.projectLevels = 1,
    this.levelAreas,
    this.projectType = 'new', // new | demolition | extension | renovation
    this.existingFootprint,
    this.existingLevels,
    this.estimatedFootprint,
    this.rulesProvisional = false,
    this.setbacksConfirmed = false,
    this.geotechDone = false,
  });
  final double surface;
  final double? ces, cos, maxHeight;
  final int? maxLevelsRule;
  final double floorHeight;
  final double? width, depth; // façade sur rue / profondeur
  final bool dimsMeasured;
  final double front, rear, left, right;
  final bool leftShared, rightShared;
  final int projectLevels;
  final List<double>? levelAreas; // surfaces réelles par niveau (sinon = emprise)
  final String projectType;
  final double? existingFootprint;
  final int? existingLevels;

  /// Emprise estimée par le moteur quand les dimensions de la base sont incohérentes
  /// avec la surface cadastrale (sert de valeur unique pour tous les calculs).
  final double? estimatedFootprint;
  final bool rulesProvisional, setbacksConfirmed, geotechDone;

  /// Extension / surélévation dont l'emprise existante n'est pas connue.
  bool get extensionUnknown => projectType == 'extension' && existingFootprint == null;
}

class UrbanResult {
  double? buildableWidth, buildableDepth, geometricArea, cesLimit, cosLimit;
  double? finalFootprint, floorArea, remainingCos, remainingFootprint;
  int? maxLevels;
  String limiting = 'indéterminée';
  bool geometryConsistent = true;
  final warnings = <Warn>[];
  final assumptions = <String>[];
  final reliability = <String, Reliability>{};
}

class UrbanService {
  static const _tol = 0.10; // écart toléré largeur×profondeur vs surface cadastrale

  static UrbanResult analyse(UrbanInput i) {
    final r = UrbanResult();
    if (i.surface <= 0) {
      r.warnings.add(const Warn('surface', 'Surface de parcelle absente ou invalide.'));
      r.reliability['surface'] = Reliability.missing;
      return r;
    }
    r.reliability['surface'] = Reliability.verified;

    // --- plafonds
    if (i.ces != null) r.cesLimit = i.surface * i.ces!;
    if (i.cos != null) r.cosLimit = i.surface * i.cos!;
    if (i.ces == null || i.cos == null) {
      r.warnings.add(const Warn('ces_cos', 'CES et/ou COS non renseigné : plafond non calculable.'));
    }
    final prov = i.rulesProvisional ? Reliability.provisional : Reliability.verified;
    r.reliability['ces_cos'] = (i.ces == null || i.cos == null) ? Reliability.missing : prov;

    // --- emprise géométrique
    final w = i.width, d = i.depth;
    if (w == null || d == null || w <= 0 || d <= 0) {
      r.reliability['dimensions'] = Reliability.missing;
      r.warnings.add(const Warn('dims_missing',
          'Dimensions de la parcelle non fournies : emprise géométrique non calculée (seul le plafond CES est connu).'));
    } else {
      r.reliability['dimensions'] = i.dimsMeasured ? Reliability.verified : Reliability.estimated;
      final gap = (w * d - i.surface).abs() / i.surface;
      if (gap > _tol) {
        r.geometryConsistent = false;
        r.reliability['dimensions'] = Reliability.fieldCheck;
        r.warnings.add(Warn('dims_inconsistent',
            'Dimensions ${w.toStringAsFixed(1)} × ${d.toStringAsFixed(1)} m = ${(w * d).round()} m² '
            'alors que la surface enregistrée est ${i.surface.round()} m² (écart ${(gap * 100).round()} %) : '
            'parcelle probablement non rectangulaire ou dimensions erronées. Relevé géomètre nécessaire.'));
      } else {
        final bw = w - (i.leftShared ? 0 : i.left) - (i.rightShared ? 0 : i.right);
        final bd = d - i.front - i.rear;
        r.buildableWidth = bw;
        r.buildableDepth = bd;
        if (bw <= 0 || bd <= 0) {
          r.warnings.add(const Warn('negative',
              'Retraits supérieurs aux dimensions : aucune emprise constructible.'));
          r.geometricArea = 0;
        } else {
          r.geometricArea = bw * bd;
        }
        if (i.leftShared || i.rightShared) {
          r.assumptions.add('Pas de retrait latéral sur les limites mitoyennes (sauf règlement contraire).');
        }
      }
    }
    r.reliability['retraits'] =
        i.setbacksConfirmed ? Reliability.verified : Reliability.provisional;
    if (!i.setbacksConfirmed) {
      r.warnings.add(const Warn('setbacks', 'Retraits non confirmés par le certificat d\'urbanisme.'));
    }

    // --- emprise finale = MIN(géométrique, CES)
    final cands = <double>[
      if (r.geometricArea != null && r.geometryConsistent) r.geometricArea!,
      if (r.cesLimit != null) r.cesLimit!,
    ];
    if (cands.isNotEmpty) r.finalFootprint = cands.reduce(math.min);

    // dimensions incohérentes : on retient l'emprise estimée par le moteur (valeur unique et cohérente)
    final usedEstimate = r.geometricArea == null && i.estimatedFootprint != null;
    if (usedEstimate) {
      final e = i.estimatedFootprint!;
      r.finalFootprint = r.cesLimit != null ? math.min(e, r.cesLimit!) : e;
      r.assumptions.add(
          'Emprise estimée en ramenant les dimensions de la base à la surface cadastrale (mêmes proportions) puis en appliquant les retraits : à confirmer par relevé.');
    }

    final footprintIsGeo = r.geometricArea != null &&
        r.geometryConsistent &&
        (r.cesLimit == null || r.geometricArea! <= r.cesLimit!);
    if (r.finalFootprint != null && !footprintIsGeo && r.geometricArea == null && !usedEstimate) {
      r.warnings.add(const Warn('footprint_upper_bound',
          'L\'emprise affichée est un plafond (CES), pas une emprise réellement constructible.'));
    }

    // --- surfaces de plancher par niveau
    // Extension dont l'emprise existante est inconnue : aucune hypothèse « tout l'emprise » (trompeuse).
    final extUnknown = i.extensionUnknown;
    final f = r.finalFootprint;
    final levels = i.levelAreas ??
        (f == null ? null : List<double>.filled(i.projectLevels, f));
    if (i.levelAreas == null && f != null && !extUnknown) {
      r.assumptions.add('Chaque niveau est supposé occuper toute l\'emprise (hypothèse maximale).');
    }
    if (levels != null && !extUnknown) r.floorArea = levels.fold<double>(0, (a, b) => a + b);

    // --- COS
    if (r.cosLimit != null && r.floorArea != null) {
      r.remainingCos = r.cosLimit! - r.floorArea!;
      if (r.remainingCos! < 0) {
        r.warnings.add(Warn('cos_exceeded',
            'Plancher projeté ${r.floorArea!.round()} m² > plafond COS ${r.cosLimit!.round()} m².'));
      }
    }

    // --- niveaux max : toutes contraintes à la fois
    final caps = <String, int>{};
    if (i.maxHeight != null) caps['hauteur'] = (i.maxHeight! / i.floorHeight).floor();
    if (i.maxLevelsRule != null) caps['règle de niveaux'] = i.maxLevelsRule!;
    if (!extUnknown && r.cosLimit != null && f != null && f > 0) {
      caps['COS'] = (r.cosLimit! / f).floor();
    }
    if (caps.isNotEmpty) {
      final e = caps.entries.reduce((a, b) => a.value <= b.value ? a : b);
      r.maxLevels = e.value;
      r.limiting = e.key;
    }

    // --- type de projet
    if (i.projectType == 'extension') {
      if (i.existingFootprint == null) {
        r.warnings.add(const Warn('existing_missing',
            'Emprise existante non renseignée : marge disponible non calculable.'));
        r.reliability['bati_existant'] = Reliability.missing;
      } else {
        r.reliability['bati_existant'] = Reliability.verified;
        if (r.finalFootprint != null) r.remainingFootprint = r.finalFootprint! - i.existingFootprint!;
        if (r.cosLimit != null && i.existingLevels != null) {
          final existingFloor = i.existingFootprint! * i.existingLevels!;
          r.remainingCos = r.cosLimit! - existingFloor;
          r.assumptions.add('Plancher existant estimé = emprise × nombre de niveaux.');
        }
      }
    } else if (i.projectType == 'demolition') {
      r.assumptions.add('Démolition : le bâti existant est ignoré dans les marges (diagnostic requis).');
    }
    return r;
  }
}

// ============================ 2. PROSPECT SOLAIRE ==============================
class SolarResult {
  double? requiredL, solarRatio;
  Access access = Access.insufficient;
  final warnings = <Warn>[];
  final assumptions = <String>[];
}

class SolarService {
  /// L = (2,7·n − a) / tan(h)   (Fernandez et al., 2009, p.291)
  static SolarResult distance({
    required int? n,
    required double? a,
    required double? hDeg,
    double? actualDistance,
  }) {
    final r = SolarResult();
    r.assumptions.add('Hauteur d\'étage 2,7 m (Fernandez et al., 2009, p.291). Méthode analytique, pas une exigence du POS.');
    if (n == null || a == null || hDeg == null) {
      r.warnings.add(const Warn('solar_missing', 'Données solaires insuffisantes.'));
      return r;
    }
    if (n < 1 || a < 0 || hDeg <= 0 || hDeg >= 90 || 2.7 * n <= a) {
      r.warnings.add(const Warn('solar_invalid', 'Paramètres solaires invalides (n≥1, a≥0, 0°<h<90°).'));
      return r;
    }
    final t = math.tan(hDeg * math.pi / 180);
    if (t.abs() < 1e-9) return r;
    r.requiredL = (2.7 * n - a) / t;
    if (actualDistance != null) {
      r.access = actualDistance >= r.requiredL! ? Access.respected : Access.notRespected;
    } else {
      r.warnings.add(const Warn('solar_dist', 'Distance réelle entre bâtiments inconnue.'));
    }
    return r;
  }

  /// Sp/St = k / (1/n + (2,7 − a/n)/(e·tan h)) — analyse seule, ne remplace PAS le COS réglementaire.
  static double? cosSolar({
    required double k, required int n, required double a, required double e, required double hDeg,
  }) {
    if (k <= 0 || k >= 1 || n < 1 || e <= 0 || hDeg <= 0 || hDeg >= 90 || a < 0) return null;
    final t = math.tan(hDeg * math.pi / 180);
    return k / (1 / n + (2.7 - a / n) / (e * t));
  }
}

// ============================ 3. VENTILATION ==================================
enum FacadeState { free, shared, blind, unknown }

class Facade {
  const Facade(this.dir, this.role, this.state);
  final String dir; // NE, SE, SO, NO
  final String role; // rue, fond, latérale gauche, latérale droite
  final FacadeState state;
}

class VentResult {
  final available = <String>[];
  final unknown = <String>[];
  String? crossAxis;
  final summer = <String>[], winter = <String>[], alternatives = <String>[];
}

class VentilationService {
  static const _opp = {'NE': 'SO', 'SO': 'NE', 'SE': 'NO', 'NO': 'SE'};

  static VentResult analyse({
    required List<Facade> facades,
    String? summerWind,
    String? winterWind,
  }) {
    final v = VentResult();
    for (final f in facades) {
      if (f.state == FacadeState.free) v.available.add(f.dir);
      if (f.state == FacadeState.unknown) v.unknown.add(f.dir);
    }
    // axes dont les DEUX façades sont libres
    final axes = <List<String>>[];
    for (final d in v.available) {
      final o = _opp[d];
      if (o != null && v.available.contains(o) && d.compareTo(o) < 0) axes.add([d, o]);
    }
    if (axes.isNotEmpty) {
      axes.sort((a, b) =>
          (b.contains(summerWind) ? 1 : 0).compareTo(a.contains(summerWind) ? 1 : 0));
      v.crossAxis = '${axes.first[0]}–${axes.first[1]}';
      v.summer.add('Ventilation traversante possible sur l\'axe ${v.crossAxis} '
          'Ventilation traversante possible sur l\'axe ${v.crossAxis}.');
    } else {
      v.alternatives.addAll([
        'Aucun couple de façades opposées libres : prévoir patio, puits de lumière ou conduit de ventilation.',
        'À défaut, ventilation mono-façade avec grandes ouvertures hautes et basses.',
      ]);
    }
    if (summerWind != null && !v.available.contains(summerWind)) {
      v.summer.add('Brise d\'été ($summerWind) : façade non ouvrable, ne pas y prévoir d\'ouverture.');
    }
    if (winterWind != null) {
      v.winter.add(v.available.contains(winterWind)
          ? 'Vent froid d\'hiver ($winterWind) : petites ouvertures hautes, fermables, avec sas d\'entrée.'
          : 'Vent froid d\'hiver ($winterWind) : façade déjà protégée (mitoyenne/aveugle).');
    }
   
    return v;
  }
}

// ============================ 4. VERDICT ======================================
class VerdictResult {
  Verdict verdict = Verdict.insuffisant;
  final reasons = <String>[];
}

class FeasibilityService {
  static VerdictResult assess(UrbanInput i, UrbanResult u, {int? requestedLevels}) {
    final v = VerdictResult();
    if (i.surface <= 0 || (i.ces == null && i.cos == null)) {
      v.reasons.add('Surface ou règles urbaines (CES/COS) absentes.');
      return v; // insuffisant
    }
    final fails = <String>[];
    if (u.finalFootprint != null && u.finalFootprint! <= 0) fails.add('Aucune emprise constructible après retraits.');
    if (u.remainingCos != null && u.remainingCos! < 0) fails.add('Le COS est dépassé par le projet.');
    final lv = requestedLevels ?? i.projectLevels;
    if (u.maxLevels != null && lv > u.maxLevels!) {
      fails.add('Niveaux demandés ($lv) > maximum permis (${u.maxLevels}), limité par : ${u.limiting}.');
    }
    if (fails.isNotEmpty) {
      v.verdict = Verdict.defavorable;
      v.reasons.addAll(fails);
      return v;
    }
       if (i.extensionUnknown) {
      v.verdict = Verdict.insuffisant;
      v.reasons.add('Emprise du bâti existant non renseignée.');
      return v;
    }
    v.verdict = Verdict.favorable;
    v.reasons.add('Toutes les contraintes vérifiées sont respectées.');
    return v;
  }
}