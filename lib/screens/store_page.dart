
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../generated/l10n/app_localizations.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';

// =====================================================
// STORE
// =====================================================

class StorePage extends StatefulWidget {
  const StorePage({super.key, this.recommendedIds = const []});

  final List<String> recommendedIds;

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  List<Map<String, dynamic>> _all = [];
  bool _loaded = false;
  String _cat = 'all';
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = json.decode(
        await rootBundle.loadString('assets/materials.json'),
      );

      final list = d is Map ? d['materials'] : d;

      if (list is List) {
        _all = [
          for (final e in list)
            if (e is Map) Map<String, dynamic>.from(e),
        ];
      }
    } catch (_) {}

    if (_all.any(_isRec)) {
      _cat = 'recommended';
    }

    if (mounted) {
      setState(() => _loaded = true);
    }
  }

  bool _isRec(Map<String, dynamic> m) =>
      widget.recommendedIds.contains('${m['id']}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.charcoal),
        title: Text(
          l10n.store,
          style: const TextStyle(
            color: AppColors.charcoal,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (!_loaded) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.leaf),
      );
    }

    if (_all.isEmpty) {
      return _empty(
        Icons.inventory_2_outlined,
        l10n.noMaterials,
      );
    }

    final categories = [
      if (_all.any(_isRec)) 'recommended',
      'all',
      ...{
        for (final m in _all) '${m['category'] ?? ''}',
      }.where((c) => c.isNotEmpty),
    ];

    final q = _q.toLowerCase();

    final items = _all.where((m) {
      if (_cat == 'recommended') {
        if (!_isRec(m)) return false;
      } else if (_cat != 'all' && '${m['category']}' != _cat) {
        return false;
      }

      if (q.isEmpty) return true;

      return '${m['name_fr']} ${m['producer_or_origin']} ${m['category']}'
          .toLowerCase()
          .contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: l10n.searchMaterial,
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.leaf,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.sage),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.sage),
              ),
            ),
          ),
        ),

        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      _categoryLabel(c, l10n),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    selected: _cat == c,
                    selectedColor: AppColors.sage,
                    backgroundColor: AppColors.surface,
                    onSelected: (_) => setState(() => _cat = c),
                  ),
                ),
            ],
          ),
        ),

        Expanded(
          child: items.isEmpty
              ? _empty(
                  Icons.search_off_rounded,
                  l10n.noResults,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _MaterialCard(
                    m: items[i],
                    recommended: _isRec(items[i]),
                  ),
                ),
        ),
      ],
    );
  }

  String _categoryLabel(String category, AppLocalizations l10n) {
    if (category == 'all') return l10n.allMaterials;
    if (category == 'recommended') return l10n.recommended;
    return category;
  }
}

// =====================================================
// PRICE FORMAT
// =====================================================

String _dzd(num v) {
  final s = v.round().toString();
  final b = StringBuffer();

  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      b.write(' ');
    }
    b.write(s[i]);
  }

  return '$b DA';
}

// =====================================================
// EMPTY STATE
// =====================================================

Widget _empty(IconData icon, String text) => Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.sage),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );

// =====================================================
// MATERIAL CARD
// =====================================================

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({
    required this.m,
    this.recommended = false,
  });

  final Map<String, dynamic> m;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final avg = m['price_avg_DZD'] as num?;
    final idx = m['sustainability_index'] as num?;
    final eco = '${m['eco_affordable_pick']}' == 'Yes';

    final use = '${m['typical_use'] ?? ''}'.trim();
    final notes = '${m['annaba_notes'] ?? ''}'.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => _details(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IconBadge(
              icon: Icons.inventory_2_outlined,
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m['name_fr'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${m['producer_or_origin'] ?? ''} · ${m['category'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontSize: 12),
                  ),
                  if (use.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      use,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      notes,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (recommended)
                        _tag(l10n.recommended, AppColors.leaf),
                      _tag(
                        avg == null
                            ? l10n.priceNotPublished
                            : '${_dzd(avg)} / ${m['unit'] ?? l10n.unit}',
                        AppColors.charcoal,
                      ),
                      if (eco)
                        _tag(l10n.ecoAffordable, AppColors.leaf),
                    ],
                  ),
                ],
              ),
            ),
            if (idx != null) ...[
              const SizedBox(width: 8),
              Column(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.leaf,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      idx.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.sustainability,
                    style: AppText.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tag(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: c.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          t,
          style: TextStyle(
            color: c,
            fontWeight: FontWeight.w700,
            fontSize: 11.5,
          ),
        ),
      );

  void _details(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final rows = <(String, String)>[
      (l10n.usage, '${m['typical_use'] ?? '—'}'),
      (l10n.origin, '${m['origin'] ?? '—'}'),

      if (m['price_min_DZD'] != null && m['price_max_DZD'] != null)
        (
          l10n.priceRange,
          '${_dzd(m['price_min_DZD'] as num)} – ${_dzd(m['price_max_DZD'] as num)}',
        ),

      (
        l10n.priceStatus,
        '${m['price_status'] ?? '—'} '
            '(${m['price_period'] ?? '—'}, '
            '${l10n.confidence} ${m['price_confidence'] ?? '—'})',
      ),

      if (m['lambda_W_mK'] != null)
        (
          l10n.thermalConductivity,
          '${m['lambda_W_mK']} W/m·K',
        ),

      if (m['embodied_CO2_kg_per_kg'] != null)
        (
          l10n.embodiedCO2,
          '${m['embodied_CO2_kg_per_kg']} kg/kg',
        ),

      (
        l10n.annabaNotes,
        '${m['annaba_notes'] ?? '—'}',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * .8,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${m['name_fr'] ?? ''}',
                style: AppText.title,
              ),
              const SizedBox(height: 12),
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.$1,
                        style: AppText.caption.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
