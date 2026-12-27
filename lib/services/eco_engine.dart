import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'parcel_service.dart';

/// Moteur EcoBuild :
///  1) Gemini  -> observe la photo (JSON strict, rien d'autre)
///  2) profils_rues.json -> données de la rue (ou du quartier en repli)
///  3) regles.json -> règles IF/THEN qui produisent les recommandations
///
/// Lancer l'app avec :
///   flutter run --dart-define=GEMINI_KEY=xxx --dart-define=MAPTILER_KEY=yyy
class EcoEngine {
  static const String _model = String.fromEnvironment('GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash');

  // ---------------------------------------------------------------- données

  static Map<String, dynamic>? _profils;
  static Map<String, dynamic>? _regles;

  static Future<void> ensureLoaded() async {
    if (_profils != null && _regles != null) return;
    _profils = jsonDecode(await rootBundle.loadString('assets/profils_rues.json'))
        as Map<String, dynamic>;
    _regles = jsonDecode(await rootBundle.loadString('assets/regles.json'))
        as Map<String, dynamic>;
  }

  /// Nombre minimum de parcelles pour se fier aux données d'une rue.
  static int get minParcellesRue =>
      ((_profils?['meta'] as Map?)?['min_parcelles_rue'] as num?)?.toInt() ?? 3;

  static String get avertissement =>
      ((_profils?['meta'] as Map?)?['avertissement'] as String?) ??
      'بيانات مسح غير رسمية.';

  // -------------------------------------------------- nom de rue -> profil

  static const _stop = {
    'rue', 'bd', 'boulevard', 'av', 'avenue', 'de', 'du', 'des', 'la', 'le', 'l', 'd'
  };

  /// Même normalisation que `norm()` dans generate_json.py
  static String norm(String s) {
    const from = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
    const to = 'aaaaaaceeeeiiiinooooouuuuyy';
    final t = s.toLowerCase().replaceAll('œ', 'oe');
    final b = StringBuffer();
    for (final ch in t.split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .split(' ')
        .where((w) => w.length > 1 && !_stop.contains(w))
        .join(' ');
  }

  /// Toutes les rues de la base (triées par nombre de parcelles, décroissant).
  static List<Map<String, dynamic>> get streets {
    final list = ((_profils?['rues'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .toList();
    list.sort((a, b) =>
        ((b['n'] as num?) ?? 0).compareTo((a['n'] as num?) ?? 0));
    return list;
  }

  /// Filtre les rues par texte (vide = toutes).
  static List<Map<String, dynamic>> searchStreets(String q) {
    final nq = norm(q);
    if (nq.isEmpty) return streets;
    return streets
        .where((r) =>
            (r['cle'] as String).contains(nq) ||
            norm(r['nom'] as String).contains(nq))
        .toList();
  }

  /// Retrouve une rue par sa clé (celle choisie dans la liste). Null si absente.
  static Map<String, dynamic>? streetByCle(String cle) {
    final rues = _profils?['rues'] as List?;
    if (rues == null) return null;
    for (final r in rues) {
      final m = r as Map<String, dynamic>;
      if (m['cle'] == cle) return m;
    }
    return null;
  }

  /// Cherche la rue (dans profils_rues.json) dont le nom apparaît dans
  /// [placeName] (le texte renvoyé par le géocodeur). Null si introuvable.
  static Map<String, dynamic>? matchStreet(String placeName) {
    final rues = _profils?['rues'] as List?;
    if (rues == null) return null;
    final padded = ' ${norm(placeName)} ';
    Map<String, dynamic>? best;
    var bestLen = 0;
    for (final r in rues) {
      final m = r as Map<String, dynamic>;
      final keys = <String>[m['cle'] as String, ...(m['alias'] as List).cast<String>()];
      for (final k in keys) {
        if (k.isNotEmpty && padded.contains(' $k ') && k.length > bestLen) {
          best = m;
          bestLen = k.length;
        }
      }
    }
    return best;
  }

  // ------------------------------------------------------- analyse de photo

  static const _occupation = ['vide', 'batie', 'en_construction', 'agricole', 'inconnu'];
  static const _vegetation = ['nulle', 'herbacee', 'arbustive', 'arboree', 'inconnu'];
  static const _limite = ['mur_aveugle', 'batiment_avec_ouvertures', 'cloture', 'ouvert', 'inconnu'];
  static const _typologie = ['villas', 'immeubles', 'mixte', 'inconnu'];
  static const _toiture = ['tuiles', 'terrasse', 'mixte', 'inconnu'];
  static const _voie = ['rue', 'avenue', 'boulevard', 'ruelle', 'inconnu'];
  static const _trottoir = ['oui', 'non', 'inconnu'];
  static const _sol = ['terre', 'herbe', 'gravats', 'pave', 'mixte', 'inconnu'];
  static const _relief = ['plat', 'pente_legere', 'pente_forte', 'inconnu'];
  static const _obstacle = ['aucun', 'faible', 'fort', 'inconnu'];
  static const _largeurVoie = ['etroite', 'moyenne', 'large', 'inconnu'];
  static const _etat = ['bon', 'moyen', 'degrade', 'inconnu'];

  static const _systemPrompt = '''
Tu es un assistant d'observation visuelle pour EcoBuild DZ, une application de pré-analyse de terrains à bâtir à Annaba (Algérie).

MISSION : décrire uniquement ce qui est VISIBLE sur la photo d'un terrain. Tu ne donnes ni recommandation, ni avis réglementaire, ni calcul.

RÈGLES STRICTES :
1. Si une information n'est pas visible ou pas certaine, utilise "inconnu" (null pour un nombre, false pour un booléen). N'invente jamais.
2. Ne donne JAMAIS : surface, dimensions, orientation cardinale, nature géologique du sol, zone du POS, risque sismique ou d'inondation, prix. Ces données viennent d'autres sources.
3. gauche / droite = côtés du terrain vus depuis la rue, en regardant le terrain.
4. limite_* : mur_aveugle = mur plein sans fenêtre contre la limite du terrain ; batiment_avec_ouvertures = bâtiment voisin avec fenêtres ou balcons ; cloture = mur bas, grille ou clôture ; ouvert = aucune limite visible.
5. niveaux_voisin_* : nombre de niveaux du bâtiment voisin (RDC = 1, R+1 = 2, R+2 = 3...), seulement si les étages sont comptables, sinon null.
6. occupation : vide = terrain nu ou en friche ; batie = construction sur le terrain ; en_construction = chantier ; agricole = culture.
7. vegetation_niveau : nulle, herbacee (herbes), arbustive (buissons), arboree (arbres adultes). arbres_presents = true seulement pour de vrais arbres (ni herbes ni buissons). palmiers = true si des palmiers sont sur le terrain ou contre sa limite.
8. relief_visible : plat, pente_legere, pente_forte. Une photo prise à plat cache souvent la pente : en cas de doute, "inconnu".
9. photo_exploitable = false si la photo est floue, de nuit, trop cadrée ou ne montre pas de terrain ; explique alors dans alertes.
10. confiance_globale : entre 0 et 1, ta confiance dans l'ensemble des observations.
11. alertes : 0 à 3 phrases courtes en arabe simple sur ce que l'utilisateur doit vérifier sur place (ex : une partie du terrain n'est pas visible).
12. obstacle_solaire_gauche / droite / fond : un bâtiment haut ou de grands arbres de ce côté feraient-ils de l'ombre sur le terrain (aucun, faible, fort) ? "inconnu" si le côté n'est pas visible.
13. largeur_voie : etroite (moins de 6 m), moyenne (6 à 12 m), large (plus de 12 m), seulement si la voie est visible.
14. etat_voisinage : état général des bâtiments voisins visibles (bon, moyen, degrade).
15. description : 1 à 2 phrases en arabe simple qui décrivent ce qu'on voit, sans rien inventer.
16. elements_visibles : 3 à 6 éléments très courts en arabe, chacun un fait visible (ex : "جدار أعمى على الجهة اليسرى", "عمارة من 4 طوابق على اليمين").
Réponds UNIQUEMENT avec un JSON conforme au schéma.''';

  static Schema _enum(List<String> v) => Schema.enumString(enumValues: v);

  static final Schema _schema = Schema.object(
    properties: {
      'photo_exploitable': Schema.boolean(),
      'occupation': _enum(_occupation),
      'vegetation_niveau': _enum(_vegetation),
      'arbres_presents': Schema.boolean(),
      'palmiers': Schema.boolean(),
      'limite_gauche': _enum(_limite),
      'limite_droite': _enum(_limite),
      'limite_fond': _enum(_limite),
      'niveaux_voisin_gauche': Schema.integer(nullable: true),
      'niveaux_voisin_droite': Schema.integer(nullable: true),
      'typologie_voisinage': _enum(_typologie),
      'toiture_voisinage': _enum(_toiture),
      'type_voie': _enum(_voie),
      'trottoir': _enum(_trottoir),
      'stationnement_visible': Schema.boolean(),
      'electricite_aerienne': Schema.boolean(),
      'eclairage_public': Schema.boolean(),
      'aspect_sol': _enum(_sol),
      'ruines_ou_murets': Schema.boolean(),
      'relief_visible': _enum(_relief),
      'obstacle_solaire_gauche': _enum(_obstacle),
      'obstacle_solaire_droite': _enum(_obstacle),
      'obstacle_solaire_fond': _enum(_obstacle),
      'largeur_voie': _enum(_largeurVoie),
      'etat_voisinage': _enum(_etat),
      'description': Schema.string(),
      'elements_visibles': Schema.array(items: Schema.string()),
      'alertes': Schema.array(items: Schema.string()),
      'confiance_globale': Schema.number(),
    },
    requiredProperties: [
      'photo_exploitable', 'occupation', 'vegetation_niveau', 'arbres_presents',
      'palmiers', 'limite_gauche', 'limite_droite', 'limite_fond',
      'typologie_voisinage', 'toiture_voisinage', 'type_voie', 'trottoir',
      'stationnement_visible', 'electricite_aerienne', 'eclairage_public',
      'aspect_sol', 'ruines_ou_murets', 'relief_visible',
      'obstacle_solaire_gauche', 'obstacle_solaire_droite', 'obstacle_solaire_fond',
      'largeur_voie', 'etat_voisinage', 'description', 'elements_visibles',
      'alertes', 'confiance_globale',
    ],
  );

  /// Modèle JSON en texte pour les fournisseurs « OpenAI-compatibles »
  /// (Groq, OpenRouter) qui n'ont pas de responseSchema.
  static String get _photoTemplate {
    String e(List<String> v) => '"${v.join('|')}"';
    return '''{
"photo_exploitable": true|false, "occupation": ${e(_occupation)}, "vegetation_niveau": ${e(_vegetation)},
"arbres_presents": true|false, "palmiers": true|false,
"limite_gauche": ${e(_limite)}, "limite_droite": ${e(_limite)}, "limite_fond": ${e(_limite)},
"niveaux_voisin_gauche": nombre|null, "niveaux_voisin_droite": nombre|null,
"typologie_voisinage": ${e(_typologie)}, "toiture_voisinage": ${e(_toiture)},
"type_voie": ${e(_voie)}, "trottoir": ${e(_trottoir)},
"stationnement_visible": true|false, "electricite_aerienne": true|false, "eclairage_public": true|false,
"aspect_sol": ${e(_sol)}, "ruines_ou_murets": true|false, "relief_visible": ${e(_relief)},
"obstacle_solaire_gauche": ${e(_obstacle)}, "obstacle_solaire_droite": ${e(_obstacle)}, "obstacle_solaire_fond": ${e(_obstacle)},
"largeur_voie": ${e(_largeurVoie)}, "etat_voisinage": ${e(_etat)},
"description": "texte arabe", "elements_visibles": ["texte arabe", "..."],
"alertes": ["texte arabe"], "confiance_globale": 0.0-1.0
}''';
  }

  // ---- fournisseurs : Gemini d'abord, puis Groq / OpenRouter si leurs clés existent
  static const String _geminiKey = String.fromEnvironment('GEMINI_KEY');
  static const String _groqKey = String.fromEnvironment('GROQ_KEY');
  static const String _groqModel = String.fromEnvironment('GROQ_MODEL',
      defaultValue: 'qwen/qwen3.8-27b');
  static const String _orKey = String.fromEnvironment('OPENROUTER_KEY');
  static const String _orModel = String.fromEnvironment('OPENROUTER_MODEL',
      defaultValue: 'qwen/qwen2.5-vl-72b-instruct:free');

  static bool get hasAnyKey =>
      _geminiKey.isNotEmpty || _groqKey.isNotEmpty || _orKey.isNotEmpty;

  /// Extrait le premier objet JSON d'un texte (même entouré de ```json).
  static Map<String, dynamic> _parseJson(String? raw) {
    final t = (raw ?? '').replaceAll('```json', '').replaceAll('```', '').trim();
    final a = t.indexOf('{');
    final b = t.lastIndexOf('}');
    if (a < 0 || b <= a) throw FormatException('رد غير متوقع: $t');
    final d = jsonDecode(t.substring(a, b + 1));
    if (d is! Map<String, dynamic>) throw FormatException('رد غير متوقع: $t');
    return d;
  }

  static String _friendly(Object e) {
    final s = e.toString();
    final l = s.toLowerCase();
    if (l.contains('location is not supported') || l.contains('not available in your')) {
      return 'الخدمة غير متاحة في بلدك بهذا المفتاح';
    }
    if (l.contains('api key not valid') || l.contains('api_key_invalid') ||
        s.contains('401') || s.contains('403')) {
      return 'المفتاح غير صالح أو غير مفعّل';
    }
    if (s.contains('429') || l.contains('quota') || l.contains('resource_exhausted')) {
      return 'تجاوزت الحد المجاني، انتظر دقيقة ثم أعد المحاولة';
    }
    if (s.contains('404') || l.contains('not found') || l.contains('no endpoints')) {
      return 'اسم النموذج غير متاح';
    }
    if (l.contains('timeout')) return 'انتهت المهلة (الإنترنت بطيء)';
    return s.length > 120 ? '${s.substring(0, 120)}…' : s;
  }

  static bool _retryable(Object e) {
    final s = e.toString().toLowerCase();
    return s.contains('503') || s.contains('500') || s.contains('timeout') ||
        s.contains('overloaded') || s.contains('unavailable');
  }

  /// Appel « OpenAI-compatible » (Groq, OpenRouter) qui renvoie un JSON.
  static Future<Map<String, dynamic>> _openAiJson({
    required String url,
    required String key,
    required String model,
    required String system,
    required List<Map<String, dynamic>> userContent,
  }) async {
    final res = await http
        .post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $key',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'temperature': 0.1,
            if (url.contains('groq.com'))
              'response_format': {'type': 'json_object'},
            'messages': [
              {'role': 'system', 'content': system},
              {'role': 'user', 'content': userContent},
            ],
          }),
        )
        .timeout(const Duration(seconds: 90));
    if (res.statusCode != 200) {
      final body = utf8.decode(res.bodyBytes);
      throw Exception('HTTP ${res.statusCode}: ${body.length > 200 ? body.substring(0, 200) : body}');
    }
    final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final msg = ((j['choices'] as List).first as Map)['message'];
    return _parseJson(msg['content']?.toString());
  }

  /// Essaie les fournisseurs un par un. Renvoie le premier JSON obtenu.
  static Future<Map<String, dynamic>> _askProviders({
    required Future<Map<String, dynamic>> Function() gemini,
    required Future<Map<String, dynamic>> Function(String url, String key, String model) openAi,
  }) async {
    final tries = <(String, Future<Map<String, dynamic>> Function())>[
      if (_geminiKey.isNotEmpty) ('Gemini', gemini),
      if (_groqKey.isNotEmpty)
        ('Groq', () => openAi('https://api.groq.com/openai/v1/chat/completions', _groqKey, _groqModel)),
      if (_orKey.isNotEmpty)
        ('OpenRouter', () => openAi('https://openrouter.ai/api/v1/chat/completions', _orKey, _orModel)),
    ];
    if (tries.isEmpty) {
      throw Exception(
          'لا يوجد أي مفتاح. أضف GEMINI_KEY (أو GROQ_KEY / OPENROUTER_KEY) عبر --dart-define ثم أوقف التطبيق وشغّله من جديد (Hot restart لا يكفي).');
    }
    final errors = <String>[];
    for (final t in tries) {
           for (var attempt = 0; attempt < 3; attempt++) {
        try {
          return await t.$2();
        } catch (e) {
          final s = e.toString().toLowerCase();
          final busy = s.contains('503') || s.contains('high demand') ||
              s.contains('overloaded') || s.contains('unavailable');
          final slow = s.contains('timeout');
          if ((busy && attempt < 2) || (slow && attempt < 1)) {
            await Future.delayed(Duration(seconds: 3 * (attempt + 1)));
            continue;
          }
          errors.add('${t.$1}: ${_friendly(e)} [${e.toString().split('\n').first}]');
          break;
        }
      }
    }
    throw Exception(errors.join(' | '));
  }

  /// Envoie la photo au premier fournisseur disponible et renvoie les observations.
  /// Lance une exception lisible en cas d'échec.
  static Future<Map<String, dynamic>> analyzeImage(
    List<int> imageBytes, {
    String goalLabel = '',
    String streetName = '',
  }) async {
    final ctxText = 'Contexte (ne pas contredire) : projet = $goalLabel ; '
        'adresse = $streetName. Décris la photo ci-dessous.';
    final raw = await _askProviders(
      gemini: () async {
        final model = GenerativeModel(
          model: _model,
          apiKey: _geminiKey,
          systemInstruction: Content.system(_systemPrompt),
          generationConfig: GenerationConfig(
            temperature: 0.1,
            responseMimeType: 'application/json',
            responseSchema: _schema,
          ),
        );
        final resp = await model.generateContent([
          Content.multi([
            TextPart(ctxText),
            DataPart('image/jpeg', Uint8List.fromList(imageBytes)),
          ])
        ]).timeout(const Duration(seconds: 90));
        return _parseJson(resp.text);
      },
      openAi: (url, key, model) => _openAiJson(
        url: url,
        key: key,
        model: model,
        system: '$_systemPrompt\n\nFormat JSON exact (choisis une seule valeur par champ) :\n$_photoTemplate',
        userContent: [
          {'type': 'text', 'text': ctxText},
          {
            'type': 'image_url',
            'image_url': {'url': 'data:image/jpeg;base64,${base64Encode(imageBytes)}'},
          },
        ],
      ),
    );
    return _cleanPhoto(raw);
  }

  /// Valide les types et remplace toute valeur inattendue par "inconnu".
  static Map<String, dynamic> _cleanPhoto(Map<String, dynamic> m) {
    String e(String k, List<String> allowed) {
      final v = m[k]?.toString();
      return (v != null && allowed.contains(v)) ? v : 'inconnu';
    }

    bool b(String k) => m[k] == true;
    int? n(String k) {
      final v = m[k];
      return v is num ? v.toInt() : null;
    }

    List<String> list(String k, int max) => [
          for (final a in (m[k] as List? ?? const []).take(max)) a.toString()
        ];

    final conf = m['confiance_globale'];
    return {
      'photo_exploitable': b('photo_exploitable'),
      'occupation': e('occupation', _occupation),
      'vegetation_niveau': e('vegetation_niveau', _vegetation),
      'arbres_presents': b('arbres_presents'),
      'palmiers': b('palmiers'),
      'limite_gauche': e('limite_gauche', _limite),
      'limite_droite': e('limite_droite', _limite),
      'limite_fond': e('limite_fond', _limite),
      'niveaux_voisin_gauche': n('niveaux_voisin_gauche'),
      'niveaux_voisin_droite': n('niveaux_voisin_droite'),
      'typologie_voisinage': e('typologie_voisinage', _typologie),
      'toiture_voisinage': e('toiture_voisinage', _toiture),
      'type_voie': e('type_voie', _voie),
      'trottoir': e('trottoir', _trottoir),
      'stationnement_visible': b('stationnement_visible'),
      'electricite_aerienne': b('electricite_aerienne'),
      'eclairage_public': b('eclairage_public'),
      'aspect_sol': e('aspect_sol', _sol),
      'ruines_ou_murets': b('ruines_ou_murets'),
      'relief_visible': e('relief_visible', _relief),
      'obstacle_solaire_gauche': e('obstacle_solaire_gauche', _obstacle),
      'obstacle_solaire_droite': e('obstacle_solaire_droite', _obstacle),
      'obstacle_solaire_fond': e('obstacle_solaire_fond', _obstacle),
      'largeur_voie': e('largeur_voie', _largeurVoie),
      'etat_voisinage': e('etat_voisinage', _etat),
      'description': m['description']?.toString() ?? '',
      'elements_visibles': list('elements_visibles', 6),
      'alertes': list('alertes', 3),
      'confiance_globale':
          conf is num ? conf.toDouble().clamp(0.0, 1.0) : 0.0,
    };
  }

  /// Champs « à plat » utilisés par les règles (photo.*).
  /// Si la photo n'est pas fiable, aucune règle basée sur la photo ne se déclenche.
  static Map<String, dynamic> _photoCtx(Map<String, dynamic> p) {
    final conf = (p['confiance_globale'] as num?)?.toDouble() ?? 0.0;
    final ok = p['photo_exploitable'] == true && conf >= 0.4;
    if (!ok) {
      return {
        'ok': false,
        'arbres': false,
        'mur_aveugle': false,
        'voisins_hauts': false,
        'ruines': false,
      };
    }
    final ng = p['niveaux_voisin_gauche'] as int?;
    final nd = p['niveaux_voisin_droite'] as int?;
    return {
      'ok': true,
      'occupation': p['occupation'],
      'vegetation': p['vegetation_niveau'],
      'arbres': p['arbres_presents'] == true || p['vegetation_niveau'] == 'arboree',
      'mur_aveugle':
          p['limite_gauche'] == 'mur_aveugle' || p['limite_droite'] == 'mur_aveugle',
      'voisins_hauts': (ng ?? 0) >= 3 || (nd ?? 0) >= 3,
      'relief': p['relief_visible'],
      'ruines': p['ruines_ou_murets'] == true,
    };
  }

  // ------------------------------------------------------ moteur de règles

  static dynamic _resolve(Map<String, dynamic> ctx, String path) {
    dynamic cur = ctx;
    for (final k in path.split('.')) {
      if (cur is Map && cur.containsKey(k)) {
        cur = cur[k];
      } else {
        return null;
      }
    }
    return cur;
  }

  static bool _check(Map<String, dynamic> ctx, Map c) {
    final v = _resolve(ctx, c['champ'] as String);
    final op = c['op'] as String;
    final t = c['val'];
    switch (op) {
      case 'exists':
        return v != null;
      case 'missing':
        return v == null;
      case '==':
        return v == t;
      case '!=':
        return v != t;
      case 'in':
        return t is List && t.contains(v);
      case 'not_in':
        return t is List && !t.contains(v);
    }
    if (v is! num || t is! num) return false;
    switch (op) {
      case '>=':
        return v >= t;
      case '<=':
        return v <= t;
      case '>':
        return v > t;
      case '<':
        return v < t;
    }
    return false;
  }

  static bool _matches(Map<String, dynamic> ctx, Map rule) {
    final and = (rule['quand'] as List? ?? const []).cast<Map>();
    if (!and.every((c) => _check(ctx, c))) return false;
    final or = (rule['ou'] as List? ?? const []).cast<Map>();
    return or.isEmpty || or.any((c) => _check(ctx, c));
  }

  static String _fmt(dynamic v) {
    if (v is num) {
      return v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
    }
    return v.toString();
  }

  static String _fill(String txt, Map<String, dynamic> ctx) =>
      txt.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
        final v = _resolve(ctx, m[1]!);
        return v == null ? '—' : _fmt(v);
      });

  static const _prioOrder = {'عالية جداً': 0, 'عالية': 1, 'متوسطة': 2, 'منخفضة': 3};

  // ------------------------------------------------- ملخص المهندس (Gemini)

  /// Latitude de Beauséjour (feuille Site du dataset).
  static const double _lat = 36.9167;
  static const _angles = {
    'N': 0, 'NE': 45, 'E': 90, 'SE': 135, 'S': 180, 'SO': 225, 'O': 270, 'NO': 315
  };
  static const _dirs = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
  static String _dirOf(int deg) => _dirs[(((deg % 360) + 360) % 360) ~/ 45];

  /// Données solaires calculées (pas devinées par l'IA).
  static Map<String, dynamic> _solarCtx(String? orientation) {
    final m = <String, dynamic>{
      'latitude': _lat,
      'hauteur_soleil_midi_hiver_deg': (90 - _lat - 23.44).round(),
      'hauteur_soleil_midi_ete_deg': (90 - _lat + 23.44).round(),
      'orientation_connue': orientation != null,
    };
    final a = orientation == null ? null : _angles[orientation];
    if (a != null) {
      m['facade_rue'] = orientation;
      m['facade_fond'] = _dirOf(a + 180);
      m['facades_laterales'] = [_dirOf(a - 90), _dirOf(a + 90)];
    }
    return m;
  }

  static const _prios = ['عالية جداً', 'عالية', 'متوسطة', 'منخفضة'];

  static const _briefPrompt = '''
Tu es ingénieur conseil pour EcoBuild DZ (Annaba, Algérie). Tu reçois un JSON : profil statistique de la rue (relevé de terrain), parcelle (surface, périmètre, ratio à la médiane), données solaires calculées, météo actuelle et climat du site (Open-Meteo), règlement, observations de la photo, et les recommandations déjà produites par des règles.

MISSION : produire des recommandations PROPRES À CETTE PARCELLE. Un ingénieur doit pouvoir les appliquer, et un particulier sans formation doit les comprendre. Écris en arabe simple (termes techniques français acceptés : R+1, CES, RDC, chaînage...). SO = sud-ouest, O = ouest, NO = nord-ouest.

RÈGLES STRICTES :
1. Utilise UNIQUEMENT les données fournies. N'invente jamais de CES, COS, retrait ou hauteur réglementaire. Toute valeur estimée par toi est marquée "تقدير".
2. recommandations : 5 à 7 maximum, triées par priorité. Chaque élément :
   - categorie : une parmi الطوابق / الأساس والتربة / التوجيه والشمس / الفتحات والتهوية / التوزيع الداخلي / الجوار والحدود / المناخ والمياه
   - priorite : عالية جداً | عالية | متوسطة | منخفضة
   - titre : 8 mots maximum, concret.
   - technique : 1 à 2 phrases pour l'ingénieur, avec valeur chiffrée et terme technique.
   - simple : 1 phrase très simple pour un non-spécialiste : quoi faire et pourquoi, sans jargon.
   - preuve : la donnée source en quelques mots (ex : "80% من لوطات الشارع R+1", "رياح غربية سائدة").
3. Une recommandation sans preuve chiffrée ou observée est INTERDITE. Pas de généralités, pas de "استشر مختصاً".
4. La photo sert d'ENTRÉE : ne la décris jamais. Exploite mur aveugle, voisins hauts, obstacle_solaire_*, relief, largeur_voie, état du voisinage quand ils changent une décision.
5. Utilise meteo et climat (pluie annuelle, vent dominant, tmax été, tmin hiver, humidité/température du sol) seulement s'ils changent la décision (toiture, drainage, ouvertures côté vent, isolation...).
6. Si l'orientation est inconnue, une seule recommandation le dit ; ne devine pas les façades.
7. Ne répète ni "faits_calcules" ni "recommandations_regles" : complète-les.
8. resume = 2 phrases ; niveaux.pourquoi = 1 phrase ; niveaux.recommandes ex "R+1" appuyé sur les niveaux dominants de la rue ; a_verifier_sur_place = 0 à 3 vérifications concrètes.
Réponds UNIQUEMENT avec un JSON conforme au schéma.''';

  static final Schema _briefSchema = Schema.object(
    properties: {
      'resume': Schema.string(),
      'niveaux': Schema.object(
        properties: {
          'recommandes': Schema.string(),
          'pourquoi': Schema.string(),
        },
        requiredProperties: ['recommandes', 'pourquoi'],
      ),
      'recommandations': Schema.array(
        items: Schema.object(
          properties: {
            'categorie': Schema.string(),
            'priorite': _enum(_prios),
            'titre': Schema.string(),
            'technique': Schema.string(),
            'simple': Schema.string(),
            'preuve': Schema.string(),
          },
          requiredProperties: [
            'categorie', 'priorite', 'titre', 'technique', 'simple', 'preuve'
          ],
        ),
      ),
      'a_verifier_sur_place': Schema.array(items: Schema.string()),
    },
    requiredProperties: [
      'resume', 'niveaux', 'recommandations', 'a_verifier_sur_place'
    ],
  );

  static String get _briefTemplate => '''{
"resume": "2 phrases en arabe",
"niveaux": {"recommandes": "R+1", "pourquoi": "1 phrase en arabe"},
"recommandations": [
  {"categorie": "...", "priorite": "${_prios.join('|')}", "titre": "...",
   "technique": "...", "simple": "...", "preuve": "..."}
],
"a_verifier_sur_place": ["..."]
}''';

  static Future<Map<String, dynamic>?> _engineerBrief(
      Map<String, dynamic> input) async {
    if (!hasAnyKey) return null;
    try {
      final payload = jsonEncode(input);
      final d = await _askProviders(
        gemini: () async {
          final model = GenerativeModel(
            model: _model,
            apiKey: _geminiKey,
            systemInstruction: Content.system(_briefPrompt),
            generationConfig: GenerationConfig(
              temperature: 0.2,
              responseMimeType: 'application/json',
              responseSchema: _briefSchema,
            ),
          );
          final resp = await model
              .generateContent([Content.text(payload)])
              .timeout(const Duration(seconds: 45));
          return _parseJson(resp.text);
        },
        openAi: (url, key, model) => _openAiJson(
          url: url,
          key: key,
          model: model,
          system: '$_briefPrompt\n\nFormat JSON exact :\n$_briefTemplate',
          userContent: [
            {'type': 'text', 'text': payload},
          ],
        ),
      );
      final n = (d['niveaux'] as Map?) ?? const {};
      final recs = <Map<String, String>>[
        for (final x in (d['recommandations'] as List? ?? const []).take(7))
          if (x is Map)
            {
              'categorie': x['categorie']?.toString() ?? '',
              'priorite': _prios.contains(x['priorite']) ? x['priorite'] as String : 'متوسطة',
              'titre': x['titre']?.toString() ?? '',
              'technique': x['technique']?.toString() ?? '',
              'simple': x['simple']?.toString() ?? '',
              'preuve': x['preuve']?.toString() ?? '',
            }
      ]..sort((a, b) => (_prioOrder[a['priorite']] ?? 9)
          .compareTo(_prioOrder[b['priorite']] ?? 9));
      return {
        'resume': d['resume']?.toString() ?? '',
        'niveaux': {
          'recommandes': n['recommandes']?.toString() ?? '',
          'pourquoi': n['pourquoi']?.toString() ?? '',
        },
        'recommandations': recs,
        'a_verifier_sur_place': [
          for (final x in (d['a_verifier_sur_place'] as List? ?? const []).take(3))
            x.toString()
        ],
      };
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------ faits calculés (sans IA)

  /// Dimensions approximatives (petit côté, grand côté) en mètres :
  /// rectangle englobant d'aire minimale du polygone.
  static (double, double)? _dims(List<LatLng> poly) {
    if (poly.length < 3) return null;
    final lat0 = poly.first.latitude;
    final lon0 = poly.first.longitude;
    final kx = 111320 * math.cos(lat0 * math.pi / 180);
    const ky = 110540.0;
    final xs = [for (final p in poly) (p.longitude - lon0) * kx];
    final ys = [for (final p in poly) (p.latitude - lat0) * ky];
    var bestArea = double.infinity;
    (double, double)? best;
    for (var i = 0; i < poly.length; i++) {
      final j = (i + 1) % poly.length;
      final dx = xs[j] - xs[i];
      final dy = ys[j] - ys[i];
      final len = math.sqrt(dx * dx + dy * dy);
      if (len < 1e-6) continue;
      final ux = dx / len;
      final uy = dy / len;
      var minU = double.infinity, maxU = -double.infinity;
      var minV = double.infinity, maxV = -double.infinity;
      for (var k = 0; k < poly.length; k++) {
        final u = xs[k] * ux + ys[k] * uy;
        final v = -xs[k] * uy + ys[k] * ux;
        if (u < minU) minU = u;
        if (u > maxU) maxU = u;
        if (v < minV) minV = v;
        if (v > maxV) maxV = v;
      }
      final w = maxU - minU;
      final h = maxV - minV;
      if (w * h < bestArea) {
        bestArea = w * h;
        best = (math.min(w, h), math.max(w, h));
      }
    }
    return best;
  }

  /// Conseils d'orientation chiffrés (hémisphère nord, latitude de Beauséjour).
  static List<String> _orientFacts(String o, int hw, int hs, int over) {
    switch (o) {
      case 'S':
        return [
          'واجهة الشارع جنوبية: ضع المعيشة عليها بنوافذ كبيرة (شمس الشتاء ≈ $hw° عند الظهر تدخل مباشرة) وبروزاً أفقياً ≈ $over سم فوقها يحجب شمس الصيف (≈ $hs°).',
          'الواجهة الخلفية شمالية: مطبخ وخدمات بنوافذ صغيرة، لا تصلها شمس مباشرة.',
        ];
      case 'N':
        return [
          'واجهة الشارع شمالية: شبه محرومة من الشمس المباشرة؛ خصّصها للمدخل والسلالم والخدمات بنوافذ متوسطة.',
          'الواجهة الخلفية جنوبية: ضع عليها المعيشة وغرفة النوم الرئيسية بنوافذ كبيرة وبروز أفقي ≈ $over سم.',
        ];
      case 'E':
        return [
          'واجهة الشارع شرقية: شمس الصباح تناسب المطبخ وغرف النوم؛ استعمل شرائح عمودية لتخفيف شمس الصباح صيفاً.',
          'الواجهة الخلفية غربية: أشد حرارة بعد الظهر صيفاً، اجعل الفتحات ≈ 10–15% من مساحة الجدار مع حماية عمودية.',
        ];
      case 'O':
        return [
          'واجهة الشارع غربية: حرارة بعد الظهر صيفاً؛ قلّل الزجاج إلى ≈ 10–15% من الجدار وأضف حماية عمودية.',
          'الواجهة الخلفية شرقية: مناسبة للمطبخ وغرف النوم بشمس صباحية لطيفة.',
        ];
      case 'SE':
        return [
          'واجهة الشارع جنوبية شرقية: شمس صباحية شتوية جيدة؛ ضع المعيشة هنا مع بروز أفقي ≈ $over سم.',
          'الواجهة الخلفية شمالية غربية: باردة وتتعرض لرياح الشتاء؛ نوافذ صغيرة محكمة العزل.',
        ];
      case 'SO':
        return [
          'واجهة الشارع جنوبية غربية: شمس ما بعد الظهر الحارة صيفاً؛ استعمل شرائح عمودية أو شرفة مظللة وقلّل الزجاج.',
          'الواجهة الخلفية شمالية شرقية: هادئة حرارياً، مناسبة لغرف النوم.',
        ];
      case 'NE':
        return [
          'واجهة الشارع شمالية شرقية: ضوء صباحي بلا حرارة صيفية؛ مناسبة للنوم والمطبخ.',
          'الواجهة الخلفية جنوبية غربية: حرارة بعد الظهر، ظلّلها بشجر أو بروز.',
        ];
      case 'NO':
        return [
          'واجهة الشارع شمالية غربية: تتلقى رياح الشتاء الباردة؛ نوافذ صغيرة محكمة العزل.',
          'الواجهة الخلفية جنوبية شرقية: ضع المعيشة هنا لشمس الشتاء.',
        ];
    }
    return const [];
  }

  /// أرقام وملاحظات محسوبة مباشرة من القطعة والشارع (لا تحتاج إلى مفتاح).
  static List<String> _facts({
    required ParcelInfo parcel,
    required Map<String, dynamic> rue,
    required bool useStreet,
    String? orient,
  }) {
    final out = <String>[];
    final a = parcel.areaM2;
    final d = _dims(parcel.polygon);
    if (d != null && d.$2 > 0) {
      out.add('أبعاد القطعة التقريبية ${d.$1.round()} × ${d.$2.round()} م، ومساحتها ${a.round()} م².');
    }
    final med = (rue['surface_mediane'] as num?)?.toDouble();
    if (med != null && med > 0) {
      final pct = ((a / med - 1) * 100).round();
      final ref = useStreet ? 'وسيط الشارع' : 'وسيط الحي';
      out.add(pct.abs() < 10
          ? 'مساحتها قريبة من $ref (${med.round()} م²).'
          : 'مساحتها ${pct > 0 ? 'أكبر' : 'أصغر'} بـ ${pct.abs()}% من $ref (${med.round()} م²).');
    }
    if (orient != null) {
      final hw = (90 - _lat - 23.44).round();
      final hs = (90 - _lat + 23.44).round();
      // بروز أفقي يحجب شمس الصيف عن نافذة ارتفاعها 1.2 م (+50% هامش)
      final over = ((1.2 / math.tan((90 - _lat + 23.44) * math.pi / 180)) * 1.5 * 100 / 5).round() * 5;
      out.addAll(_orientFacts(orient, hw, hs, over));
    }
    return out;
  }

  /// Construit le rapport complet.
  /// [orientation] : N, NE, E, SE, S, SO, O, NO ou null si inconnue.
  static Future<Map<String, dynamic>> buildReport({
    required ParcelInfo parcel,
    required String goalKey,
    required Map<String, dynamic> photo,
    String? orientation,
    String? photoError,
    String lang = 'ar',
  }) async {
    await ensureLoaded();
    // اتجاه الواجهة: ما أدخله المستخدم؛ لا توجد معلومة افتراضية في ParcelInfo
    final orient = orientation;

    // الطقس: من الخريطة إن وُجد، وإلا نجلبه الآن
    final w = parcel.weather ??
        await ParcelService.weather(ParcelService.centroid(parcel.polygon));

    // 1) rue ou quartier ? La rue choisie dans la liste a priorité,
    //    sinon on essaie de la reconnaître depuis le nom du géocodeur.
    final street = (parcel.streetCle != null ? streetByCle(parcel.streetCle!) : null) ??
        matchStreet(parcel.name);
    final useStreet = street != null && (street['n'] as num) >= minParcellesRue;
    final rue = Map<String, dynamic>.from(
        (useStreet ? street : _profils!['quartier']) as Map);

    // 2) contexte pour les règles
    final med = (rue['surface_mediane'] as num?)?.toDouble();
    final elev = (w?['elevation_m'] as num?)?.toDouble();
    final ctx = <String, dynamic>{
      'niveau_donnee': useStreet ? 'rue' : 'quartier',
      'rue': rue,
      'climat': _regles!['climat'],
      'parcelle': {
        'area_m2': parcel.areaM2.round(),
        'perimetre_m': ParcelService.perimeterM(parcel.polygon).round(),
        'elevation_m': elev,
        'orientation': orient,
        'orientation_connue': orient != null,
        'ratio_surface': (med != null && med > 0) ? parcel.areaM2 / med : null,
        'nb_points': parcel.polygon.length,
      },
      'photo': _photoCtx(photo),
      'projet': {'goal': goalKey},
    };

    // 3) règles
    final fr = lang == 'fr';
    final recs = <Map<String, dynamic>>[];
    for (final r in (_regles!['regles'] as List)) {
      final rule = r as Map<String, dynamic>;
      if (!_matches(ctx, rule)) continue;
      recs.add({
        'id': rule['id'],
        'categorie': rule['categorie'],
        'priorite': rule['priorite'],
        'titre': _fill((fr ? rule['titre_fr'] : rule['titre']) as String, ctx),
        'description':
            _fill((fr ? rule['description_fr'] : rule['description']) as String, ctx),
      });
    }
    recs.sort((a, b) => (_prioOrder[a['priorite']] ?? 9)
        .compareTo(_prioOrder[b['priorite']] ?? 9));

    // 4) alertes
    final alertes = <String>[];
    if (photoError != null) {
      final short = photoError.length > 900 ? '${photoError.substring(0, 900)}…' : photoError;
      alertes.add('تعذر تحليل الصورة، والنتائج مبنية على بيانات الموقع فقط. ($short)');
    } else if ((ctx['photo'] as Map)['ok'] != true) {
      alertes.add('الصورة غير واضحة أو لا تُظهر الأرض بما يكفي، فلم نعتمد عليها. جرّب صورة نهارية من الشارع تُظهر عرض الأرض كاملاً.');
    }
    alertes.addAll((photo['alertes'] as List? ?? const []).map((e) => e.toString()));

    // 5) ملخص المهندس : Gemini يدمج الصورة + قاعدة البيانات + الشمس
    final facts = _facts(parcel: parcel, rue: rue, useStreet: useStreet, orient: orient);
    final photoOk = (ctx['photo'] as Map)['ok'] == true;
    final reglesCtx = Map<String, dynamic>.from(_regles!)..remove('regles');
    final brief = await _engineerBrief({
      'projet': goalKey,
      'niveau_donnee': ctx['niveau_donnee'],
      'profil_rue': rue,
      'parcelle': ctx['parcelle'],
      'solaire': _solarCtx(orient),
      'faits_calcules': facts,
      'climat_et_reglement': reglesCtx,
      'meteo': w == null ? null : (Map<String, dynamic>.from(w)..remove('forecast')..remove('climat')),
      'climat_site': w?['climat'],
      'photo': photoOk ? photo : null,
      'recommandations_regles': [
        for (final r in recs.take(8))
          {'priorite': r['priorite'], 'titre': r['titre']}
      ],
    });
    if (brief == null && hasAnyKey) {
      alertes.add('تعذر توليد الملخص الهندسي الآن، وعرضنا التوصيات المبنية على بيانات الشارع فقط.');
    }

    return {
      'niveau_donnee': ctx['niveau_donnee'],
      'rue': rue,
      'brief': brief,
      'elevation_m': elev,
      'facts': facts,
      // نختصر القائمة: أهم 4 توصيات فقط
      'recommendations': recs.take(4).toList(),
      'recommendations_total': recs.length,
      'alertes': alertes,
      'avertissement': avertissement,
    };
  }
}