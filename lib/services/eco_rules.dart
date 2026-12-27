import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;

import 'parcel_repo.dart';
import 'report_engine.dart';

/// Recommandation complémentaire (même forme que Rec du moteur de rapport).
class ExtraRec {
  const ExtraRec(this.label, this.text, this.level);
  final String label, text;
  final Level level;
}

/// Section complémentaire : « Matériaux et système constructif » ou « Jardin et végétation ».
class ExtraSection {
  const ExtraSection({
    required this.kind,
    required this.title,
    required this.data,
    required this.recs,
    this.notes = const [],
    this.materialIds = const [],
  });
  final String kind; // 'materials' | 'garden'
  final String title;
  final List<(String, String)> data;
  final List<ExtraRec> recs;
  final List<String> notes;
  final List<String> materialIds; // matériaux recommandés (pour le Store)
}

class _Cand {
  _Cand(this.id, this.role, this.bal, this.chp, this.grn);
  final String id, role;
  final double bal, chp, grn; // scores équilibré / économique / écologique
}

/// Moteur : parcelle + projet + règles (EcoBuild_Recommendation_Rules),
/// base matériaux (EcoBuild_Algeria_Materials_DB) et jardin (EcoBuild_Garden_Vegetation_Annaba).
///
/// Assets attendus : assets/recommendation_rules.json, assets/materials.json,
/// assets/garden_vegetation.json
class EcoRules {
  static Map<String, dynamic>? _rules, _garden;
  static Map<String, Map<String, dynamic>> _mats = {};
  static bool _loaded = false;

  static Future<dynamic> _asset(String path) async {
    try {
      return jsonDecode(await rootBundle.loadString(path));
    } catch (_) {
      return null;
    }
  }

  static Future<void> _load() async {
    if (_loaded) return;
    final r = await _asset('assets/recommendation_rules.json');
    final g = await _asset('assets/garden_vegetation.json');
    final m = await _asset('assets/materials.json');
    if (r is Map) _rules = Map<String, dynamic>.from(r);
    if (g is Map) _garden = Map<String, dynamic>.from(g);
    if (m is Map && m['materials'] is List) {
      _mats = {
        for (final x in (m['materials'] as List))
          if (x is Map) '${x['id']}': Map<String, dynamic>.from(x),
      };
    }
    _loaded = _rules != null || _garden != null;
  }

  /// Sections complémentaires pour une parcelle et un projet.
  static Future<List<ExtraSection>> build({
    required Parcel p,
    required String goalKey,
    required Report report,
  }) async {
    await _load();
    final out = <ExtraSection>[];
    try {
      final m = _materials(p, report);
      if (m != null) out.add(m);
    } catch (e, s) {
      debugPrint('EcoRules matériaux : $e\n$s');
    }
    try {
      if (goalKey != 'hangar') {
        final g = _gardenSection(p, report);
        if (g != null) out.add(g);
      }
    } catch (e, s) {
      debugPrint('EcoRules jardin : $e\n$s');
    }
    return out;
  }

  /// Fiche d'un matériau de la base (disponible après [build]).
  static Map<String, dynamic>? material(String id) => _mats[id];

  // ============================================================ utilitaires
  static num? _n(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}'.trim());
  static String _s(dynamic v) => v == null ? '' : '$v';

  static String _norm(String s) {
    const from = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
    const to = 'aaaaaaceeeeiiiinooooouuuuyy';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString();
  }

  static String _fmt(num v) {
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  static String _trim(num v) => v == v.roundToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);

  static List<Map<String, dynamic>> _list(Map<String, dynamic>? src, String key) {
    final l = src?[key];
    if (l is! List) return const [];
    return [for (final x in l) if (x is Map) Map<String, dynamic>.from(x)];
  }

  // ====================================================== évaluateur de règles
  static bool _cmp(dynamic have, String op, String want) {
    if (have == null) return false;
    final w = want.trim();
    if (op == 'contains') return '$have'.toUpperCase().contains(w.toUpperCase());
    final hn = have is num ? have : null;
    final wn = num.tryParse(w);
    if (hn != null && wn != null) {
      switch (op) {
        case '=':
          return hn == wn;
        case '<>':
          return hn != wn;
        case '<':
          return hn < wn;
        case '<=':
          return hn <= wn;
        case '>':
          return hn > wn;
        case '>=':
          return hn >= wn;
      }
    }
    final h = '$have'.toLowerCase(), x = w.toLowerCase();
    if (op == '=') return h == x;
    if (op == '<>') return h != x;
    return false;
  }

  static bool _atom(String a, Map<String, dynamic> ctx, String ct) {
    final t = a.trim();
    final mIn = RegExp(r'^(\w+)\s+in\s+(.+)$').firstMatch(t);
    if (mIn != null) {
      final v = mIn.group(1)!;
      final list = mIn.group(2)!.toLowerCase();
      if (v == 'construction_type') {
        return list.contains('rc') && const {'CT-01', 'CT-02', 'CT-05'}.contains(ct);
      }
      final have = ctx[v];
      if (have == null) return false;
      return list.split(',').map((e) => e.trim()).contains('$have'.toLowerCase());
    }
    final m = RegExp(r'^(\w+)\s*(<>|<=|>=|=|<|>)\s*(.+)$').firstMatch(t);
    if (m == null) return true; // texte libre (ex. « interior partitions »)
    return _cmp(ctx[m.group(1)], m.group(2)!, m.group(3)!);
  }

  static bool _expr(String e, Map<String, dynamic> ctx, String ct, {required bool emptyIs}) {
    final t = e.trim();
    if (t.isEmpty || t.toLowerCase() == 'none') return emptyIs;
    if (t.toLowerCase() == 'always') return true;
    return t
        .split(RegExp(r'\s+OR\s+'))
        .any((o) => o.split(RegExp(r'\s+AND\s+')).every((a) => _atom(a, ctx, ct)));
  }

  static bool _modMatch(Map m, Map<String, dynamic> ctx, String factorKey, String valueKey) {
    final have = ctx[_s(m[factorKey])];
    if (have == null) return false;
    final val = _s(m[valueKey]);
    final mm = RegExp(r'^(>=|<=|>|<)\s*(.+)$').firstMatch(val);
    if (mm != null) return _cmp(have, mm.group(1)!, mm.group(2)!);
    return '$have'.toLowerCase() == val.toLowerCase();
  }

  // ================================================================ contexte
  static String? _terrain(String? sol) {
    final s = _norm(sol ?? '');
    if (s.contains('gneiss')) return 'gneiss';
    if (s.contains('schiste')) return 'rock'; // roche altérée : traitée comme roche
    if (s.contains('argil')) return 'clay';
    if (s.contains('sabl')) return 'sand';
    if (s.contains('roch') || s.contains('calcair') || s.contains('gres')) return 'rock';
    return null;
  }

  static (String, bool) _seaDist() {
    for (final e in ParcelRepo.climat.entries) {
      final k = _norm(e.key);
      if (k.contains('mer') && !k.contains('amer')) {
        final v = _n(e.value);
        if (v != null) {
          final km = v > 100 ? v / 1000 : v;
          return (km < 1 ? 'lt1km' : (km <= 5 ? '1to5km' : 'gt5km'), false);
        }
      }
    }
    return ('1to5km', true);
  }

  static Map<String, dynamic> _context(Parcel p, Report r, List<String> notes) {
    final floors = r.targetLevels;
    final terrain = _terrain(p.sol);
    if (terrain == null) {
      notes.add('Type de sol « ${p.sol ?? 'non renseigné'} » non reconnu comme sable, argile, roche ou gneiss : aucun ajustement lié au terrain.');
    }
    final sea = _seaDist();
    if (sea.$2) {
      notes.add('Distance à la mer non renseignée dans le dataset : hypothèse 1 à 5 km (si moins de 1 km, le ciment résistant aux sulfates devient prioritaire).');
    }
    var concrete = r.capacityM2 * 0.3;
    if (concrete <= 0) concrete = p.surface * floors * 0.6 * 0.3;
    return {
      'terrain': terrain,
      'sea_dist': sea.$1,
      'sea_assumed': sea.$2,
      'floors': floors,
      'budget': 'medium',
      'soil_aggressive': 'false',
      'flood_or_high_water_table': p.risqueCode == 'inondation' ? 'true' : 'false',
      'concrete_volume_m3': concrete,
      'climate': 'humid_mediterranean_coast',
      'seismic': 'true',
      'soil_test_passed': 'false',
      'stone_source_nearby': 'false',
      'roof_type': 'terrace',
      'precast': 'false',
      'blocks_purchased': 'false',
    };
  }

  // ============================================================== MATÉRIAUX
  static const _terrainFr = {'clay': 'Argile', 'sand': 'Sable', 'rock': 'Roche', 'gneiss': 'Gneiss'};
  static const _seaFr = {'lt1km': 'moins de 1 km', '1to5km': '1 à 5 km', 'gt5km': 'plus de 5 km'};
  static const _levelFr = {
    'Low': 'faible',
    'Low–Medium': 'faible à moyen',
    'Medium': 'moyen',
    'Medium–High': 'moyen à élevé',
    'High': 'élevé',
  };
  static const _profileFr = {
    'Cheapest': 'le plus économique',
    'Greenest': 'le plus écologique',
    'Balanced': 'le plus équilibré',
  };
  static const _ctDesc = {
    'CT-01': 'Poteaux-poutres en béton armé, planchers à hourdis, murs en brique creuse.',
    'CT-02': 'Ossature en béton armé avec remplissage en blocs de terre comprimée stabilisée (BTC).',
    'CT-03': 'Murs porteurs en BTC avec chaînages en béton armé.',
    'CT-04': 'Murs porteurs en pierre locale avec chaînages en béton armé.',
    'CT-05': 'Ossature en béton armé avec ciment ECOPlanet, brique 12 trous, isolation liège ou EPS et enduit chaux-ciment.',
  };
  static const _ctWarn = {
    'CT-01': 'Point faible thermique : prévoir une isolation en toiture et en murs. Ancrer les murs de remplissage pour la sécurité sismique.',
    'CT-02': 'Prix du BTC très incertain ; soubassement et enduit chaux-ciment nécessaires. La structure reste en béton armé.',
    'CT-03': "2 niveaux maximum ; limites strictes sur les ouvertures et les longueurs de murs ; vérifier le RPA 99/2003 ; soubassement en pierre ou en béton obligatoire ; à protéger à moins d'environ 1 km de la mer.",
    'CT-04': "Lourd et fragile au séisme : ingénieur indispensable ; faible isolation (ajouter une couche isolante) ; main-d'œuvre qualifiée.",
    'CT-05': "Surcoût d'isolation ; approvisionnement en liège limité, EPS en solution de repli.",
  };
  static const _ctCond = {
    'CT-02': 'si les blocs sont achetés ou le sol validé par un essai',
    'CT-03': 'après essai de laboratoire du sol, hors zone inondable',
    'CT-04': 'terrain rocheux, ingénieur indispensable',
  };

  static String _unitFr(String u) => u
      .replaceAll('tractor load (volume not stated)', 'charge de tracteur')
      .replaceAll('quarry gate', 'carrière')
      .replaceAll('bag', 'sac')
      .replaceAll('unit', 'unité');

  static String _name(String id) => _s(_mats[id]?['name_fr']).isEmpty ? id : _s(_mats[id]!['name_fr']);

  static String _priced(String id) {
    final m = _mats[id];
    if (m == null) return id;
    final avg = _n(m['price_avg_DZD']);
    if (avg == null) return '${m['name_fr']} (prix non publié)';
    return '${m['name_fr']} (~${_fmt(avg)} DA / ${_unitFr(_s(m['unit']))})';
  }

  static int? _maxLevels(String s) {
    final m = RegExp(r'R\+(\d+)').firstMatch(s);
    return m == null ? null : int.parse(m.group(1)!) + 1;
  }

  static String _maxFloorsFr(String s) {
    final m = RegExp(r'R\+(\d+)').firstMatch(s);
    if (m == null) return s;
    return 'R+${m.group(1)}${s.contains('engineer') ? ' (davantage avec un ingénieur)' : ''}';
  }

  static bool _excluded(String targetType, String target, Map<String, dynamic> ctx) {
    for (final m in _list(_rules, 'context_modifiers')) {
      if (_s(m['effect']) == 'exclude' &&
          _s(m['target_type']) == targetType &&
          _s(m['target']) == target &&
          _modMatch(m, ctx, 'factor', 'value')) {
        return true;
      }
    }
    return false;
  }

  static double _delta(String mid, Map<String, dynamic> ctx) {
    var d = 0.0;
    final tier = _s(_mats[mid]?['cost_tier']);
    for (final m in _list(_rules, 'context_modifiers')) {
      final eff = _s(m['effect']);
      if (eff != 'adjust' && eff != 'conditional_boost') continue;
      final tt = _s(m['target_type']), tg = _s(m['target']);
      final hit = (tt == 'material' && tg == mid) || (tt == 'cost_tier' && tier.isNotEmpty && tg == tier);
      if (hit && _modMatch(m, ctx, 'factor', 'value')) d += (_n(m['score_delta']) ?? 0).toDouble();
    }
    return d;
  }

  static ExtraSection? _materials(Parcel p, Report r) {
    final rules = _rules;
    if (rules == null || _mats.isEmpty) return null;
    final notes = <String>[];
    final ctx = _context(p, r, notes);
    final floors = ctx['floors'] as int;
    final terrain = ctx['terrain'] as String?;
    final flood = ctx['flood_or_high_water_table'] == 'true';

    // ---- systèmes constructifs admissibles
    final eligible = <Map<String, dynamic>>[];
    for (final c in _list(rules, 'construction_types')) {
      final id = _s(c['ct_id']);
      final maxL = _maxLevels(_s(c['recommended_max_floors']));
      if (maxL != null && floors > maxL && id != 'CT-01') continue;
      if (_excluded('construction_type', id, ctx)) continue;
      if (id == 'CT-03' && !(!flood && (terrain == 'clay' || terrain == 'sand'))) continue;
      if (id == 'CT-04' && !(terrain == 'rock' || terrain == 'gneiss')) continue;
      eligible.add(c);
    }
    if (eligible.isEmpty) return null;
    final main = eligible.firstWhere((c) => c['ct_id'] == 'CT-05',
        orElse: () => eligible.firstWhere((c) => c['ct_id'] == 'CT-01', orElse: () => eligible.first));
    final ctId = _s(main['ct_id']);

    final recs = <ExtraRec>[];
    final ids = <String>{};

    // ---- système constructif
    final warn = StringBuffer();
    if (ctId == 'CT-01' && floors > 5) {
      warn.write('Au-delà de R+4 : étude par un ingénieur structure indispensable. ');
    }
    // hauteur conseillée = min(système, limite de hauteur POS H ≤ L)
    final sysMaxStr = _s(main['recommended_max_floors']);
    final sysMax = _maxLevels(sysMaxStr);
    final lim = r.maxLevels;
    final hShown = (sysMax != null && lim != null && lim < sysMax)
        ? 'R+${lim - 1} (limite du règlement : hauteur ou COS ; le système permet ${_maxFloorsFr(sysMaxStr)})'
        : _maxFloorsFr(sysMaxStr);
    recs.add(ExtraRec(
      'Système constructif conseillé : ${main['name_fr']}',
      '${_ctDesc[ctId] ?? _s(main['structural_system'])}\n'
      'Hauteur conseillée : $hShown · '
      'Coût relatif : ${_levelFr[_s(main['relative_cost'])] ?? _s(main['relative_cost'])} · '
      'Durabilité : ${_levelFr[_s(main['relative_sustainability'])] ?? _s(main['relative_sustainability'])}\n'
      '${warn}Attention : ${_ctWarn[ctId] ?? _s(main['limits_and_warnings'])}\n'
      'Dispositions parasismiques obligatoires (RPA 99 version 2003, zone IIa).',
      Level.ok,
    ));

    final others = eligible.where((c) => c['ct_id'] != ctId).toList();
    if (others.isNotEmpty) {
      recs.add(ExtraRec(
        'Autres systèmes possibles',
        [
          for (final c in others)
            '• ${c['name_fr']} (${_maxFloorsFr(_s(c['recommended_max_floors']))}) : '
                '${_ctCond[_s(c['ct_id'])] ?? _profileFr[_s(c['best_profile'])] ?? ''}',
        ].join('\n'),
        Level.info,
      ));
    }

    // ---- éléments constructifs
    for (final el in _list(rules, 'elements')) {
      final elId = _s(el['element_id']);
      final cands = <_Cand>[];
      final avoid = <String>{};
      final required = <String>[];
      final support = <String>[];

      for (final x in _list(rules, 'element_rules')) {
        if (_s(x['element_id']) != elId) continue;
        final cts = _s(x['construction_types']);
        if (cts != 'ALL' && !cts.split(',').map((e) => e.trim()).contains(ctId)) continue;
        final mid = _s(x['material_id']);
        final role = _s(x['role']);
        if (!_expr(_s(x['applies_when']), ctx, ctId, emptyIs: true)) continue;
        if (role == 'avoid') {
          avoid.add(_name(mid));
          continue;
        }
        if (_expr(_s(x['exclude_when']), ctx, ctId, emptyIs: false)) continue;
        if (_excluded('material', mid, ctx)) continue;
        final d = _delta(mid, ctx);
        double sc(String k) => (_n(x[k]) ?? _n(x['suitability_1to5']) ?? 3).toDouble() + d;
        if (role == 'required') {
          required.add(_name(mid));
          ids.add(mid);
        } else if (role == 'supporting') {
          support.add(_name(mid));
        } else {
          cands.add(_Cand(mid, role, sc('score_balanced'), sc('score_cheapest'), sc('score_green')));
        }
      }

      final prim = cands.where((c) => c.role == 'primary').toList()..sort((a, b) => b.bal.compareTo(a.bal));
      final alt = cands.where((c) => c.role != 'primary').toList()..sort((a, b) => b.bal.compareTo(a.bal));
      final pool = [...prim, ...alt];
      if (pool.isEmpty && required.isEmpty) continue;

      final best = prim.isNotEmpty ? prim.first : (alt.isNotEmpty ? alt.first : null);
      _Cand? cheapest, greenest;
      for (final c in pool) {
        if (cheapest == null || c.chp > cheapest.chp) cheapest = c;
        if (greenest == null || c.grn > greenest.grn) greenest = c;
      }

      final lines = <String>[];
      final used = <String>{};
      if (best != null) {
        lines.add('Recommandé : ${_priced(best.id)}');
        used.add(best.id);
        ids.add(best.id);
      }
      if (cheapest != null && !used.contains(cheapest.id)) {
        lines.add('Plus économique : ${_priced(cheapest.id)}');
        used.add(cheapest.id);
        ids.add(cheapest.id);
      }
      if (greenest != null && !used.contains(greenest.id)) {
        lines.add('Plus écologique : ${_priced(greenest.id)}');
        used.add(greenest.id);
        ids.add(greenest.id);
      }
      final rest = pool.where((c) => !used.contains(c.id)).toList();
      if (rest.isNotEmpty) lines.add('Alternative : ${_name(rest.first.id)}');
      if (required.isNotEmpty) lines.add('Obligatoire : ${required.toSet().join(', ')}');
      if (support.isNotEmpty) lines.add('En complément : ${support.toSet().join(', ')}');
      if (avoid.isNotEmpty) lines.add('À éviter : ${avoid.join(', ')}');

      var level = best != null ? Level.ok : Level.info;
      for (final m in _list(rules, 'context_modifiers')) {
        if (_s(m['effect']) == 'require' && _s(m['target_type']) == 'element' && _s(m['target']) == elId &&
            _modMatch(m, ctx, 'factor', 'value')) {
          lines.insert(0, 'Obligatoire sous ce climat méditerranéen humide.');
          level = Level.warn;
        }
      }
      recs.add(ExtraRec(_s(el['name_fr']), lines.join('\n'), level));
    }

    if (ctx['sea_dist'] == 'lt1km') {
      recs.add(const ExtraRec(
        'Zone littorale (moins de 1 km de la mer)',
        "Armatures avec enrobage renforcé ; ciment résistant aux sulfates et aux chlorures ; éviter la terre crue et les blocs de terre non protégés.",
        Level.warn,
      ));
    }

    // ---- hypothèses et limites
    notes.add('Hypothèses : budget moyen, sol non agressif (à confirmer par analyse chimique), toiture terrasse, essai de sol pour blocs de terre non réalisé. Elles peuvent changer les choix.');
    notes.add('Volume de béton estimé à environ 0,3 m³ par m² de plancher ; le béton prêt à l\'emploi devient intéressant à partir de 10 m³.');
    notes.add('Prix : moyennes publiées (Q4 2026), certaines sont des estimations ; à vérifier localement. Notes d\'adéquation : avis d\'ingénierie à valider avec un ingénieur (RPA 99/2003).');

    return ExtraSection(
      kind: 'materials',
      title: 'Matériaux et système constructif',
      data: [
        ('Terrain', terrain == null ? 'non reconnu' : '${_terrainFr[terrain]}${p.sol != null ? ' (${p.sol})' : ''}'),
        ('Distance à la mer', '${_seaFr[ctx['sea_dist']]}'),
        ('Niveaux du projet', 'R+${floors - 1}'),
        ('Nappe / inondation', flood ? 'risque signalé' : 'non signalé'),
        ('Béton', '~${_fmt(ctx['concrete_volume_m3'] as num)} m³'),
        ('Climat', 'méditerranéen humide côtier'),
      ],
      recs: recs,
      notes: const [],
      materialIds: ids.toList(),
    );
  }

  // ================================================================== JARDIN
  static ExtraSection? _gardenSection(Parcel p, Report r) {
    final g = _garden;
    if (g == null) return null;
    final plants = _list(g, 'plants');
    final zones = _list(g, 'garden_zones');
    if (plants.isEmpty || zones.isEmpty) return null;

    final notes = <String>[];
    final ctx = _context(p, r, <String>[]);
    final terrain = ctx['terrain'] as String?;
    final clay = terrain == 'clay';
    final sea = ctx['sea_dist'] as String;

    // emprise : celle du rapport (cohérente avec le reste), sinon la base
    final emprise = r.footprintM2 > 0 ? r.footprintM2 : (p.empriseConstructible ?? p.empriseMax);
    final area = emprise != null ? math.max(0.0, p.surface - emprise) : p.surface * 0.2;
    if (emprise == null) notes.add('Emprise inconnue : surface de jardin estimée à 20 % de la parcelle.');
    if (!r.footprintConfirmed) {
      notes.add("Emprise non confirmée (dimensions de la parcelle à relever) : la surface de jardin est indicative.");
    }
    notes.add('Surface de jardin estimée = parcelle moins emprise possible (retraits compris) ; distances plantes-fondations limitées selon cet espace (hypothèse).');
    notes.add('Les caractéristiques des plantes sont indicatives (source E0 = estimation) ; statut local et statut envahissant sont sourcés. À valider avec un pépiniériste local.');

    final cg = <String, dynamic>{
      'sea_dist': sea,
      'soil': terrain,
      'plot_size_m2': p.surface,
      'always': 'true',
    };

    final maxDist = area < 40 ? 3.0 : (area < 100 ? 6.0 : (area < 250 ? 10.0 : 20.0));

    // zones pertinentes selon l'espace disponible
    bool zoneOn(String id) {
      switch (id) {
        case 'Z-01':
          return area >= 3;
        case 'Z-03':
        case 'Z-04':
        case 'Z-11':
          return area >= 10;
        case 'Z-10':
          return area >= 15;
        case 'Z-12':
          return area >= 20;
        case 'Z-09':
          return area >= 40;
        case 'Z-02':
          return area >= 60;
        case 'Z-08':
          return area >= 80;
        case 'Z-05':
          return area >= 100 || sea == 'lt1km';
        case 'Z-06':
          return sea == 'lt1km';
        case 'Z-07':
          return (p.pente ?? 0) >= 8;
      }
      return false;
    }

    double? score(Map<String, dynamic> pl) {
      var s = (_n(pl['garden_index']) ?? 3).toDouble();
      for (final m in _list(g, 'context_modifiers')) {
        final eff = _s(m['effect']);
        if (eff != 'exclude' && eff != 'adjust') continue;
        if (!_modMatch(m, cg, 'context_factor', 'context_value')) continue;
        if (!_cmp(pl[_s(m['plant_attribute'])], _s(m['operator']), _s(m['threshold']))) continue;
        if (eff == 'exclude') return null;
        s += (_n(m['score_delta']) ?? 0).toDouble();
      }
      return s;
    }

    bool zoneOk(Map<String, dynamic> pl, Map<String, dynamic> z) {
      final zid = _s(z['zone_id']);
      final tag = _s(z['required_use_tag']);
      if (tag.isNotEmpty && tag != 'None' && !((pl['uses'] as List?) ?? const []).contains(tag)) return false;
      final mw = _n(z['max_water_need']);
      if (mw != null && (_n(pl['water_need_1to5']) ?? 3) > mw) return false;
      final ms = _n(z['min_salt_tol']);
      if (ms != null && (_n(pl['salt_tol_1to5']) ?? 0) < ms) return false;
      final mwi = _n(z['min_wind_tol']);
      if (mwi != null && (_n(pl['wind_tol_1to5']) ?? 0) < mwi) return false;
      final fl = _s(z['allowed_flammability']);
      if (fl.isNotEmpty && fl != 'None' && !fl.split(',').map((e) => e.trim()).contains(_s(pl['flammability']))) {
        return false;
      }
      // petit jardin : jamais d'espèce très inflammable (« à tenir à plus de 10 m de la maison »)
      if (_s(pl['flammability']) == 'Haute' && maxDist < 20) return false;
      final ex = _s(z['excluded_root_classes']);
      if (ex.isNotEmpty && ex != 'None' && ex.split(',').map((e) => e.trim()).contains(_s(pl['root_class']))) {
        return false;
      }
      final dist = (_n(pl[clay ? 'min_dist_foundation_clay_m' : 'min_dist_foundation_other_m']) ?? 0).toDouble();
      final limit = zid == 'Z-01'
          ? 3.0
          : zid == 'Z-02'
              ? 10.0
              : (zid == 'Z-05' || zid == 'Z-06' || zid == 'Z-07')
                  ? 99.0
                  : maxDist;
      return dist <= limit;
    }

    String line(Map<String, dynamic> pl) {
      final parts = <String>['${pl['name_fr']} (${pl['name_latin']})'];
      final h = _n(pl['height_max_m']);
      if (h != null) parts.add('${_trim(h)} m max');
      final d = _n(pl[clay ? 'min_dist_foundation_clay_m' : 'min_dist_foundation_other_m']);
      if (d != null && d > 0) parts.add('à ≥ ${_trim(d)} m des fondations');
      if (_s(pl['hazards']).toUpperCase().contains('TOXIQUE')) parts.add('toxique');
      final nc = _s(pl['native_code']);
      if (nc == 'N1' || nc == 'N2') parts.add('locale');
      return '• ${parts.join(' · ')}';
    }

    final recs = <ExtraRec>[];
    final used = <String>{};

    if (area < 5) {
      recs.add(const ExtraRec(
        'Peu de place au sol',
        "Presque toute la parcelle est constructible : privilégier des plantes grimpantes sur façade ou grillage, des bacs et des toitures végétalisées.",
        Level.info,
      ));
    }

    for (final z in zones) {
      if (!zoneOn(_s(z['zone_id']))) continue;

      // zones « façade » : seulement si une façade libre est du bon côté
      final zn = _norm(_s(z['zone']));
      final need = zn.contains('facade sud')
          ? const ['S', 'SE', 'SO']
          : (zn.contains('facade ouest') ? const ['O', 'SO'] : null);
      if (need != null && r.freeDirs.isNotEmpty && !r.freeDirs.any(need.contains)) continue;

      final scored = <(Map<String, dynamic>, double)>[];
      for (final pl in plants) {
        if (_s(pl['recommendation']) == 'Éviter') continue;
        final s = score(pl);
        if (s == null || !zoneOk(pl, z)) continue;
        scored.add((pl, s));
      }
      scored.sort((a, b) => b.$2.compareTo(a.$2));
      // pas de plante répétée d'une zone à l'autre
      final picks = scored
          .where((e) => !used.contains(_s(e.$1['plant_id'])))
          .map((e) => e.$1)
          .take(3)
          .toList();
      if (picks.isEmpty) continue;
      for (final pl in picks) {
        used.add(_s(pl['plant_id']));
      }
      final why = _s(z['rationale']);
      recs.add(ExtraRec(
        _s(z['zone']),
        '${why.isEmpty || why == 'None' ? '' : '$why\n'}${picks.map(line).join('\n')}',
        Level.ok,
      ));
    }

    // à éviter
    final avoidNames = [for (final pl in plants) if (_s(pl['recommendation']) == 'Éviter') _s(pl['name_fr'])];
    final flam = [
      for (final pl in plants)
        if (_s(pl['flammability']) == 'Haute' && _s(pl['recommendation']) != 'Éviter') _s(pl['name_fr'])
    ];
    if (avoidNames.isNotEmpty || flam.isNotEmpty) {
      recs.add(ExtraRec(
        'Plantes à éviter',
        [
          if (avoidNames.isNotEmpty) 'Envahissantes ou à risque : ${avoidNames.take(8).join(', ')}.',
          if (flam.isNotEmpty) 'Très inflammables (à tenir à plus de 10 m de la maison) : ${flam.take(6).join(', ')}.',
        ].join('\n'),
        Level.warn,
      ));
    }

    if (recs.isEmpty) return null;

    // climat
    final data = <(String, String)>[('Surface du jardin', '${area.round()} m²')];
    for (final k in const ['Köppen', 'Précipitations annuelles', 'Période sèche', 'Ensoleillement']) {
      for (final c in _list(g, 'climate')) {
        if (_s(c['indicator']).contains(k)) {
          final label = _s(c['indicator']).replaceAll('Classification de ', '');
          data.add((label, _s(c['value'])));
          break;
        }
      }
    }

    return ExtraSection(
      kind: 'garden',
      title: 'Jardin et végétation',
      data: data,
      recs: recs,
      notes: const [],
    );
  }
}