
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../generated/l10n/app_localizations.dart';
import '../services/eco_rules.dart';
import '../services/parcel_repo.dart';
import '../services/report_engine.dart';
import '../services/report_export.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/parcel_charts.dart';
import '../widgets/result_actions.dart';

/// Résultats : Urbain · Bioclimatique · Géotechnique · Environnement · Synthèse,
/// puis les représentations graphiques (plan 2D, coupe solaire, surfaces).

class ResultPage extends StatefulWidget {
  const ResultPage({
    super.key,
    required this.parcel,
    required this.goalLabel,
    required this.report,
    this.photoError,
    this.goalKey,
    this.photo = const {},
    this.photoProvided = false,
    this.saved = false,
  });

  final Parcel parcel;
  final String goalLabel;
  final Report report;
  final String? photoError;
  final String? goalKey;
  final Map<String, dynamic> photo;
  final bool photoProvided;
  final bool saved;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  Parcel get parcel => widget.parcel;
  String get goalLabel => widget.goalLabel;
  Report get report => widget.report;
  String? get photoError => widget.photoError;

  late final Future<List<ExtraSection>> _extras = EcoRules.build(
    p: widget.parcel,
    goalKey: widget.goalKey ??
        (widget.goalLabel.toLowerCase().contains('hangar')
            ? 'hangar'
            : ''),
    report: widget.report,
  );

  // Clés des 4 graphiques, capturés en images pour l'export PDF.
  final _keys = List.generate(4, (_) => GlobalKey());

  Future<void> _capture() async {
    final out = <Uint8List>[];
    for (final k in _keys) {
      final b =
          k.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (b == null) continue;
      final img = await b.toImage(pixelRatio: 2);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      if (d != null) out.add(d.buffer.asUint8List());
    }
    debugPrint('CHARTS CAPTURED: ${out.length}');
    ReportExport.charts = out;
  }

  static Color _lvl(Level l) => switch (l) {
        Level.ok => AppColors.leaf,
        Level.info => Colors.blueGrey,
        Level.warn => Colors.orange.shade800,
        Level.risk => Colors.red.shade700,
      };

  static Color _verdict(String v) => switch (v) {
        'Favorable' => AppColors.leaf,
        'Défavorable' => Colors.red.shade700,
        _ => Colors.orange.shade800,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = parcel;

    // Source unique : l'emprise calculée par le rapport (pas celle de la base)
    final empC = report.footprintM2;
    final ex = p.empriseExistante;

    final charts = <(String, String?, Widget)>[
      (
        l10n.parcelPlanTitle,
        l10n.parcelPlanCaption,
        ParcelPlan(parcel: p, emprise: empC),
      ),
      (
        l10n.sunSectionTitle,
        l10n.sunSectionCaption,
        SunSectionR1(
          levels: report.targetLevels,
          dir: p.orient,
          summerLabel: l10n.sunSummer,
          winterLabel: l10n.sunWinter,
          groundFloorLabel: l10n.sunGroundFloor,
          upperFloorLabel: l10n.sunUpperFloor,
          facadeDescription: l10n.sunFacadeDescription(p.orient),
        ),
      ),
      (
        l10n.footprintChartTitle,
        null,
        BarsChart(items: [
          (l10n.parcelArea, p.surface, AppColors.sage),
          (l10n.maxFootprint, p.empriseMax ?? 0, Colors.blueGrey),
          (l10n.buildableFootprint, empC, AppColors.leaf),
          if (ex != null)
            (l10n.existingFootprint, ex, Colors.orange.shade700),
        ]),
      ),
      (
        l10n.floorAreaChartTitle,
        l10n.floorAreaChartCaption,
        BarsChart(items: [
          (l10n.maxFloorArea, p.plancherMax ?? 0, Colors.blueGrey),
          (
            l10n.projectLevels(
              ReportEngine.rn(report.targetLevels),
            ),
            report.capacityM2,
            AppColors.leaf,
          ),
        ]),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.charcoal),
        title: Text(
          l10n.analysisResults,
          style: const TextStyle(
            color: AppColors.charcoal,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.download,
            icon: const Icon(Icons.download_rounded),
            onPressed: () async {
              await _capture();
              if (!mounted) return;
              showExportSheet(
                context,
                parcel: p,
                goalLabel: goalLabel,
                report: report,
                extras: _extras,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(l10n),
            const SizedBox(height: 18),
            for (var i = 0; i < report.sections.length; i++)
              ..._section(i + 1, report.sections[i], l10n),
            FutureBuilder<List<ExtraSection>>(
              future: _extras,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.leaf,
                      ),
                    ),
                  );
                }

                final extras = snap.data ?? const <ExtraSection>[];
                final first = report.sections.length + 1;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (extras.isEmpty) ...[
                      Text(
                        l10n.recommendationsUnavailable,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    for (var i = 0; i < extras.length; i++)
                      ..._extraSection(first + i, extras[i], l10n),
                    ..._synthese(first + extras.length, l10n),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            _title(l10n.graphicalRepresentations),
            for (var i = 0; i < charts.length; i++)
              _chartCard(
                i,
                charts[i].$1,
                charts[i].$2,
                charts[i].$3,
              ),
            FutureBuilder<List<ExtraSection>>(
              future: _extras,
              builder: (_, snap) {
                final ids = {
                  for (final e in snap.data ?? const <ExtraSection>[])
                    ...e.materialIds
                }.toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (ids.isNotEmpty) StorePromoCard(ids: ids),
                    if (!widget.saved)
                      SaveRecoBar(
                        parcel: p,
                        goalKey: widget.goalKey ?? 'villa',
                        goalLabel: goalLabel,
                        verdict: report.verdict,
                        photo: widget.photo,
                        photoProvided: widget.photoProvided,
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            _disclaimer(l10n),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- en-tête
  Widget _header(AppLocalizations l10n) {
    final p = parcel;

    return _card(
      color: AppColors.sageSoft,
      border: AppColors.sage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            p.voie ?? '—',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(Icons.square_foot_rounded, '${p.surface.round()} m²'),
              _chip(Icons.crop_free, p.forme ?? '—'),
              _chip(Icons.layers_outlined, p.sol ?? '—'),
              _chip(Icons.home_work_outlined, goalLabel),
              if (p.refCadastrale != null)
                _chip(Icons.tag, 'Réf. ${p.refCadastrale}'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: _verdict(report.verdict).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.verdictLine(report.verdict.toLowerCase()),
              style: TextStyle(
                color: _verdict(report.verdict),
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- sections
  List<Widget> _section(
    int n,
    Section s,
    AppLocalizations l10n,
  ) =>
      [
        _title('$n. ${s.title}'),
        _label(l10n.dataUsed),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in s.data) _dataChip(d.$1, d.$2),
          ],
        ),
        const SizedBox(height: 12),
        _label(l10n.ourRecommendations),
        for (final r in s.recs) _rec(r.label, r.text, r.level),
        const SizedBox(height: 14),
      ];

  List<Widget> _extraSection(
    int n,
    ExtraSection s,
    AppLocalizations l10n,
  ) =>
      [
        _title('$n. ${s.title}'),
        _label(l10n.dataUsed),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in s.data) _dataChip(d.$1, d.$2),
          ],
        ),
        const SizedBox(height: 12),
        _label(l10n.ourRecommendations),
        for (final r in s.recs) _rec(r.label, r.text, r.level),
        for (final note in s.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '• $note',
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.black54,
                height: 1.45,
              ),
            ),
          ),
        const SizedBox(height: 14),
      ];

  // ---------------------------------------------------------------- synthèse
  List<Widget> _synthese(
    int n,
    AppLocalizations l10n,
  ) =>
      [
        _title('$n. ${l10n.synthesis}'),
        _card(
          color: _verdict(report.verdict).withValues(alpha: .08),
          border: _verdict(report.verdict).withValues(alpha: .5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l10n.verdict}: ${report.verdict}',
                style: TextStyle(
                  color: _verdict(report.verdict),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                report.verdictText,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  height: 1.55,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ];

  // ----------------------------------------------------------------- widgets
  Widget _rec(String label, String text, Level level) {
    final c = _lvl(level);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: c),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: c,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.55,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chartCard(
    int k,
    String title,
    String? caption,
    Widget chart,
  ) =>
      RepaintBoundary(
        key: _keys[k],
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.charcoal,
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    caption,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                chart,
              ],
            ),
          ),
        ),
      );

  Widget _disclaimer(AppLocalizations l10n) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          l10n.analysisDisclaimer,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
            height: 1.5,
          ),
        ),
      );

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.black45,
          ),
        ),
      );

  Widget _card({
    required Widget child,
    Color? color,
    Color? border,
  }) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border ?? Colors.grey.shade200),
        ),
        child: child,
      );

  Widget _chip(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(i, size: 16, color: AppColors.leaf),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                t,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _dataChip(String k, String v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.sage),
        ),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.charcoal,
            ),
            children: [
              TextSpan(
                text: '$k : ',
                style: const TextStyle(color: Colors.black54),
              ),
              TextSpan(
                text: v,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
}

// ======================================================= coupe solaire R+1
class SunSectionR1 extends StatelessWidget {
  const SunSectionR1({
    super.key,
    required this.levels,
    required this.dir,
    required this.summerLabel,
    required this.winterLabel,
    required this.groundFloorLabel,
    required this.upperFloorLabel,
    required this.facadeDescription,
  });

  final int levels;
  final String dir;
  final String summerLabel;
  final String winterLabel;
  final String groundFloorLabel;
  final String upperFloorLabel;
  final String facadeDescription;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1.05,
        child: CustomPaint(
          painter: _SunR1Painter(
            levels,
            dir,
            summerLabel,
            winterLabel,
            groundFloorLabel,
            upperFloorLabel,
            facadeDescription,
          ),
        ),
      );
}

class _SunR1Painter extends CustomPainter {
  const _SunR1Painter(
    this.levels,
    this.dir,
    this.summerLabel,
    this.winterLabel,
    this.groundFloorLabel,
    this.upperFloorLabel,
    this.facadeDescription,
  );

  final int levels;
  final String dir;
  final String summerLabel;
  final String winterLabel;
  final String groundFloorLabel;
  final String upperFloorLabel;
  final String facadeDescription;

  void _t(
    Canvas c,
    String s,
    Offset o,
    Color col, {
    double fs = 12,
    bool bold = true,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: col,
          fontSize: fs,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o);
  }

  @override
  void paint(Canvas c, Size z) {
    final gy = z.height - 34;
    final s = (z.height - 60) / (math.max(3, levels) * 3);
    final fx = z.width * 0.40;
    final bx = z.width * 0.06;
    final fh = 3 * s;

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF1F2A22);

    final fill = Paint()..color = const Color(0xFFE8E2D2);

    final body = Rect.fromLTRB(bx, gy - levels * fh, fx, gy);
    c.drawRect(body, fill);
    c.drawRect(body, line);

    for (var i = 1; i < 2; i++) {
      c.drawLine(
        Offset(bx, gy - i * fh),
        Offset(fx, gy - i * fh),
        line..strokeWidth = 1.5,
      );
    }

    c.drawLine(
      Offset(bx, gy),
      Offset(z.width - 8, gy),
      line..strokeWidth = 2,
    );

    final win = Paint()..color = const Color(0xFF8EC5EA);
    final ov = Paint()
      ..color = const Color(0xFF1F2A22)
      ..strokeWidth = 3;

    for (var i = 0; i < 2; i++) {
      final base = gy - i * fh;
      final bottom = base - 0.9 * s;
      final top = bottom - 2 * s;
      c.drawRect(Rect.fromLTRB(fx - 6, top, fx, bottom), win);
      c.drawLine(
        Offset(fx, top),
        Offset(fx + 0.5 * s, top),
        ov,
      );
    }

    final p = Offset(fx, gy - 0.9 * s);

    void ray(
      double deg,
      Color col,
      String label,
      double len,
      Offset labelShift,
    ) {
      final a = deg * math.pi / 180;
      final e = p + Offset(
        len * math.cos(a),
        -len * math.sin(a),
      );

      c.drawLine(
        p,
        e,
        Paint()
          ..color = col
          ..strokeWidth = 3,
      );

      c.drawCircle(e, 8, Paint()..color = col);
      _t(c, label, e + labelShift, col);
    }

    // étiquette d'été décalée à droite pour ne pas chevaucher le débord
    ray(
      77,
      const Color(0xFFE8833A),
      summerLabel,
      4 * s,
      const Offset(12, -8),
    );

    ray(
      30,
      const Color(0xFFF2B600),
      winterLabel,
      5.2 * s,
      const Offset(-24, -26),
    );

    _t(
      c,
      levels <= 1
          ? groundFloorLabel
          : '$upperFloorLabel${levels - 1}',
      Offset(bx + 10, gy - levels * fh + 8),
      const Color(0xFF1F2A22),
      fs: 16,
    );

    _t(
      c,
      facadeDescription,
      Offset(bx, gy + 10),
      const Color(0xFF1F2A22),
      fs: 12,
      bold: false,
    );
  }

  @override
  bool shouldRepaint(covariant _SunR1Painter oldDelegate) =>
      oldDelegate.levels != levels ||
      oldDelegate.dir != dir ||
      oldDelegate.summerLabel != summerLabel ||
      oldDelegate.winterLabel != winterLabel ||
      oldDelegate.groundFloorLabel != groundFloorLabel ||
      oldDelegate.upperFloorLabel != upperFloorLabel ||
      oldDelegate.facadeDescription != facadeDescription;
}
