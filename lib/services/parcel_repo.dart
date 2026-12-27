import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Une parcelle du dataset (clé = îlot + numéro de parcelle).
class Parcel {
  Parcel(this.m);
  final Map<String, dynamic> m;

  int get ilot => (m['ilot'] as num).toInt();
  int get numero => (m['parcelle'] as num).toInt();
  String get label => 'Îlot $ilot · Parcelle $numero';

  /// Ligne du dataset prospect (H ≤ L, prospect solaire) pour cette parcelle.
  Map<String, dynamic>? get prospect => ParcelRepo.prospect['$ilot-$numero'];

  /// Référence cadastrale (colonne ref_cadastrale du dataset), si renseignée.
  String? get refCadastrale {
    for (final k in const ['ref_cadastrale', 'ref_cad', 'reference_cadastrale']) {
      final v = m[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
    }
    return null;
  }

  double get surface => (m['surface'] as num?)?.toDouble() ?? 0;
  double? get facade => (m['facade'] as num?)?.toDouble();
  double? get profondeur => (m['profondeur'] as num?)?.toDouble();
    double? get pente {
    final v = (m['pente_pct'] as num?)?.toDouble();
    return v == null ? null : (v <= 1 ? v * 100 : v);
  }
  double? get voieLargeur => (m['voie_largeur'] as num?)?.toDouble();
  double? get hauteurBati => (m['hauteur_bati'] as num?)?.toDouble();
  double? get empriseMax => (m['emprise_max'] as num?)?.toDouble();
  double? get plancherMax => (m['plancher_max'] as num?)?.toDouble();
  double? get empriseConstructible => (m['emprise_constructible'] as num?)?.toDouble();
  double? get empriseExistante => (m['emprise_existante'] as num?)?.toDouble();

  int? get niveaux => (m['niveaux_n'] as num?)?.toInt(); // nombre de niveaux (R+1 = 2)
  int get facadesLibres => (m['facades_libres'] as num?)?.toInt() ?? 0;

  String get orient => (m['orient_facade'] as String?) ?? 'S';
  String? get voie => m['voie'] as String?;
  String? get voieType => m['voie_type'] as String?;
  String? get forme => m['forme'] as String?;
  String? get position => m['position'] as String?;
  String? get occupation => m['occupation'] as String?;
  String? get niveauxLabel => m['niveaux']?.toString();
  String? get etatBati => m['etat_bati'] as String?;
  String? get statut => m['statut'] as String?;
  String? get sol => m['sol'] as String?;
  String get risque => (m['risque'] as String?) ?? '';
  String get risqueCode => (m['risque_code'] as String?) ?? 'aucun'; // aucun | inondation | tassement
  String get constructibilite => (m['constructibilite'] as String?) ?? '';
  bool? get accesVehicule => m['acces_vehicule'] as bool?;
  Map<String, dynamic> get reseaux => (m['reseaux'] as Map?)?.cast<String, dynamic>() ?? const {};
  Map<String, dynamic> get voieStats => (m['voie_stats'] as Map?)?.cast<String, dynamic>() ?? const {};

  String get subtitle {
    final ref = refCadastrale;
    return '${voie ?? 'Voie non renseignée'} · ${surface.round()} m² · ${position ?? ''}'
        '${ref != null ? ' · Réf. $ref' : ''}';
  }
}

class ParcelRepo {
  static List<Parcel> all = const [];
  static Map<String, dynamic> zone = const {};
  static Map<String, dynamic> climat = const {};

  /// Règles POS du dataset prospect (H ≤ L, retraits, hauteur d'étage).
  static Map<String, dynamic> pos = const {};

  /// Lignes du dataset prospect, par clé « îlot-parcelle ».
  static Map<String, Map<String, dynamic>> prospect = {};

  /// Version du jeu de données (clé "version" du JSON, sinon nombre de parcelles).
  static String version = 'non précisée';

  static double? _pos(String k) => (pos[k] as num?)?.toDouble();
  static double? get posFront => _pos('M_limite_front_fond_m');
  static double? get posSide => _pos('r_limite_laterale_m');
  static double? get posFloorH => _pos('hauteur_par_niveau_m');

  static bool get loaded => all.isNotEmpty;

  static Future<void> load() async {
    if (loaded) return;
    final j = jsonDecode(await rootBundle.loadString('assets/parcelles.json'))
        as Map<String, dynamic>;
    zone = Map<String, dynamic>.from(j['zone'] as Map);
    climat = Map<String, dynamic>.from(j['climat'] as Map);
    all = [
      for (final x in (j['parcelles'] as List))
        Parcel(Map<String, dynamic>.from(x as Map))
    ];
    version = j['version']?.toString() ?? 'Beauséjour · ${all.length} parcelles';
    try {
      final d = jsonDecode(await rootBundle.loadString('assets/dataset_prospect_beausejour.json'))
          as Map<String, dynamic>;
      pos = Map<String, dynamic>.from(d['regles'] as Map);
      prospect = {
        for (final x in (d['parcelles'] as List))
          '${(x as Map)['cle_parcelle']}': Map<String, dynamic>.from(x)
      };
    } catch (_) {
      // dataset prospect absent : le rapport fonctionne sans
    }
  }

  static String _norm(String s) {
    const from = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
    const to = 'aaaaaaceeeeiiiinooooouuuuyy';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString().replaceAll(RegExp(r"[^a-z0-9]+"), ' ').trim();
  }

  /// Recherche : référence cadastrale, ou des nombres (îlot et/ou n° de parcelle)
  /// et/ou un morceau du nom de la voie.
  static List<Parcel> search(String q) {
    final tokens = _norm(q).split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return all;
    final byNum = all.where((p) {
      final voie = _norm(p.voie ?? '');
      return tokens.every((t) {
        final n = int.tryParse(t);
        return n != null ? (p.ilot == n || p.numero == n) : voie.contains(t);
      });
    }).toList();
    if (byNum.isNotEmpty) return byNum;
    final compact = tokens.join();
    return all.where((p) {
      final r = p.refCadastrale;
      return r != null && _norm(r).replaceAll(' ', '').contains(compact);
    }).toList();
  }

  /// Voies classées par nombre de parcelles (pour les raccourcis de recherche).
  static List<String> topVoies([int max = 8]) {
    final c = <String, int>{};
    for (final p in all) {
      final v = p.voie;
      if (v != null && v != 'Non renseignée') c[v] = (c[v] ?? 0) + 1;
    }
    final l = c.keys.toList()..sort((a, b) => c[b]!.compareTo(c[a]!));
    return l.take(max).toList();
  }
}