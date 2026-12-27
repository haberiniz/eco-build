import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/parcel_repo.dart';
import '../services/report_engine.dart';
import '../theme/app_colors_screen.dart';

// ---------------------------------------------------------------------------
// 1) Plan 2D de la parcelle : retraits, emprise, façades, nord, soleil, vents
// ---------------------------------------------------------------------------
class ParcelPlan extends StatelessWidget {
  const ParcelPlan({super.key, required this.parcel, required this.emprise});
  final Parcel parcel;
  final double emprise;

  @override
  Widget build(BuildContext context) {
    final z = ParcelRepo.zone;
    final c = ParcelRepo.climat;
    double zd(String k) => (z[k] as num?)?.toDouble() ?? 0;
    return AspectRatio(
      aspectRatio: 1.15,
      child: CustomPaint(
        painter: _PlanPainter(
          surface: parcel.surface,
          facade: parcel.facade,
          profondeur: parcel.profondeur,
          orient: parcel.orient,
          // mêmes retraits que le moteur : le plus contraignant (zone / POS),
          // aucun retrait latéral sur les limites mitoyennes
          recul: math.max(zd('recul_alignement_m'), (ParcelRepo.posFront ?? 0).toDouble()),
          retLat: parcel.facadesLibres <= 2
              ? 0
              : math.max(zd('retrait_lateral_m'), (ParcelRepo.posSide ?? 0).toDouble()),
          retFond: math.max(zd('retrait_fond_m'), (ParcelRepo.posFront ?? 0).toDouble()),
          emprise: emprise,
          windSummer: c['vent_dominant_ete']?.toString() ?? 'NE',
          windWinter: c['vent_dominant_hiver']?.toString() ?? 'NO',
        ),
      ),
    );
  }
}

class _PlanPainter extends CustomPainter {
  _PlanPainter({
    required this.surface,
    required this.facade,
    required this.profondeur,
    required this.orient,
    required this.recul,
    required this.retLat,
    required this.retFond,
    required this.emprise,
    required this.windSummer,
    required this.windWinter,
  });

  final double surface;
  final double? facade, profondeur;
  final String orient, windSummer, windWinter;
  final double recul, retLat, retFond, emprise;

  void _text(Canvas c, String t, Offset center,
      {double size = 11, Color? color, bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontSize: size,
              color: color ?? AppColors.charcoal,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _dash(Canvas c, Rect r, Paint p) {
    final path = Path()..addRect(r);
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        c.drawPath(m.extractPath(d, d + 6), p);
        d += 10;
      }
    }
  }

  void _arrow(Canvas c, Offset from, Offset to, Color col) {
    final p = Paint()
      ..color = col
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    c.drawLine(from, to, p);
    final v = (to - from);
    final u = v / v.distance;
    final n = Offset(-u.dy, u.dx);
    c.drawLine(to, to - u * 8 + n * 4.5, p);
    c.drawLine(to, to - u * 8 - n * 4.5, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final a = ReportEngine.ang(orient);
    const m = 46.0;
    final cen = Offset(size.width / 2, size.height / 2 - 6);

    // parcelle schématique : même surface, proportions façade/profondeur
    final ratio = ((facade ?? 1) / ((profondeur ?? 1) <= 0 ? 1 : profondeur!))
        .clamp(0.5, 2.2)
        .toDouble();
    final w = math.sqrt(surface * ratio);
    final d = surface / w;
    final s = math.min((size.width - 2 * m) / w, (size.height - 2 * m - 12) / d);
    final rect = Rect.fromCenter(center: cen, width: w * s, height: d * s);

    // rue (en bas)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(10, rect.bottom + 3, size.width - 10, rect.bottom + 23),
          const Radius.circular(6)),
      Paint()..color = const Color(0xFFCFCFCF),
    );
    _text(canvas, 'RUE · façade $orient', Offset(size.width / 2, rect.bottom + 13), size: 10);

    // parcelle
    canvas.drawRect(rect, Paint()..color = AppColors.sageSoft);
    canvas.drawRect(
        rect,
        Paint()
          ..color = AppColors.leaf
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    // zone de retraits (hachurée en orange léger) = parcelle - enveloppe
    final env = Rect.fromLTRB(rect.left + retLat * s, rect.top + retFond * s,
        rect.right - retLat * s, rect.bottom - recul * s);
    final envOk = env.width > 4 && env.height > 4;
    if (envOk) {
      final band = Path()
        ..addRect(rect)
        ..addRect(env)
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(band, Paint()..color = const Color(0x33E8833A));
      _dash(
          canvas,
          env,
          Paint()
            ..color = AppColors.leaf
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6);
      final envArea = (env.width / s) * (env.height / s);
      final k = envArea <= 0 ? 1.0 : math.min(1.0, emprise / envArea);
      final fp = Rect.fromCenter(
          center: env.center,
          width: env.width * math.sqrt(k),
          height: env.height * math.sqrt(k));
      canvas.drawRect(fp, Paint()..color = AppColors.leaf.withValues(alpha: .55));
      _text(canvas, 'Emprise\n${emprise.round()} m²', fp.center,
          size: 11, color: Colors.white, bold: true);
    } else {
      _text(canvas, 'Retraits > largeur', rect.center,
          size: 11, color: Colors.red.shade700, bold: true);
    }

    // dimensions et façades (décalées pour ne pas passer sous les flèches de vent)
    _text(canvas, '≈ ${w.round()} m', Offset(rect.left + rect.width * .22, rect.top - 9), size: 10);
    _text(canvas, '≈ ${d.round()} m', Offset(rect.left - 24, cen.dy + rect.height * .25), size: 10);
    _text(canvas, ReportEngine.dirOf(a + 180), Offset(rect.left + rect.width * .78, rect.top - 9),
        size: 10, bold: true);
    _text(canvas, ReportEngine.dirOf(a + 90), Offset(rect.left + 9, rect.top + 10),
        size: 10, bold: true);
    _text(canvas, ReportEngine.dirOf(a - 90), Offset(rect.right - 9, rect.top + 10),
        size: 10, bold: true);

    // flèche du nord (coin haut-gauche)
    final th = (180 - a) * math.pi / 180;
    final v = Offset(math.sin(th), -math.cos(th));
    const nc = Offset(26, 30);
    _arrow(canvas, nc - v * 11, nc + v * 11, AppColors.charcoal);
    _text(canvas, 'N', nc + v * 22, size: 11, bold: true);

    // soleil, brise d'été, vent d'hiver (placés sur une ellipse autour de la parcelle)
    final rx = size.width / 2 - 20, ry = size.height / 2 - 26;
    Offset onEllipse(int bearing) {
      final t = (bearing - a + 180) * math.pi / 180;
      return Offset(cen.dx + math.sin(t) * rx, cen.dy - math.cos(t) * ry);
    }

    void wind(String dir, Color col, String label) {
      final pos = onEllipse(ReportEngine.ang(dir));
      final to = pos + ((cen - pos) / (cen - pos).distance) * 26;
      _arrow(canvas, pos, to, col);
      _text(
          canvas,
          label,
          Offset(pos.dx.clamp(34.0, size.width - 34).toDouble(),
              pos.dy < cen.dy ? pos.dy - 10 : pos.dy + 11),
          size: 9,
          color: col,
          bold: true);
    }

    wind(windSummer, const Color(0xFF2E86C1), "Brise d'été");
    wind(windWinter, const Color(0xFF7B4B2A), "Vent d'hiver");

    final sun = onEllipse(180);
    canvas.drawCircle(sun, 8, Paint()..color = const Color(0xFFF5B301));
    _text(canvas, 'Soleil midi', sun + const Offset(0, 17),
        size: 9, color: const Color(0xFF9A6B00), bold: true);
  }

  @override
  bool shouldRepaint(covariant _PlanPainter o) =>
      o.surface != surface || o.orient != orient || o.emprise != emprise;
}

// ---------------------------------------------------------------------------
// 2) Coupe solaire : débord horizontal, soleil d'été et d'hiver
// ---------------------------------------------------------------------------
class SunSection extends StatelessWidget {
  const SunSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ParcelRepo.climat;
    final ete = (c['soleil_midi_ete_deg'] as num?)?.toDouble() ?? 76.5;
    final hiv = (c['soleil_midi_hiver_deg'] as num?)?.toDouble() ?? 29.6;
    final deb = (2 / math.tan(ete * math.pi / 180) * 20).ceil() / 20;
    return AspectRatio(
      aspectRatio: 1.45,
      child: CustomPaint(painter: _SunPainter(ete: ete, hiv: hiv, deb: deb)),
    );
  }
}

class _SunPainter extends CustomPainter {
  _SunPainter({required this.ete, required this.hiv, required this.deb});
  final double ete, hiv, deb;

  void _text(Canvas c, String t, Offset at, Color col, {double size = 11, bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t, style: TextStyle(fontSize: size, color: col, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const ppm = 38.0;
    final ground = size.height - 26;
    final fx = size.width * 0.36;
    final wallTop = ground - 3.4 * ppm;

    // bâtiment
    canvas.drawRect(Rect.fromLTRB(fx - 100, wallTop, fx, ground),
        Paint()..color = const Color(0xFFE8E2D4));
    canvas.drawRect(
        Rect.fromLTRB(fx - 100, wallTop, fx, ground),
        Paint()
          ..color = AppColors.charcoal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // fenêtre de 2 m
    final wTop = ground - 2.9 * ppm, wBot = ground - 0.9 * ppm;
    canvas.drawRect(
        Rect.fromLTRB(fx - 6, wTop, fx, wBot), Paint()..color = const Color(0xFF8EC5E8));
    // débord
    final oy = wTop - 4;
    canvas.drawRect(
        Rect.fromLTRB(fx, oy - 3, fx + deb * ppm, oy), Paint()..color = AppColors.charcoal);
    final tip = Offset(fx + deb * ppm, oy);
    // sol
    canvas.drawLine(
        Offset(0, ground),
        Offset(size.width, ground),
        Paint()
          ..color = AppColors.charcoal
          ..strokeWidth = 2);

    void ray(double elev, Color col, String label) {
      final e = elev * math.pi / 180;
      final shadow = deb * ppm * math.tan(e);
      final end = Offset(fx, math.min(oy + shadow, ground));
      final l = math.min(170.0, (oy - 10) / math.sin(e));
      final start = tip + Offset(math.cos(e), -math.sin(e)) * l;
      canvas.drawLine(
          start,
          end,
          Paint()
            ..color = col
            ..strokeWidth = 2.2);
      canvas.drawRect(
          Rect.fromLTRB(fx, oy, fx + 6, end.dy), Paint()..color = col.withValues(alpha: .45));
      canvas.drawCircle(start, 6, Paint()..color = col);
      _text(canvas, label, start + const Offset(-4, -22), col, size: 11);
    }

    ray(ete, const Color(0xFFE8833A), 'Été ${ete.round()}°');
    ray(hiv, const Color(0xFFF5B301), 'Hiver ${hiv.round()}°');

    _text(
        canvas,
        'Façade au sud · fenêtre 2 m · débord ${deb.toStringAsFixed(2).replaceAll('.', ',')} m',
        Offset(8, size.height - 18),
        AppColors.charcoal,
        size: 10);
  }

  @override
  bool shouldRepaint(covariant _SunPainter o) => o.ete != ete || o.hiv != hiv || o.deb != deb;
}

// ---------------------------------------------------------------------------
// 3) Barres horizontales (surfaces)
// ---------------------------------------------------------------------------
class BarsChart extends StatelessWidget {
  const BarsChart({super.key, required this.items});
  final List<(String, double, Color)> items; // libellé, valeur, couleur

  @override
  Widget build(BuildContext context) {
    final mx = items.fold<double>(1, (a, b) => math.max(a, b.$2));
    return Column(
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                      child: Text(it.$1,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                  Text('${it.$2.round()} m²',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (it.$2 / mx).clamp(0.0, 1.0),
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(it.$3),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}