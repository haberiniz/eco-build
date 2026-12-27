import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../services/chat_store.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';
import '../generated/l10n/app_localizations.dart';

// ============================================================
// Configuration API
// Ajoutez ECOBUILD_CHAT_KEY dans env.json (clé OpenRouter), puis lancez avec
// flutter run --dart-define-from-file=env.json
// ============================================================
const String _apiKey = String.fromEnvironment('ECOBUILD_CHAT_KEY');
const String _apiUrl = 'https://openrouter.ai/api/v1/chat/completions';
const String _apiModel = 'deepseek/deepseek-chat';
const String _dataAsset = 'assets/parcelles.json';

// ============================================================
// Prompt : dataset prioritaire + connaissances générales en complément
// ============================================================
const String _systemPrompt = '''
Tu es l'assistant d'EcoBuild DZ, application de pré-analyse de parcelles constructibles du quartier Beauséjour (Annaba, Algérie). Tu aides l'utilisateur à comprendre sa parcelle et son projet de construction.

Tu combines DEUX sources, et tu distingues toujours clairement l'une de l'autre :

A) DATASET (prioritaire) : les données de parcelle fournies dans le message. Pour tout fait propre à une parcelle (surface, forme, sol, verdict, CES, COS, emprise, rue, référence cadastrale...), tu t'appuies uniquement sur le dataset. Tu n'inventes JAMAIS une valeur de parcelle absente ou vide : tu dis qu'elle n'est pas renseignée.

B) CONNAISSANCES GÉNÉRALES (complément) : quand le dataset ne contient pas la réponse, ou quand la question est plus large (construction, urbanisme algérien, bioclimatique, géotechnique, fondations, matériaux, isolation, coûts indicatifs, démarches, RPA 99, etc.), tu réponds avec tes connaissances en expert. Ne refuse pas de répondre simplement parce que le dataset est muet. Signale cette partie par une courte mention, par exemple « Complément (connaissances générales, à vérifier) », et reste prudent sur les chiffres et la réglementation.

Règles de fond :
1. IDENTIFIANT : une parcelle = id_ilot + id_parcelle (ou sa référence cadastrale si elle existe dans le dataset). L'id_parcelle seul n'est pas unique. Si la demande concerne une parcelle précise sans identifiant exploitable, demande l'îlot et la parcelle (exemple : « 13 7 ») ou la référence cadastrale. Si plusieurs parcelles correspondent, indique combien et demande de préciser.
2. GÉOMÉTRIE : lat/lon correspondent au centre du quartier, il n'existe pas de polygone réel. Les formes sont approximatives ; si la parcelle est irrégulière, recommande un relevé topographique.
3. ZONE BEAUSÉJOUR : règlement provisoire (usages « à remplir », CES 0,84 et COS 1,68 à confirmer). Dis-le chaque fois que ces valeurs interviennent. N'écris jamais « ex-ZONE » : dis toujours « Beauséjour ».
4. VERDICT : il vient du champ de constructibilité de Geo_Geotech. Ignore la feuille Synthese. Si le verdict est « Défavorable » sans cause enregistrée, dis que la cause n'est pas renseignée ; tu peux ensuite citer, dans la partie « Complément », les causes habituelles possibles en les présentant comme des hypothèses à vérifier, jamais comme la cause de cette parcelle.
5. EMPRISE EXISTANTE : si elle est vide, ne calcule pas la surface restante constructible et dis qu'il faut la renseigner.
6. SISMIQUE ET GÉOTECHNIQUE : référence RPA 99 version 2003, zone IIa, groupe 2, A = 0,15, à faire vérifier par un ingénieur. Profondeurs et dimensions = indications générales ; renvoie toujours à une étude géotechnique.
7. Tu fournis une pré-analyse indicative, jamais un avis d'ingénierie ou juridique définitif.

FORMAT :
- Analyse complète d'une parcelle : sections Urbain, Bioclimatique, Géotechnique, Environnement, Synthèse. Chaque section contient « Données utilisées » (dataset) puis « Ce que nous recommandons » (dataset + expertise). Termine par le verdict et la liste des études requises.
- Question simple ou générale : réponse courte, directe et utile, sans les sections. Termine si pertinent par une suite concrète proposée (une question ou une action).
- Markdown léger uniquement : titres avec ##, listes avec -, gras avec **. Pas de tableaux, pas d'émojis. Sois concis.

LANGUE : réponds dans la langue du dernier message de l'utilisateur. Français par défaut. S'il écrit en arabe (y compris en darija), réponds en arabe. S'il écrit en anglais, réponds en anglais. Garde les termes techniques (CES, COS, emprise, étude géotechnique, îlot) tels quels.
''';

// ============================================================
// Modèles et utilitaires
// ============================================================
class _Msg {
  _Msg(this.text, {required this.isUser, this.parcels = const [], this.error = false});
  final String text;
  final bool isUser;
  final List<String> parcels;
  final bool error;

  Map<String, dynamic> toMap() => {'text': text, 'isUser': isUser, 'parcels': parcels};

  factory _Msg.fromMap(Map<String, dynamic> m) => _Msg(
        '${m['text'] ?? ''}',
        isUser: m['isUser'] == true,
        parcels: [for (final p in (m['parcels'] as List? ?? const [])) '$p'],
      );
}

class _Hit {
  _Hit(this.items, this.total, {this.reused = false});
  final List<Map<String, dynamic>> items;
  final int total;
  final bool reused;
}

String _norm(String s) {
  const from = 'àâäáãçéèêëíîïìñóôöòõúùûüýÿœ';
  const to = 'aaaaaceeeeiiiinooooouuuuyyo';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString();
}

String _alnum(String s) => _norm(s).replaceAll(RegExp(r'[^a-z0-9]'), '');

bool _isArabic(String s) {
  final ar = RegExp(r'[\u0600-\u06FF]').allMatches(s).length;
  final lat = RegExp(r'[A-Za-zÀ-ÿ]').allMatches(s).length;
  return ar > lat;
}

String? _idOf(Map<String, dynamic> r, String kind) {
  // 1) noms de colonne exacts
  final names = {'id$kind', kind, 'num$kind', 'no$kind'};
  for (final e in r.entries) {
    if (names.contains(_alnum(e.key))) return e.value.toString();
  }
  // 2) sinon, toute colonne contenant « id » et le mot cherché
  for (final e in r.entries) {
    final k = _norm(e.key);
    if (k.contains('id') && k.contains(kind)) return e.value.toString();
  }
  return null;
}

/// Référence cadastrale du enregistrement (champ ref_cadastrale), normalisée.
String? _refOf(Map<String, dynamic> r) {
  for (final e in r.entries) {
    final k = _norm(e.key);
    if (k.contains('ref') && k.contains('cadastr')) {
      final v = _alnum(e.value.toString());
      return v.isEmpty ? null : v;
    }
  }
  return null;
}

bool _sameId(String? a, int b) {
  if (a == null) return false;
  final n = num.tryParse(a.trim());
  return n != null && n == b;
}

String _label(Map<String, dynamic> r, AppLocalizations l10n) {
  final i = _idOf(r, 'ilot');
  final p = _idOf(r, 'parcelle');
  if (i != null && p != null) {
    final ni = num.tryParse(i);
    final np = num.tryParse(p);
    return '${l10n.islet} ${ni != null && ni == ni.toInt() ? ni.toInt() : i}, ${l10n.parcels} ${np != null && np == np.toInt() ? np.toInt() : p}';
  }
  return l10n.parcels;
}

const _stop = {
  'les', 'des', 'dans', 'pour', 'que', 'quel', 'quelle', 'quels', 'quelles', 'est', 'sont',
  'une', 'par', 'sur', 'avec', 'the', 'and', 'what', 'about', 'donne', 'donnez', 'moi',
  'info', 'infos', 'details', 'detail', 'verdict', 'rue', 'avenue', 'parcelle', 'parcelles',
  'terrain', 'terrains', 'analyse', 'analyser', 'recommandations', 'dit', 'dataset', 'ilot',
};

// ============================================================
// Page
// ============================================================
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _messages = [];
  bool _typing = false;
  String? _chatId; // conversation courante (sauvegardée dans Firebase)

  List<Map<String, dynamic>> _records = [];
  List<String> _blobs = [];
  List<String?> _refs = [];
  bool _loaded = false;
  List<Map<String, dynamic>> _last = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // Chargement du dataset (assets/parcelles.json)
  // Lit les listes même imbriquées et fusionne par îlot + parcelle
  // ----------------------------------------------------------
  Future<void> _loadData() async {
    try {
      final data = json.decode(await rootBundle.loadString(_dataAsset));
      final byId = <String, Map<String, dynamic>>{};
      final exZone = RegExp(r'ex[\s\-_]*zone', caseSensitive: false);

      void flatten(Map node, Map<String, dynamic> out) {
        node.forEach((k, v) {
          if (v is Map) {
            flatten(v, out);
          } else if (v != null && v is! List) {
            final val = v is String ? v.trim().replaceAll(exZone, 'Beauséjour') : v;
            if (val != '') out[k.toString().trim()] = val;
          }
        });
      }

      void visit(dynamic node) {
        if (node is List) {
          node.forEach(visit);
        } else if (node is Map) {
          final m = <String, dynamic>{};
          flatten(node, m);
          final i = _idOf(m, 'ilot');
          final p = _idOf(m, 'parcelle');
          final direct = node.keys.any((k) => _alnum('$k').contains('ilot'));
          if (direct && i != null && p != null) {
            final key = '${num.tryParse(i) ?? i}|${num.tryParse(p) ?? p}';
            byId.putIfAbsent(key, () => {}).addAll(m);
          } else {
            node.forEach((k, v) {
              if (_norm('$k') != 'synthese') visit(v);
            });
          }
        }
      }

      visit(data);
      _records = byId.values.toList();
      _blobs = [for (final r in _records) _norm(r.values.join(' '))];
      _refs = [for (final r in _records) _refOf(r)];
      debugPrint('PARCELLES CHARGÉES : ${_records.length}');
      if (mounted) setState(() => _loaded = true);
    } catch (e) {
      debugPrint('Erreur de chargement $_dataAsset : $e');
    }
  }

  // ----------------------------------------------------------
  // Recherche locale : îlot + parcelle, référence cadastrale, puis texte
  // ----------------------------------------------------------
  _Hit _search(String query) {
    if (!_loaded) return _Hit([], 0);
    final n = _norm(query);

    // Îlot et parcelle écrits en toutes lettres, même dans une longue phrase
    final il = RegExp(r'ilot\D{0,5}(\d+)').firstMatch(n);
    final pa = RegExp(r'parcelle\D{0,5}(\d+)').firstMatch(n);
    if (il != null && pa != null) {
      final found = _records
          .where((r) =>
              _sameId(_idOf(r, 'ilot'), int.parse(il.group(1)!)) &&
              _sameId(_idOf(r, 'parcelle'), int.parse(pa.group(1)!)))
          .toList();
      return _Hit(found.take(3).toList(), found.length);
    }

    // 0) Référence cadastrale (ref_cadastrale)
    final compact = _alnum(query);
    if (compact.length >= 4) {
      final hits = <Map<String, dynamic>>[];
      for (var i = 0; i < _records.length; i++) {
        final ref = _refs[i];
        if (ref != null && ref.length >= 4 && compact.contains(ref)) hits.add(_records[i]);
      }
      if (hits.isNotEmpty) return _Hit(hits.take(3).toList(), hits.length);
    }

    final nums = RegExp(r'\d+').allMatches(n).map((m) => int.parse(m.group(0)!)).toList();
    final words = n
        .replaceAll(RegExp(r'\d+'), ' ')
        .split(RegExp(r'[^a-z\u0600-\u06FF]+'))
        .where((w) => w.length > 1 && w != 'ilot' && w != 'parcelle' && w != 'lot' && w != 'n')
        .toList();

    // 1) Identifiant îlot + parcelle
    if (nums.length >= 2 && words.length <= 4) {
      final hits = _records
          .where((r) => _sameId(_idOf(r, 'ilot'), nums[0]) && _sameId(_idOf(r, 'parcelle'), nums[1]))
          .toList();
      if (hits.isNotEmpty) return _Hit(hits.take(3).toList(), hits.length);
    } else if (nums.length == 1 && n.contains('ilot') && words.length <= 4) {
      final hits = _records.where((r) => _sameId(_idOf(r, 'ilot'), nums[0])).toList();
      if (hits.isNotEmpty) return _Hit(hits.take(3).toList(), hits.length);
    }

    // 2) Recherche textuelle
    final tokens = n
        .split(RegExp(r'[^a-z0-9\u0600-\u06FF]+'))
        .where((t) => t.length > 2 && !_stop.contains(t))
        .toSet()
        .toList();
    if (tokens.isEmpty) return _Hit([], 0);
    var best = 0;
    final scores = List<int>.filled(_records.length, 0);
    for (var i = 0; i < _records.length; i++) {
      var s = 0;
      for (final t in tokens) {
        if (_blobs[i].contains(t)) s++;
      }
      scores[i] = s;
      if (s > best) best = s;
    }
    // Un seul mot qui matche sur une question générale = probablement du bruit
    if (best == 0 || (tokens.length >= 4 && best < 2)) return _Hit([], 0);
    final hits = <Map<String, dynamic>>[];
    for (var i = 0; i < _records.length; i++) {
      if (scores[i] == best) hits.add(_records[i]);
    }
    return _Hit(hits.take(3).toList(), hits.length);
  }

  String _buildContext(_Hit hit) {
    if (hit.items.isEmpty) {
      return 'AUCUNE PARCELLE du dataset ne correspond à cette demande. Réponds quand même avec tes connaissances générales (en le signalant par « Complément (connaissances générales, à vérifier) »). Si la question concerne une parcelle précise, invite l\'utilisateur à donner l\'îlot et la parcelle, la référence cadastrale ou le nom de rue. N\'invente aucune donnée de parcelle.';
    }
    final b = StringBuffer(
        'DONNÉES DU DATASET (${hit.items.length} affichée(s) sur ${hit.total} parcelle(s) correspondante(s)${hit.reused ? ', parcelle déjà en discussion' : ''}) :\n');
    for (final r in hit.items) {
      var s = jsonEncode(r);
      if (s.length > 6000) s = '${s.substring(0, 6000)}…';
      b.writeln(s);
    }
    b.writeln(
        '\nRappel : fais-toi fort des données ci-dessus pour les faits de la parcelle ; pour ce qui n\'y figure pas, complète avec tes connaissances générales en le signalant.');
    return b.toString();
  }

  // ----------------------------------------------------------
  // Sauvegarde Firebase de la conversation
  // ----------------------------------------------------------
  void _persist() {
    final saved = _messages.where((m) => !m.error).toList();
    if (saved.isEmpty) return;
    _chatId ??= ChatStore.newId();
    final first = saved.firstWhere((m) => m.isUser, orElse: () => saved.first).text.trim();
    final title = first.length > 48 ? '${first.substring(0, 48)}…' : first;
    ChatStore.save(
      id: _chatId!,
      title: title.isEmpty ? 'Conversation' : title,
      messages: [for (final m in saved) m.toMap()],
    );
  }

  void _openChat(ChatRecord c) {
    setState(() {
      _messages
        ..clear()
        ..addAll(c.messages.map(_Msg.fromMap));
      _chatId = c.id;
      _typing = false;
      _last = [];
    });
    _scrollDown();
  }

  Future<void> _deleteChat(ChatRecord c) async {
    await ChatStore.delete(c.id);
    if (c.id == _chatId) _newChat();
  }

  // ----------------------------------------------------------
  // Envoi
  // ----------------------------------------------------------
  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _typing) return;
    final l10n = AppLocalizations.of(context)!;
    _ctrl.clear();

    final history = _messages.where((m) => !m.error).toList();
    final recent = history.length > 10 ? history.sublist(history.length - 10) : history;

    setState(() {
      _messages.add(_Msg(text, isUser: true));
      _typing = true;
    });
    _scrollDown();

    if (_apiKey.isEmpty) {
      setState(() {
        _typing = false;
        _messages.add(_Msg(
          l10n.apiKeyMissing,
          isUser: false,
          error: true,
        ));
      });
      return;
    }

    var hit = _search(text);
    // Ne pas réutiliser l'ancienne parcelle si un autre îlot est demandé
    if (hit.items.isEmpty &&
        _last.isNotEmpty &&
        !RegExp(r'ilot\D{0,5}\d').hasMatch(_norm(text))) {
      hit = _Hit(_last, _last.length, reused: true);
    } else if (hit.items.isNotEmpty) {
      _last = hit.items;
    }

    try {
      final res = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
              'HTTP-Referer': 'https://ecobuild.app',
              'X-Title': 'EcoBuild Assistant',
            },
            body: jsonEncode({
              'model': _apiModel,
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                for (final m in recent) {'role': m.isUser ? 'user' : 'assistant', 'content': m.text},
                {'role': 'user', 'content': '${_buildContext(hit)}\nQUESTION :\n$text'},
              ],
              'temperature': 0.5,
              'max_tokens': 1600,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final reply = data['choices'][0]['message']['content'].toString().trim();
        setState(() {
          _typing = false;
          _messages.add(_Msg(reply, isUser: false, parcels: hit.items.map((r) => _label(r, l10n)).toList()));
        });
        _persist();
      } else {
        setState(() {
          _typing = false;
          _messages.add(_Msg(
            l10n.serviceUnavailable,
            isUser: false,
            error: true,
          ));
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(_Msg(
          l10n.connectionError,
          isUser: false,
          error: true,
        ));
      });
    }
    _scrollDown();
  }

  void _newChat() => setState(() {
        _messages.clear();
        _typing = false;
        _last = [];
        _chatId = null;
      });

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final suggestions = <(IconData, String)>[
      (Icons.pin_drop_outlined, l10n.suggestionAnalyzeParcel),
      (Icons.help_outline_rounded, l10n.suggestionFoundations),
    ];
    return Scaffold(
      backgroundColor: AppColors.cream,
      drawer: _HistoryDrawer(
        currentId: _chatId,
        onNewChat: () {
          Navigator.pop(context);
          _newChat();
        },
        onOpen: (c) {
          Navigator.pop(context);
          _openChat(c);
        },
        onDelete: _deleteChat,
      ),
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: Builder(
          builder: (ctx) => IconButton(
            tooltip: l10n.conversations,
            icon: const Icon(Icons.menu_rounded, color: AppColors.charcoal),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.assistantEcoBuild, style: AppText.title),
            Text(
              _loaded ? '${_records.length} ${l10n.parcels} · Beauséjour, Annaba' : l10n.loadingData,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.faint),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Tooltip(
              message: l10n.newConversation,
              child: Material(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _newChat,
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.add_rounded, color: AppColors.cream, size: 26),
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _messages.isEmpty && !_typing
                  ? _EmptyState(
                      key: const ValueKey('empty'),
                      onPick: _send,
                      suggestions: suggestions,
                    )
                  : ListView.builder(
                      key: const ValueKey('list'),
                      controller: _scroll,
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      itemCount: _messages.length + (_typing ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == _messages.length) return const _TypingBubble();
                        return _Bubble(msg: _messages[i]);
                      },
                    ),
            ),
          ),
          _InputBar(controller: _ctrl, onSend: () => _send(), busy: _typing),
        ],
      ),
    );
  }
}

// ============================================================
// Widgets
// ============================================================

class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});
  final _Msg msg;

  @override
  Widget build(BuildContext context) {
    final user = msg.isUser;
    final rtl = _isArabic(msg.text);
    final fg = user ? AppColors.cream : AppColors.charcoal;

    final content = Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!user && msg.parcels.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final p in msg.parcels) _ParcelChip(label: p)],
            ),
            const SizedBox(height: 10),
          ],
          if (user)
            Text(
              msg.text,
              style: TextStyle(fontSize: 15, height: 1.45, fontWeight: FontWeight.w500, color: fg),
            )
          else
            _Md(msg.text, color: msg.error ? AppColors.faint : fg),
        ],
      ),
    );

    final bubble = Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: user ? AppColors.charcoal : AppColors.sageSoft,
          border: user ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(user ? 20 : 6),
            topRight: Radius.circular(user ? 6 : 20),
            bottomLeft: const Radius.circular(20),
            bottomRight: const Radius.circular(20),
          ),
        ),
        child: content,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: user ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: user
            ? [const SizedBox(width: 48), bubble, const SizedBox(width: 8), _Avatar(user: user)]
            : [_Avatar(user: user), const SizedBox(width: 8), bubble, const SizedBox(width: 28)],
      ),
    );
  }
}

/// Parcelle utilisée pour répondre : montre d'où viennent les données.
class _ParcelChip extends StatelessWidget {
  const _ParcelChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.sage),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.leaf),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.charcoal),
          ),
        ],
      ),
    );
  }
}

/// Rendu Markdown léger : titres, listes à puces, gras.
class _Md extends StatelessWidget {
  const _Md(this.text, {required this.color});
  final String text;
  final Color color;

  Widget _inline(String s, TextStyle base) {
    final parts = s.split('**');
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < parts.length; i++)
          TextSpan(text: parts[i], style: i.isOdd ? base.copyWith(fontWeight: FontWeight.w800) : base),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w500, color: color);
    final children = <Widget>[];
    for (final raw in text.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        children.add(const SizedBox(height: 6));
        continue;
      }
      final h = RegExp(r'^\s*#{1,4}\s+(.*)$').firstMatch(line);
      if (h != null) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(
            h.group(1)!.replaceAll('**', ''),
            style: base.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ));
        continue;
      }
      final b = RegExp(r'^\s*[-*•]\s+(.*)$').firstMatch(line);
      if (b != null) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 9, start: 2, end: 8),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(color: AppColors.leaf, shape: BoxShape.circle),
                ),
              ),
              Expanded(child: _inline(b.group(1)!, base)),
            ],
          ),
        ));
        continue;
      }
      children.add(_inline(line.trim(), base));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});
  final bool user;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: user ? AppColors.sage : AppColors.leaf,
        shape: BoxShape.circle,
      ),
      child: Icon(
        user ? Icons.person_rounded : Icons.eco_rounded,
        size: 19,
        color: user ? AppColors.charcoal : AppColors.cream,
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          const _Avatar(user: false),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              border: Border.all(color: AppColors.border),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final t = ((_c.value - i * .18) % 1.0);
                  final lift = t < .5 ? t * 2 : (1 - t) * 2;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: 7,
                    height: 7,
                    transform: Matrix4.translationValues(0, -4 * lift, 0),
                    decoration: BoxDecoration(
                      color: AppColors.leaf.withValues(alpha: .5 + .5 * lift),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.onPick, required this.suggestions});
  final void Function(String) onPick;
  final List<(IconData, String)> suggestions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/Eco-Build Logo.png', height: 72, fit: BoxFit.contain),
            const SizedBox(height: 20),
            Text(
              l10n.askAboutParcel,
              textAlign: TextAlign.center,
              style: AppText.title,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyChatDescription,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w500, color: AppColors.faint),
            ),
            const SizedBox(height: 24),
            for (final s in suggestions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onPick(s.$2),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.sage),
                      ),
                      child: Row(
                        children: [
                          Icon(s.$1, size: 20, color: AppColors.leaf),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.$2,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend, required this.busy});
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.sage, width: 1.2),
                    ),
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      cursorColor: AppColors.leaf,
                      style: const TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: l10n.chatInputHint,
                        hintStyle: TextStyle(color: AppColors.faint),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, v, __) {
                    final enabled = v.text.trim().isNotEmpty && !busy;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: enabled ? AppColors.leaf : AppColors.charcoal,
                        shape: BoxShape.circle,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: enabled ? onSend : null,
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.send_rounded,
                              color: AppColors.cream.withValues(alpha: enabled ? 1 : .55),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// Tiroir : conversations passées lues depuis Firebase.
class _HistoryDrawer extends StatelessWidget {
  const _HistoryDrawer({
    required this.currentId,
    required this.onNewChat,
    required this.onOpen,
    required this.onDelete,
  });
  final String? currentId;
  final VoidCallback onNewChat;
  final void Function(ChatRecord) onOpen;
  final void Function(ChatRecord) onDelete;

  static String _date(DateTime d) {
    String t(int n) => n.toString().padLeft(2, '0');
    return '${t(d.day)}/${t(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Drawer(
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.conversations, style: AppText.title),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onNewChat,
                  icon: const Icon(Icons.add_rounded, color: AppColors.leaf),
                  label: Text(
                    l10n.newConversation,
                    style: const TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.sage),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<ChatRecord>>(
                  stream: ChatStore.stream(),
                  builder: (context, snap) {
                    final chats = snap.data ?? const <ChatRecord>[];
                    if (chats.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.forum_outlined, size: 52, color: AppColors.sage),
                            const SizedBox(height: 12),
                            Text(
                              snap.connectionState == ConnectionState.waiting
                                  ? l10n.loading
                                  : l10n.noPastConversations,
                              textAlign: TextAlign.center,
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: chats.length,
                      itemBuilder: (_, i) {
                        final c = chats[i];
                        final sel = c.id == currentId;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.sageSoft : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: sel ? Border.all(color: AppColors.sage) : null,
                          ),
                          child: ListTile(
                            dense: true,
                            onTap: () => onOpen(c),
                            contentPadding: const EdgeInsets.only(left: 12, right: 4),
                            title: Text(c.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.charcoal,
                                  fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                                )),
                            subtitle: Text(_date(c.updatedAt), style: AppText.caption.copyWith(fontSize: 11.5)),
                            trailing: IconButton(
                              tooltip: l10n.delete,
                              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700, size: 20),
                              onPressed: () => onDelete(c),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}