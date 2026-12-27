import 'dart:math' as math;

import 'parcel_repo.dart';
import 'pdf_text.dart';
import 'urban_calc.dart';

/// Rapport EcoBuild : construit à partir des données de la parcelle,
/// du règlement de Beauséjour, du climat, du sol, des risques et de la photo.
/// Aucun appel réseau : les chiffres sont calculés, donc stables.

enum Level { ok, info, warn, risk }

class Rec {
  const Rec(this.label, this.text, [this.level = Level.info]);
  final String label;
  final String text;
  final Level level;
}

class Section {
  const Section(this.title, this.data, this.recs);
  final String title;
  final List<(String, String)> data;
  final List<Rec> recs;
}

class Report {
  const Report({
    required this.sections,
    required this.verdict,
    required this.verdictText,
    required this.studies,
    required this.notes,
    required this.capacityM2,
    required this.targetLevels,
    this.verdictReasons = const [],
    this.reliability = const [],
    this.sources = const [],
    this.footprintM2 = 0,
    this.footprintConfirmed = false,
    this.dimsReliable = true,
    this.maxLevels,
    this.freeDirs = const [],
  });
  final List<Section> sections;
  final String verdict;
  final String verdictText;
  final List<String> verdictReasons;
  final List<(String, String)> reliability;
  final List<String> sources;
  final List<String> studies;
  final List<String> notes;
  final double capacityM2;
  final int targetLevels;
  final double footprintM2;
  final bool footprintConfirmed;
  final bool dimsReliable;
  final int? maxLevels;
  final List<String> freeDirs;
}

class ReportEngine {
  static const _dirs = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
  static const _fr = {
    'N': 'nord', 'NE': 'nord-est', 'E': 'est', 'SE': 'sud-est',
    'S': 'sud', 'SO': 'sud-ouest', 'O': 'ouest', 'NO': 'nord-ouest',
  };
  static const _goalLevels = {
    'villa': 2, 'auto_construction': 3, 'immeuble': 4, 'commerce_habitation': 3,
    'maison_rurale': 2, 'maison_saharienne': 2, 'hangar': 1,
  };

  /// Hauteur d'un niveau (m) : 9 m de hauteur max = 2 niveaux = R+1.
  static const floorHeight = 3.5;

  // ---------------------------------------------------------------- helpers
  static int ang(String? d) {
    final i = _dirs.indexOf(d ?? '');
    return (i < 0 ? 4 : i) * 45;
  }

  static String dirOf(int deg) => _dirs[(((deg % 360) + 360) % 360) ~/ 45];

  static int _gap(int a, int b) {
    final d = (((a - b) % 360) + 360) % 360;
    return d > 180 ? 360 - d : d;
  }

  static String _f(num v, [int d = 0]) => v.toStringAsFixed(d).replaceAll('.', ',');
  static String _m(double? v, [String u = 'm', int d = 0]) => v == null ? '-' : '${_f(v, d)} $u';
  static String rn(int n) => n <= 1 ? 'RDC' : 'R+${n - 1}';
  static String fr(String d) => '${_fr[d] ?? d} ($d)';
  static String _pl(num n, String w) => PdfText.plural(n, w);

  static String _advice(String d, String deb) => switch (d) {
        'S' => 'séjour et grandes baies, avec un débord horizontal de $deb m',
        'SE' => 'séjour ou cuisine, baies généreuses et débord horizontal de $deb m',
        'SO' => "baies réduites et protections verticales mobiles (volets, claustras) contre le soleil bas d'été",
        'E' => 'chambres ou cuisine, lames verticales contre le soleil du matin',
        'O' => 'pas de séjour : vitrage limité à 10-15 % de la façade, protections verticales',
        'NE' => 'chambres ou cuisine, lumière douce sans surchauffe',
        'NO' => "peu d'ouvertures et bonne isolation (vents froids d'hiver)",
        _ => 'locaux de service, escalier, ouvertures modestes',
      };

  static (FacadeState, FacadeState) _sides(Parcel p, Map<String, dynamic> photo, bool photoOk) {
    final n = p.facadesLibres;
    FacadeState base() =>
        n <= 2 ? FacadeState.shared : (n == 3 ? FacadeState.unknown : FacadeState.free);
    FacadeState one(String k) =>
        (photoOk && photo['limite_$k'] == 'mur_aveugle') ? FacadeState.blind : base();
    return (one('gauche'), one('droite'));
  }

  static String _relLabel(String k) => switch (k) {
        'surface' => 'Surface',
        'ces_cos' => 'CES / COS',
        'dimensions' => 'Dimensions de la parcelle',
        'retraits' => 'Retraits',
        'bati_existant' => 'Bâti existant',
        _ => k,
      };

  // ------------------------------------------------------------------ build
  static Report build({
    required Parcel p,
    required String goalKey,
    required String goalLabel,
    Map<String, dynamic> photo = const {},
    bool photoProvided = false,
  }) {
    final zone = ParcelRepo.zone;
    final cl = ParcelRepo.climat;
    double? zd(String k) => (zone[k] as num?)?.toDouble();
    double? cd(String k) => (cl[k] as num?)?.toDouble();

    final conf = (photo['confiance_globale'] as num?)?.toDouble() ?? 0;
    final photoOk = photo['photo_exploitable'] == true && conf >= 0.4;
    final notes = <String>[];
    final studies = <String>[];

    // --- géométrie / orientation
    final o = p.orient;
    final a = ang(o);
    final faces = <(String, String)>[
      ('sur rue', o),
      ('arrière', dirOf(a + 180)),
      ('latérale gauche', dirOf(a + 90)),
      ('latérale droite', dirOf(a - 90)),
    ];
    final sides = _sides(p, photo, photoOk);
    final fac = <Facade>[
      Facade(faces[0].$2, 'sur rue', FacadeState.free),
      Facade(faces[1].$2, 'arrière', FacadeState.free),
      Facade(faces[2].$2, 'latérale gauche', sides.$1),
      Facade(faces[3].$2, 'latérale droite', sides.$2),
    ];
    final stOf = {for (final f in fac) f.dir: f.state};
    bool freeDir(String d) => stOf[d] == FacadeState.free;

    final usable = faces.where((f) => freeDir(f.$2)).toList();
    var best = usable.isEmpty ? faces.first : usable.first;
    for (final f in usable) {
      if (_gap(ang(f.$2), 180) < _gap(ang(best.$2), 180)) best = f;
    }
    final opposite = faces.firstWhere(
        (f) => f.$2 == dirOf(ang(best.$2) + 180) && freeDir(f.$2),
        orElse: () => faces[1]);

    final ete = cd('soleil_midi_ete_deg') ?? 76.5;
    final hiv = cd('soleil_midi_hiver_deg') ?? 29.6;
    final deb = (2 / math.tan(ete * math.pi / 180) * 20).ceil() / 20;
    final ombreHiv = deb * math.tan(hiv * math.pi / 180);

    // =============================================================== URBAIN
    // Hauteur : règle POS H ≤ L (largeur de la voie), niveaux de 3,5 m.
    const fh = floorHeight;
    final hZone = zd('hauteur_max_m');
    final lv = p.voieLargeur;
    final hmax = (hZone != null && lv != null) ? math.min(hZone, lv) : (lv ?? hZone);
    final nmax = hmax == null ? (zd('nb_niveaux_max')?.toInt() ?? 0) : (hmax / fh).floor();
    final nSol = lv == null ? null : ((lv * math.tan(hiv * math.pi / 180) + 0.9) / 2.7).floor();
    final pr = p.prospect;

    final ces = zd('ces');
    final cos = zd('cos');
    final recul = zd('recul_alignement_m');
    final rl = zd('retrait_lateral_m');
    final rf = zd('retrait_fond_m');
    final vert = zd('espaces_verts_min_pct');
    final prov = zone['provisoire'] == true;
    final occ = p.occupation ?? '';
    final tl = goalKey == 'extension'
        ? math.max(1, (p.niveaux ?? 0) + 1)
        : (_goalLevels[goalKey] ?? 2);
    final ptype = goalKey == 'extension' ? 'extension' : (occ == 'Bâtie' ? 'demolition' : 'new');

    final posF = ParcelRepo.posFront ?? 0;
    final posS = ParcelRepo.posSide ?? 0;

    // Emprise : dimensions de la base ramenées à la surface de la parcelle (mêmes proportions),
    // puis retraits appliqués géométriquement.
    double? est;
    final fw = p.facade, pd = p.profondeur;
    if (fw != null && pd != null && fw > 0 && pd > 0 && p.surface > 0 &&
        (fw * pd - p.surface).abs() / p.surface > 0.10) {
      final k = math.sqrt(p.surface / (fw * pd));
      bool shared(FacadeState s) => s == FacadeState.shared || s == FacadeState.blind;
      final side = math.max(rl ?? 0, posS);
      final ew = fw * k - (shared(sides.$1) ? 0 : side) - (shared(sides.$2) ? 0 : side);
      final ed = pd * k - math.max(recul ?? 0, posF) - math.max(rf ?? 0, posF);
      if (ew > 0 && ed > 0) est = ew * ed;
    }

    final uin = UrbanInput(
      surface: p.surface,
      ces: ces,
      cos: cos,
      maxHeight: hmax,
      maxLevelsRule: nmax > 0 ? nmax : null,
      floorHeight: fh,
      width: p.facade,
      depth: p.profondeur,
      dimsMeasured: false,
      front: math.max(recul ?? 0, posF),
      rear: math.max(rf ?? 0, posF),
      left: math.max(rl ?? 0, posS),
      right: math.max(rl ?? 0, posS),
      leftShared: sides.$1 == FacadeState.shared || sides.$1 == FacadeState.blind,
      rightShared: sides.$2 == FacadeState.shared || sides.$2 == FacadeState.blind,
      projectLevels: tl,
      projectType: ptype,
      existingFootprint: p.empriseExistante,
      existingLevels: p.niveaux,
      estimatedFootprint: est,
      rulesProvisional: prov,
      setbacksConfirmed: false,
      geotechDone: false,
    );
    final u = UrbanService.analyse(uin);
    final empMax = u.cesLimit ?? p.empriseMax ?? 0;
    final plMax = u.cosLimit ?? p.plancherMax ?? 0;
    final geoOk = u.geometricArea != null;
    final empC = u.finalFootprint ?? empMax;
    final cap = u.floorArea ?? empC * tl;
    final empShown = empC;
    final urb = <Rec>[];

    urb.add(Rec(
      'Réglementation',
      'Zone Beauséjour, hauteur maximale ${_m(hmax)} (${rn(nmax)}). '
          "Emprise maximale (CES ${_f(ces ?? 0, 2)}) : ${_f(empMax)} m². "
          '${geoOk ? 'Après application des retraits (${_f(u.buildableWidth!, 1)} × ${_f(u.buildableDepth!, 1)} m) : ${_f(u.geometricArea!)} m² ; emprise retenue : ${_f(empC)} m². ' : (est != null ? 'Après application des retraits : emprise retenue ${_f(empC)} m². ' : '')}'
          'Surface de plancher maximale : ${_f(plMax)} m² (COS ${_f(cos ?? 0, 2)}).',
      Level.info,
    ));

    if (hZone != null && lv != null && lv < hZone) {
      urb.add(Rec(
        'Hauteur (H ≤ L)',
        'Le POS limite la hauteur à la largeur de la voie (${_m(lv)}) ; la zone autorise ${_m(hZone)}. '
            'Hauteur retenue : ${_m(hmax)}, soit ${rn(nmax)} avec des niveaux de ${_f(fh, 1)} m.',
        Level.info,
      ));
    }

    if (est != null) {
      urb.add(Rec(
        'Emprise constructible',
        'Parcelle de ${_f(p.surface)} m² avec les retraits (voie ${_f(uin.front)} m, fond ${_f(uin.rear)} m, '
            "latéraux ${_f(uin.left)} m hors mitoyens) : emprise d'environ ${_f(empC)} m².",
        Level.info,
      ));
    }

    // --- gabarit
    final rem = u.remainingCos;
    final maxL = u.maxLevels;
    final overLevels = maxL != null && tl > maxL;
    final overCos = rem != null && rem < 0;
    urb.add(uin.extensionUnknown
        ? Rec(
            'Gabarit du projet',
            'Projet « $goalLabel » : ${rn(tl)}. Emprise existante non renseignée : la capacité restante par rapport au COS (${_f(plMax)} m²) n\'est pas calculée.'
                '${maxL == null ? '' : ' Nombre de niveaux maximal : ${rn(maxL)}, limité par : ${u.limiting}.'}',
            overLevels ? Level.risk : Level.warn)
        : Rec(
            'Gabarit du projet',
            'Projet « $goalLabel » : ${rn(tl)} (${_pl(tl, 'niveau')}). '
                "Plancher brut (chaque niveau sur l'emprise de ${_f(empC)} m²) : ${_f(cap)} m² pour un plafond COS de ${_f(plMax)} m². "
                '${rem == null ? '' : (rem >= 0 ? 'Capacité COS restante : ${_f(rem)} m². ' : 'Le COS est dépassé de ${_f(-rem)} m². ')}'
                '${maxL == null ? '' : 'Nombre de niveaux maximal : ${rn(maxL)}, limité par : ${u.limiting}. '}'
                '${overLevels ? 'Le projet dépasse cette limite.' : ''}',
            (overLevels || overCos)
                ? Level.risk
                : ((rem != null && rem < empC * 0.3) ? Level.warn : Level.ok),
          ));

    if (goalKey == 'maison_rurale' || goalKey == 'maison_saharienne') {
      urb.add(const Rec(
          'Type de projet',
          "Zone urbaine d'habitat à Annaba : une maison rurale ou saharienne ne correspond pas au tissu local (R+1 à R+2 en front de rue).",
          Level.warn));
    } else if (goalKey == 'hangar') {
      urb.add(const Rec(
          'Type de projet',
          "Zone d'habitat : un hangar ou un atelier ne correspond pas à la vocation de la zone.",
          Level.warn));
    } else if (goalKey == 'commerce_habitation') {
      urb.add(const Rec(
          'Type de projet',
          'Commerce en rez-de-chaussée et logements au-dessus : prévoyez un accès séparé pour les logements.',
          Level.info));
    }

    final vs = p.voieStats;
    final dom = (vs['niveau_dominant'] as num?)?.toInt();
    final nVoie = (vs['n'] as num?)?.toInt() ?? 0;
    if (dom != null && nVoie >= 3 && p.voie != null) {
      final verdictV = tl <= dom
          ? "s'inscrit dans ce tissu"
          : tl == dom + 1
              ? "dépasse d'un niveau le tissu existant : soignez les vues et les ombres portées sur les voisins"
              : "dépasse nettement le tissu existant : risque de contestation et d'ombre portée sur les voisins";
      urb.add(Rec(
        'Voisinage',
        'Dans ${p.voie}, ${vs['niveau_dominant_pct']} % des parcelles bâties sont en ${rn(dom)} '
            '(${_pl(nVoie, 'parcelle')} ${nVoie > 1 ? 'recensées' : 'recensée'}, surface médiane ${_f((vs['surface_mediane'] as num?) ?? 0)} m²). '
            'Un projet en ${rn(tl)} $verdictV.',
        tl > dom + 1 ? Level.warn : Level.info,
      ));
    }

    // --- bâti existant selon le type de projet
    if (occ == 'Bâtie') {
      final head =
          'Parcelle déjà bâtie (${p.niveauxLabel ?? '-'}, ${_m(p.hauteurBati)}, état ${p.etatBati ?? '-'}). ';
      if (ptype == 'extension') {
        final rf2 = u.remainingFootprint;
        urb.add(Rec(
          'Bâti existant',
          '$head'
              '${p.empriseExistante == null ? "Emprise existante non renseignée : emprise et plancher disponibles non calculés." : "Emprise encore disponible : ${_f(math.max(0, rf2 ?? 0))} m²${rem == null ? '' : ', capacité de plancher restante : ${_f(math.max(0, rem))} m²'}."}',
          p.empriseExistante == null ? Level.warn : Level.info,
        ));
      } else {
        urb.add(Rec(
          'Bâti existant',
          "$head Projet « $goalLabel » : démolition puis reconstruction, le bâti existant n'est pas déduit de l'emprise ni du COS.",
          Level.info,
        ));
      }
      studies.add('Diagnostic du bâti existant avant extension ou démolition');
    } else if (occ == 'Vide') {
      urb.add(const Rec('Occupation', "Parcelle vide : l'emprise possible est entièrement disponible.", Level.ok));
    } else if (occ == 'Agricole') {
      urb.add(const Rec('Occupation', "Terrain agricole : un changement d'affectation et un permis de construire sont nécessaires.", Level.warn));
    } else if (occ == 'En construction') {
      urb.add(const Rec('Occupation', 'Chantier en cours : vérifiez le permis existant avant tout nouveau projet.', Level.warn));
    }

    final irr = p.forme != null && p.forme != 'Rectangulaire';

    if (p.surface < 150) {
      urb.add(Rec(
          'Petite parcelle',
          '${_f(p.surface)} m² seulement : après retraits il reste ${_f(empC)} m² d\'emprise. '
              '${zone['mitoyennete_autorisee'] == 'oui' ? 'La mitoyenneté est autorisée : construire sur une limite séparative gagne en largeur utile.' : ''}',
          Level.warn));
    }

    // --- prospect solaire
    final sol1 = SolarService.distance(n: tl, a: 0.9, hDeg: hiv, actualDistance: p.voieLargeur);
    if (sol1.requiredL != null) {
      final acc = switch (sol1.access) {
        Access.respected => "Ensoleillement d'hiver respecté.",
        Access.notRespected => "Ensoleillement d'hiver NON respecté : réduisez la hauteur ou reculez la façade.",
        Access.insufficient => '',
      };
      urb.add(Rec(
        'Prospect solaire',
        'Soleil d\'hiver à ${_f(hiv, 1)}° : distance minimale entre bâtiments L = (2,7 × ${_f(tl)} - 0,9) / tan(${_f(hiv, 1)}°) = ${_f(sol1.requiredL!, 2)} m. '
            '${p.voieLargeur != null ? 'Distance retenue : largeur de la voie (${_f(p.voieLargeur!, 1)} m). ' : ''}'
            '$acc Méthode de Fernandez et al. (2009), p. 291 : ce n\'est pas une exigence du POS.',
        sol1.access == Access.notRespected ? Level.warn : Level.info,
      ));
    }
    if (nSol != null && nSol >= 1) {
      urb.add(Rec(
        'Niveaux max (ensoleillement)',
        'Avec une voie de ${_m(lv)} et un soleil d\'hiver à ${_f(hiv, 1)}° : ${rn(nSol)} maximum '
            '(règle de hauteur : ${rn(nmax)}). '
            '${tl > nSol ? 'Le projet dépasse cette limite.' : 'Le projet la respecte.'}',
        tl > nSol ? Level.warn : Level.ok,
      ));
    }
    if (pr != null) {
      double? pv(String k) => (pr[k] as num?)?.toDouble();
      urb.add(Rec(
        'Prospect',
        'Existant ${p.niveauxLabel ?? '-'} (${_m(p.hauteurBati)}). '
            'Hauteur max. H ≤ L : ${_m(pv('hauteur_max_prospect_m'))}, statut : ${pr['statut_prospect']}. '
            'Distance solaire minimale : ${_m(pv('prospect_solaire_existant_m'), 'm', 2)} pour l\'existant, '
            '${_m(pv('prospect_solaire_max_m'), 'm', 2)} avec un niveau de plus (voie : ${_m(p.voieLargeur)}).',
        Level.info,
      ));
    }

    // --- stationnement : seulement si la règle existe
    final pk = zd('stationnement_places_par_logement');
    if (pk != null) {
      urb.add(Rec(
        'Stationnement',
        '${_f(pk, pk % 1 == 0 ? 0 : 1)} place(s) exigée(s) par logement.',
        Level.info,
      ));
    }

    final r = p.reseaux;
    final manque = [
      if (r['aep'] == false) 'eau potable',
      if (r['assainissement'] == false) 'assainissement',
      if (r['electricite'] == false) 'électricité',
      if (r['gaz'] == false) 'gaz de ville',
    ];
    final accesOk = p.accesVehicule != false && p.voieType != 'Piétonne';
    urb.add(Rec(
      'Accès et réseaux',
      'Voie ${p.voie ?? '-'} (${p.voieType ?? '-'}, ${_m(p.voieLargeur)}). '
          '${!accesOk ? "Accès véhicule impossible : prévoyez un cheminement pour les matériaux et l'évacuation des déblais. " : (p.voieLargeur != null && p.voieLargeur! < 8 ? 'Voie étroite : livraisons en petits camions, grue difficile à installer. ' : '')}'
          '${manque.isEmpty ? "Eau, assainissement, électricité, gaz et éclairage public disponibles : raccordement direct au réseau." : "Réseaux manquants : ${manque.join(', ')}."}'
          '${vert != null ? " Espaces verts : au moins ${_f(p.surface * vert / 100)} m² (${_f(vert)} %)." : ''}',
      (!accesOk || manque.isNotEmpty) ? Level.warn : Level.ok,
    ));

    if (p.statut != null && p.statut != 'Privé') {
      urb.add(Rec('Statut foncier', "Statut « ${p.statut} » : titre de propriété et autorisation de construire à obtenir avant tout engagement.", Level.warn));
    }

    final relRows = <(String, String)>[
      for (final e in u.reliability.entries) (_relLabel(e.key), e.value.fr),
    ];

    final sectionUrbain = Section('Urbain', [
      ('Zone', 'Beauséjour'),
      if (p.refCadastrale != null) ('Réf. cadastrale', p.refCadastrale!),
      ('Hauteur max.', '${_m(hmax)} (${rn(nmax)}) · H ≤ L'),
      ('CES · COS', '${_f(ces ?? 0, 2)} · ${_f(cos ?? 0, 2)}'),
      ('Retraits', 'voie ${_m(uin.front)} · latéral ${_m(uin.left)} · fond ${_m(uin.rear)}'),
      ('Surface', '${_f(p.surface)} m²'),
      (geoOk || est != null ? 'Emprise constructible' : "Emprise maximale (CES)", '${_f(empShown)} m²'),
    ], urb);

    // ========================================================= BIOCLIMATIQUE
    final bio = <Rec>[];
    String face((String, String) f) {
      final s = stOf[f.$2];
      if (s == FacadeState.shared || s == FacadeState.blind) {
        return '${f.$1} ${fr(f.$2)} : mur mitoyen, aucune ouverture (escalier, sanitaires, rangements)';
      }
      if (s == FacadeState.unknown) {
        return '${f.$1} ${fr(f.$2)} : ouvertures limitées (une des deux façades latérales est mitoyenne)';
      }
      return '${f.$1} ${fr(f.$2)} : ${_advice(f.$2, _f(deb, 1))}';
    }

    bio.add(Rec(
      'Orientation et distribution',
      'Façade sur rue au ${fr(o)}. Placez les pièces de jour côté ${best.$1} (${fr(best.$2)}) '
          'et les chambres et services côté ${opposite.$1} (${fr(opposite.$2)}). '
          'Détail : ${face(faces[0])} ; ${face(faces[1])} ; ${face(faces[2])} ; ${face(faces[3])}. '
          '(Gauche et droite : en regardant la parcelle depuis la rue.)',
      Level.info,
    ));
    bio.add(Rec(
      'Protection solaire',
      'À midi le soleil est à ${_f(ete)}° en été et ${_f(hiv)}° en hiver. Un débord horizontal de ${_f(deb, 1)} m '
          "au-dessus d'une fenêtre de 2 m bloque le soleil d'été (ombre env. ${_f(deb * math.tan(ete * math.pi / 180), 1)} m) "
          "et laisse entrer celui d'hiver (ombre env. ${_f(ombreHiv, 2)} m). Efficace sur la façade ${fr(best.$2)} ; "
          'sur les façades est et ouest, le soleil est bas : utilisez des protections verticales.',
      Level.info,
    ));

    final ve = cl['vent_dominant_ete']?.toString() ?? 'NE';
    final vh = cl['vent_dominant_hiver']?.toString() ?? 'NO';
    (String, String) near(String d) {
      var b = faces.first;
      for (final f in faces) {
        if (_gap(ang(f.$2), ang(d)) < _gap(ang(b.$2), ang(d))) b = f;
      }
      return b;
    }

    (String, String) nearFree(String d) {
      var b = usable.isEmpty ? faces.first : usable.first;
      for (final f in usable) {
        if (_gap(ang(f.$2), ang(d)) < _gap(ang(b.$2), ang(d))) b = f;
      }
      return b;
    }

    final vent = VentilationService.analyse(facades: fac, summerWind: ve, winterWind: vh);
    final exclues = fac
        .where((f) => f.state == FacadeState.shared || f.state == FacadeState.blind)
        .map((f) => '${f.role} (${f.dir})')
        .toList();
    bio.add(Rec(
      'Ventilation et vent',
      "Façades ouvrables : ${vent.available.isEmpty ? 'aucune' : vent.available.map(fr).join(', ')}. "
          '${exclues.isEmpty ? '' : "Façades exclues (mitoyennes ou aveugles) : ${exclues.join(', ')}. "}'
          "Été (brise du ${fr(ve)}) : ${vent.summer.join(' ')} ${vent.alternatives.join(' ')} "
          "Hiver (vent froid du ${fr(vh)}, ${_f(cd('vent_vitesse_moy_m_s') ?? 0, 1)} m/s en moyenne) : ${vent.winter.join(' ')}",
      (vent.crossAxis == null || vent.unknown.isNotEmpty) ? Level.warn : Level.info,
    ));

    bio.add(Rec(
      'Confort thermique',
      "Étés chauds (moyenne ${_f(cd('temp_moy_ete_C') ?? 0, 1)} °C, maximum absolu ${_f(cd('temp_max_abs_C') ?? 0)} °C) et hivers doux (${_f(cd('temp_moy_hiver_C') ?? 0, 1)} °C, humidité ${_f(cd('humidite_hiver_pct') ?? 0)} %). "
          "Isolez la toiture-terrasse, privilégiez des murs lourds (inertie) à double paroi avec lame d'air, une teinte claire en toiture et la ventilation nocturne l'été. "
          "Ventilez les pièces d'eau pour limiter la condensation en hiver. "
          "Rayonnement de ${_f(cd('rayonnement_global_kWh_m2_an') ?? 0)} kWh/m²/an : chauffe-eau solaire ou panneaux photovoltaïques rentables, gardez une toiture dégagée.",
      Level.info,
    ));

    String sideDir(String k) => switch (k) {
          'gauche' => dirOf(a + 90),
          'droite' => dirOf(a - 90),
          _ => dirOf(a + 180),
        };
    final nContr = <String>[];
    final dataBio = <(String, String)>[
      ('Façade sur rue', fr(o)),
      ('Soleil à midi', '${_f(ete)}° été · ${_f(hiv)}° hiver'),
      ('Vents', 'été $ve · hiver $vh'),
      ('Températures', 'été ${_f(cd('temp_moy_ete_C') ?? 0, 1)} °C · hiver ${_f(cd('temp_moy_hiver_C') ?? 0, 1)} °C'),
    ];

    if (photoOk) {
      for (final k in ['gauche', 'droite', 'fond']) {
        if (photo['obstacle_solaire_$k'] == 'fort') {
          final d = sideDir(k);
          final south = _gap(ang(d), 180) <= 45;
          nContr.add(south
              ? "obstacle solaire fort côté ${fr(d)} : perte d'ensoleillement d'hiver, reportez les pièces de jour sur une autre façade ou surélevez-les"
              : "obstacle fort côté ${fr(d)} : ombre bénéfique en été, sans perte hivernale importante");
        }
      }
      final blind = <String>[
        if (photo['limite_gauche'] == 'mur_aveugle') sideDir('gauche'),
        if (photo['limite_droite'] == 'mur_aveugle') sideDir('droite'),
      ];
      if (blind.isNotEmpty) {
        nContr.add('mur aveugle voisin côté ${blind.map(fr).join(' et ')} : aucune ouverture possible de ce côté, compensez par la façade avant, arrière ou un puits de lumière');
      }
      final ng = (photo['niveaux_voisin_gauche'] as num?)?.toInt();
      final nd = (photo['niveaux_voisin_droite'] as num?)?.toInt();
      if ((ng ?? 0) >= 3 || (nd ?? 0) >= 3) {
        nContr.add('voisins de ${rn(math.max(ng ?? 0, nd ?? 0))} : ombre portée sur la parcelle en hiver');
      }
      if (nContr.isNotEmpty) {
        bio.add(Rec('Masques observés sur la photo', '${nContr.map((s) => s[0].toUpperCase() + s.substring(1)).join(' ; ')}.', Level.warn));
        dataBio.add(('Photo', _pl(nContr.length, 'contrainte') + (nContr.length > 1 ? ' relevées' : ' relevée')));
      } else {
        dataBio.add(('Photo', 'aucun masque solaire marquant'));
      }
    }
    final sectionBio = Section('Bioclimatique', dataBio, bio);

    // ========================================================= GÉOTECHNIQUE
    final geo = <Rec>[];
    final sol = p.sol ?? '-';
    geo.add(switch (sol) {
      'Alluvions' => const Rec(
          'Sol',
          "Alluvions : sol meuble et compressible, portance variable, nappe souvent peu profonde. Étude géotechnique indispensable avant tout choix. Fondations à envisager selon l'étude : radier général, ou semelles reliées par longrines sur sol amélioré, ancrées sous la couche remaniée. Évitez les semelles isolées non reliées.",
          Level.warn),
      'Schiste' => const Rec(
          'Sol',
          "Schiste : roche altérée, portance généralement bonne mais hétérogène (fissuration, pendage, zones altérées). Semelles filantes, ou isolées reliées par longrines, ancrées dans le schiste sain. Des sondages vérifient l'homogénéité sous toute l'emprise (risque de tassement différentiel).",
          Level.info),
      'Gneiss' => const Rec(
          'Sol',
          "Gneiss : roche dure, très bonne portance. Semelles superficielles ancrées dans la roche saine. Le terrassement coûte plus cher (rocher) : contrôlez l'épaisseur de la couche altérée en surface.",
          Level.ok),
      _ => const Rec('Sol', 'Nature du sol non renseignée : étude géotechnique indispensable.', Level.warn),
    });
    studies.insert(0, "Étude géotechnique (sondages et essais)");

    geo.add(Rec(
      'Sismicité',
      "Zone ${cl['zone_sismique'] ?? 'IIa'} (RPA 99 version 2003) : pour un bâtiment d'habitation courant (groupe d'usage 2), coefficient d'accélération A = 0,15. "
          'Prévoyez chaînages horizontaux et verticaux, contreventement par voiles ou portiques, et un joint de rupture avec les constructions mitoyennes. '
          "${irr ? 'Parcelle de forme irrégulière : évitez les plans en L ou en T sans joint de séparation.' : ''}",
      Level.info,
    ));

    switch (p.risqueCode) {
      case 'inondation':
        geo.add(const Rec(
            "Risque d'inondation",
            "Parcelle en zone à risque d'inondation : surélevez le plancher du rez-de-chaussée d'au moins 0,5 m au-dessus de la voie, évitez sous-sol et garage enterré (sinon étanchéité renforcée et pompe de relevage), prévoyez un vide sanitaire ventilé, un drainage périphérique et des clapets anti-retour sur les évacuations. Demandez la cote de crue de référence.",
            Level.risk));
        studies.add("Cote de crue de référence et étude hydraulique");
      case 'tassement':
        geo.add(const Rec(
            'Tassement et liquéfaction',
            'Parcelle en zone à risque de tassement et de liquéfaction : étude géotechnique spécifique (essais in situ) qui évalue le potentiel de liquéfaction. Selon les résultats : pieux ou amélioration du sol, radier rigide, charges réparties uniformément, pas de sous-sol, niveau de nappe à relever.',
            Level.risk));
        studies.add('Étude de liquéfaction et de tassement (essais in situ)');
      default:
        geo.add(const Rec(
            'Risques naturels', 'Aucun risque naturel recensé pour cette parcelle.', Level.ok));
    }

    // pente en % (stockée en fraction dans les données, convertie dans Parcel)
    final pente = p.pente ?? 0;
    final penteTxt = _f(pente, pente % 1 == 0 ? 0 : 1);
    geo.add(Rec(
      'Topographie et eaux pluviales',
      pente <= 5
          ? "Terrain plat à faible pente ($penteTxt %) : pas de terrassement important ni de mur de soutènement. Donnez au moins 1 % de pente aux sols extérieurs vers le réseau et dimensionnez l'évacuation pluviale pour la pluie journalière maximale connue (${_f(cd('precip_max_24h_mm') ?? 0, 1)} mm)."
          : 'Pente de $penteTxt % : prévoyez terrassement en gradins, murs de soutènement et drainage amont.',
      Level.info,
    ));

    final sectionGeo = Section('Géotechnique', [
      ('Sol', sol),
      ('Zone sismique', '${cl['zone_sismique'] ?? 'IIa'} (RPA 99)'),
      ('Risque', p.risque.isEmpty ? 'non renseigné' : p.risque),
      ('Pente', '$penteTxt %'),
      ('Constructibilité', p.constructibilite.isEmpty ? '-' : p.constructibilite),
    ], geo);

    // ============================================================ ENVIRONNEMENT
    final env = <Rec>[];
    final calme = faces[1].$2;
    final vt = p.voieType;
    env.add(Rec(
      'Bruit et confort',
      vt == 'Primaire'
          ? 'Voie primaire (${p.voie}, ${_m(p.voieLargeur)}) : trafic dense et bruit. Chambres côté ${fr(calme)} (arrière, côté calme), double vitrage et protection acoustique côté rue, pièces de nuit éloignées de la voie.'
          : vt == 'Secondaire'
              ? 'Voie secondaire (${p.voie}, ${_m(p.voieLargeur)}) : trafic modéré. Chambres de préférence côté ${fr(calme)} (arrière), double vitrage côté rue recommandé.'
              : 'Voie ${(vt ?? 'non classée').toLowerCase()} (${p.voie ?? 'non renseignée'}) : trafic faible. Gardez tout de même les chambres côté ${fr(calme)} (arrière, côté calme).',
      vt == 'Primaire' ? Level.warn : Level.info,
    ));

    final ombre = nearFree('SO');
    final protegeVent = near(vh);
    final treeOnSite = photoOk && (photo['arbres_presents'] == true || photo['palmiers'] == true);
    env.add(Rec(
      'Végétation',
      "Végétation en écran : arbres à feuilles caduques côté ${ombre.$1} (${ombre.$2}, façade libre) pour ombrager l'été et laisser passer le soleil d'hiver ; haie dense côté ${protegeVent.$1} (${protegeVent.$2}) contre le vent froid. "
          "${vert != null ? 'Surface verte minimale : ${_f(p.surface * vert / 100)} m². ' : ''}"
          "${treeOnSite ? 'Des arbres existent sur le terrain (photo) : conservez-les et protégez leurs racines pendant le chantier.' : ''}",
      Level.info,
    ));

    final pluie = cd('precip_annuelles_mm') ?? 0;
    final recup = empShown * pluie / 1000 * 0.8;
    env.add(Rec(
      'Eau de pluie',
      "${_f(pluie)} mm par an sur ${_f(cd('jours_pluie_an') ?? 0)} jours : une toiture de ${_f(empShown)} m² peut récupérer env. ${_f(recup)} m³ par an (coefficient 0,8) pour l'arrosage et les sanitaires. Limitez l'imperméabilisation des cours.",
      Level.info,
    ));

    final dataEnv = <(String, String)>[
      ('Voie', '${p.voie ?? '-'} · ${p.voieType ?? '-'} · ${_m(p.voieLargeur)}'),
      ('Position', '${p.position ?? '-'} · ${_pl(p.facadesLibres, 'façade libre')}'),
      ('Pluie', '${_f(pluie)} mm/an'),
    ];
    if (photoOk) {
      final w = <String>[
        if (photo['ruines_ou_murets'] == true)
          ptype == 'extension'
              ? "Ruines ou murets sur le terrain : évacuez les gravats et contrôlez les fondations existantes avant l'extension."
              : 'Ruines ou murets sur le terrain : prévoyez démolition, évacuation des gravats et contrôle des fondations anciennes avant terrassement.',
        if (photo['electricite_aerienne'] == true)
          'Lignes électriques aériennes visibles : respectez la distance de sécurité et consultez Sonelgaz pour un déplacement ou un enfouissement.',
        if (photo['etat_voisinage'] == 'degrade')
          'Bâtiments voisins en mauvais état : faites un constat contradictoire avant les fouilles pour protéger les mitoyens.',
      ];
      if (w.isNotEmpty) env.add(Rec('Chantier et voisinage', w.join(' '), Level.warn));
      dataEnv.add(('Photo', w.isEmpty ? 'RAS' : _pl(w.length, 'point de vigilance')));
    }
    final sectionEnv = Section('Environnement', dataEnv, env);

    // ================================================================ SYNTHÈSE
    if (!photoOk) {
      notes.add(photoProvided
          ? "La photo n'a pas pu être exploitée."
          : 'Aucune photo fournie.');
    }

    final vr = FeasibilityService.assess(uin, u, requestedLevels: tl);
    var verdict = vr.verdict.fr;
    final reasons = <String>[...vr.reasons];
    if (p.constructibilite == 'Défavorable') {
      verdict = Verdict.defavorable.fr;
      reasons.insert(0, 'Parcelle classée « construction défavorable ».');
    }
    final risks = <String>[
      if (p.risqueCode == 'inondation') "risque d'inondation",
      if (p.risqueCode == 'tassement') 'risque de tassement et de liquéfaction',
      if (sol == 'Alluvions') 'sol alluvionnaire',
    ];
    for (final x in risks) {
      if (verdict == Verdict.favorable.fr) verdict = Verdict.favorableSousReserve.fr;
      reasons.add('Contrainte naturelle : $x.');
    }
    final verdictText = switch (verdict) {
      'Favorable' => 'Faisabilité favorable : aucune contrainte bloquante (sol : $sol).',
      'Favorable sous réserve' =>
        'Faisabilité favorable, avec les contraintes naturelles indiquées dans les sections Géotechnique et Environnement.',
      'Défavorable' =>
        "Faisabilité défavorable en l'état : le projet dépasse les limites du règlement (voir section Urbain).",
      _ => 'Données insuffisantes pour conclure.',
    };

    return Report(
      sections: [sectionUrbain, sectionBio, sectionGeo, sectionEnv],
      verdict: verdict,
      verdictText: verdictText,
      verdictReasons: reasons,
      reliability: relRows,
      sources: const [],
      studies: studies,
      notes: notes,
      capacityM2: cap,
      targetLevels: tl,
      footprintM2: empShown,
      footprintConfirmed: geoOk || est != null,
      dimsReliable: true,
      maxLevels: u.maxLevels ?? (nmax > 0 ? nmax : null),
      freeDirs: [for (final f in usable) f.$2],
    );
  }
}