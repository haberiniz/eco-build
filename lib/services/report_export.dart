import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'eco_rules.dart';
import 'parcel_repo.dart';
import 'pdf_text.dart';
import 'report_engine.dart';

/// Export du rapport complet (toutes les recommandations) en PDF ou Word.
class ReportExport {
  // Police : changez ces 2 chemins pour NotoSans si un symbole s'affiche mal.
  static const _fontRegular = 'assets/fonts/Manrope-Regular.ttf';
  static const _fontBold = 'assets/fonts/Manrope-Bold.ttf';

  /// Version du jeu de données : lue au chargement de ParcelRepo
  /// (clé "version" du JSON, sinon nombre de parcelles). Jamais écrite au hasard.
  static String get datasetVersion => ParcelRepo.version;

  // ------------------------------------------------------------ utilitaires
  static String _fileName(Parcel p) {
    final base = 'EcoBuild_${p.label}'.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return base.replaceAll(RegExp(r'_+$'), '');
  }

  static int _verdictColor(String v) => switch (v) {
        'Favorable' => 0xFF3F7D4E,
        'Défavorable' => 0xFFC62828,
        'Données insuffisantes' => 0xFF546E7A,
        _ => 0xFFEF6C00, // Favorable sous réserve
      };

  static int _levelColor(Level l) => switch (l) {
        Level.ok => 0xFF3F7D4E,
        Level.info => 0xFF546E7A,
        Level.warn => 0xFFEF6C00,
        Level.risk => 0xFFC62828,
      };

  /// Images des graphiques, remplies par ResultPage avant l'export.
  static List<Uint8List> charts = [];
  static final Map<String, Uint8List> photos = {};

  static Future<pw.Page> _cover(Parcel p, String goal, Report r, DateTime now) async {
    pw.ImageProvider? logo;
    try {
      logo = pw.MemoryImage((await rootBundle.load('assets/logo.png')).buffer.asUint8List());
    } catch (_) {}
    final photo = photos[p.label];
    final green = PdfColor.fromInt(0xFF3F7D4E);
    final grey = PdfColor.fromInt(0xFF666666);
    pw.Widget t(String s, double size, {PdfColor? color, bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Text(_s(s),
            style: pw.TextStyle(
                fontSize: size, color: color, fontWeight: bold ? pw.FontWeight.bold : null)));
    pw.Widget line() => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 10),
        child: pw.Divider(color: PdfColors.grey300, thickness: .7));
    return pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(30),
      build: (_) => pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Expanded(
          flex: 62,
          child: photo != null
              ? pw.ClipRect(child: pw.Image(pw.MemoryImage(photo), fit: pw.BoxFit.cover))
              : pw.Container(
                  color: PdfColors.grey200,
                  alignment: pw.Alignment.center,
                  child: t('Aucune photo fournie', 11, color: grey)),
        ),
        pw.SizedBox(width: 24),
        pw.Expanded(
          flex: 38,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            // logo : en haut à droite, plus petit
            if (logo != null)
              pw.Container(
                width: double.infinity,
                alignment: pw.Alignment.centerRight,
                margin: const pw.EdgeInsets.only(bottom: 14),
                child: pw.Image(logo, width: 70),
              ),
            t('ECOBUILD DZ', 20, color: green, bold: true),
            t(p.label.toUpperCase(), 16, color: green, bold: true),
            t(p.voie ?? 'Voie non renseignée', 11, color: green),
            if (p.refCadastrale != null) t('Réf. cadastrale : ${p.refCadastrale}', 10, color: grey),
            line(),
            t('PRÉ-ANALYSE', 12, color: grey),
            t(goal, 12, color: grey),
            t('RAPPORT DE FAISABILITÉ', 14, bold: true),
            t('${p.surface.round()} m² · Annaba', 10, color: grey),
            line(),
            t('${_date(now)} · ${reportNo(p, now, goal)}', 8.5, color: grey),
            pw.SizedBox(height: 8),
            t('Verdict : ${r.verdict}', 13,
                color: PdfColor.fromInt(_verdictColor(r.verdict)), bold: true),
          ]),
        ),
      ]),
    );
  }

  /// Remplace les symboles absents de la police (évite les carrés).
  static String _s(String t) => PdfText.clean(t);

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// Numéro de rapport traçable : date + heure + code de la parcelle.
  static String reportNo(Parcel p, DateTime d, [String goal = '']) {
    final h = '${p.label}|$goal'.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) & 0xFFFF);
    return 'EB-${d.year}${_two(d.month)}${_two(d.day)}-${_two(d.hour)}${_two(d.minute)}-'
        '${h.toRadixString(16).toUpperCase().padLeft(4, '0')}';
  }

  static String _date(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

  // -------------------------------------------------------------------- PDF
  static Future<pw.ThemeData> _theme() async {
    final regular = pw.Font.ttf(await rootBundle.load(_fontRegular));
    final bold = pw.Font.ttf(await rootBundle.load(_fontBold));
    return pw.ThemeData.withFont(base: regular, bold: bold);
  }

  static Future<Uint8List> buildPdf(Parcel p, String goalLabel, Report r,
      {List<ExtraSection> extras = const []}) async {
    final doc = pw.Document(theme: await _theme());
    final green = PdfColor.fromInt(0xFF3F7D4E);
    final grey = PdfColor.fromInt(0xFF666666);
    final vColor = PdfColor.fromInt(_verdictColor(r.verdict));
    final now = DateTime.now();

    pw.Widget h(String t, {double size = 14, PdfColor? color}) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
          child: pw.Text(_s(t),
              style: pw.TextStyle(
                  fontSize: size, fontWeight: pw.FontWeight.bold, color: color ?? green)),
        );

    pw.Widget kv(String k, String v) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.RichText(
            text: pw.TextSpan(style: const pw.TextStyle(fontSize: 10), children: [
              pw.TextSpan(text: '${_s(k)} : ', style: pw.TextStyle(color: grey)),
              pw.TextSpan(text: _s(v), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ]),
          ),
        );

    // puce dessinée (aucun glyphe spécial nécessaire)
    pw.Widget bullet(String t, {double size = 10, PdfColor? color}) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4, right: 6, left: 2),
              child: pw.Container(
                width: 3,
                height: 3,
                decoration: pw.BoxDecoration(color: color ?? PdfColors.black, shape: pw.BoxShape.circle),
              ),
            ),
            pw.Expanded(
                child: pw.Text(_s(t),
                    textAlign: pw.TextAlign.justify,
                    style: pw.TextStyle(fontSize: size, color: color))),
          ]),
        );

    pw.Widget sub(String t) => pw.Text(t,
        style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: grey));

    pw.Widget recBox(String label, String text, Level level) {
      final c = PdfColor.fromInt(_levelColor(level));
      return pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(bottom: 6),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          border: pw.Border(left: pw.BorderSide(color: c, width: 3)),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Text(_s(label),
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: c)),
          pw.SizedBox(height: 2),
          pw.Text(_s(text),
              textAlign: pw.TextAlign.justify,
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2)),
        ]),
      );
    }

    // image de graphique centrée
    pw.Widget chartImg(Uint8List b) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Center(
            child: pw.SizedBox(
              width: 380,
              child: pw.Image(pw.MemoryImage(b), fit: pw.BoxFit.contain),
            ),
          ),
        );

    /// Titre + données + 1re recommandation dans UN bloc insécable :
    /// plus de titre orphelin en bas de page.
    List<pw.Widget> sectionWidgets(int num, String title, List<(String, String)> data,
        List<Rec> recs, List<String> notes) {
      return [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          h('$num. $title', size: 15),
          sub('Données utilisées'),
          pw.SizedBox(height: 3),
          for (final d in data) kv(d.$1, d.$2),
          pw.SizedBox(height: 6),
          sub('Ce que nous recommandons'),
          pw.SizedBox(height: 3),
          if (recs.isNotEmpty) recBox(recs.first.label, recs.first.text, recs.first.level),
        ]),
        for (final x in recs.skip(1)) recBox(x.label, x.text, x.level),
        for (final n in notes) bullet(n, size: 9, color: grey),
      ];
    }

    final retenir = <String>[];
    doc.addPage(await _cover(p, goalLabel, r, now));
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
      footer: (c) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('EcoBuild DZ · ${c.pageNumber}/${c.pagesCount}',
            style: pw.TextStyle(fontSize: 8, color: grey)),
      ),
      build: (_) => [
        pw.Text('EcoBuild DZ', style: pw.TextStyle(fontSize: 11, color: grey)),
        pw.Text('Rapport de pré-analyse',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: green)),
        pw.SizedBox(height: 2),
        pw.Text(
            _s('Rapport n° ${reportNo(p, now, goalLabel)}  |  ${_date(now)} '),
            style: pw.TextStyle(fontSize: 8.5, color: grey)),
        pw.SizedBox(height: 10),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(_s(p.label),
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.Text(_s(p.voie ?? 'Voie non renseignée'), style: pw.TextStyle(color: grey)),
            pw.SizedBox(height: 6),
            kv('Surface', '${p.surface.round()} m²'),
            kv('Forme', p.forme ?? '-'),
            kv('Sol', p.sol ?? '-'),
            if (p.refCadastrale != null) kv('Réf. cadastrale', p.refCadastrale!),
            kv('Projet', goalLabel),
          ]),
        ),
        pw.SizedBox(height: 10),
        pw.Text(_s('Verdict : ${r.verdict}'),
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: vColor)),
        if (retenir.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            sub('À retenir'),
            pw.SizedBox(height: 3),
            for (final t in retenir) bullet(t, size: 9.5),
          ]),
        ],
        for (var i = 0; i < r.sections.length; i++)
          ...sectionWidgets(i + 1, r.sections[i].title, r.sections[i].data, r.sections[i].recs, const []),
        for (var j = 0; j < extras.length; j++)
          ...sectionWidgets(
              r.sections.length + 1 + j,
              extras[j].title,
              extras[j].data,
              [for (final x in extras[j].recs) Rec(x.label, x.text, x.level)],
              extras[j].notes),
        // Synthèse : titre + verdict + texte restent ensemble
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          h('${r.sections.length + extras.length + 1}. Synthèse', size: 15),
          pw.Text(_s('Verdict : ${r.verdict}'),
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: vColor)),
          pw.SizedBox(height: 3),
          pw.Text(_s(r.verdictText),
              textAlign: pw.TextAlign.justify,
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2)),
        ]),
        // titre + 1er graphique dans un bloc insécable (plus de titre orphelin)
        if (charts.isNotEmpty) ...[
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            h('Représentations graphiques', size: 15),
            chartImg(charts.first),
          ]),
          for (final b in charts.skip(1)) chartImg(b),
        ],
        pw.SizedBox(height: 14),
      ],
    ));
    return doc.save();
  }

  static Future<void> sharePdf(Parcel p, String goalLabel, Report r,
      {List<ExtraSection> extras = const []}) async {
    final bytes = await buildPdf(p, goalLabel, r, extras: extras);
    await Printing.sharePdf(bytes: bytes, filename: '${_fileName(p)}.pdf');
  }

  // ------------------------------------------------------------------- Word
  // Fichier .doc (HTML) : s'ouvre directement dans Microsoft Word, LibreOffice
  // et Google Docs, sans dépendance supplémentaire.
  static String _e(String s) => const HtmlEscape().convert(s);
  static String _hex(int c) => '#${(c & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String buildWordHtml(Parcel p, String goalLabel, Report r,
      {List<ExtraSection> extras = const []}) {
    final now = DateTime.now();
    final b = StringBuffer()
      ..writeln('<html xmlns:o="urn:schemas-microsoft-com:office:office" '
          'xmlns:w="urn:schemas-microsoft-com:office:word" xmlns="http://www.w3.org/TR/REC-html40">')
      ..writeln('<head><meta charset="utf-8"><title>EcoBuild DZ</title>')
      ..writeln('<style>'
          'body{font-family:Calibri,Arial,sans-serif;font-size:11pt;color:#222}'
          'h1{color:#3F7D4E;font-size:24pt;margin-bottom:0}'
          'h2{color:#3F7D4E;font-size:15pt;margin-top:18pt;border-bottom:1px solid #cccccc}'
          'h3{font-size:11pt;color:#666666;margin-bottom:2pt}'
          'td{padding:3pt 8pt;border:1px solid #dddddd;font-size:10pt}'
          '.k{color:#666666;width:45%}.small{font-size:9pt;color:#666666}'
          '.j,li{text-align:justify;text-justify:inter-word}'
          '</style></head><body>');
    b.writeln('<h1>Rapport de pré-analyse</h1>');
    b.writeln('<p class="small">Rapport n° ${_e(reportNo(p, now, goalLabel))} | ${_date(now)}</p>');
    b.writeln('<p><b>${_e(p.label)}</b><br>${_e(p.voie ?? 'Voie non renseignée')}</p>');
    b.writeln('<table cellspacing="0" cellpadding="0" width="100%">');
    for (final e in [
      ('Surface', '${p.surface.round()} m²'),
      ('Forme', p.forme ?? '-'),
      ('Sol', p.sol ?? '-'),
      if (p.refCadastrale != null) ('Réf. cadastrale', p.refCadastrale!),
      ('Projet', goalLabel),
    ]) {
      b.writeln('<tr><td class="k">${_e(e.$1)}</td><td><b>${_e(e.$2)}</b></td></tr>');
    }
    b.writeln('</table>');
    b.writeln('<p style="font-size:13pt;color:${_hex(_verdictColor(r.verdict))}">'
        '<b>Verdict : ${_e(r.verdict)}</b></p>');

    void section(int num, String title, List<(String, String)> data, List<Rec> recs,
        List<String> notes) {
      b.writeln('<h2>$num. ${_e(title)}</h2><h3>Données utilisées</h3>');
      b.writeln('<table cellspacing="0" cellpadding="0" width="100%">');
      for (final d in data) {
        b.writeln('<tr><td class="k">${_e(d.$1)}</td><td><b>${_e(d.$2)}</b></td></tr>');
      }
      b.writeln('</table><h3>Ce que nous recommandons</h3>');
      for (final x in recs) {
        final c = _hex(_levelColor(x.level));
        // titre et texte séparés : la ligne du titre n'est pas étirée
        b.writeln('<div style="border-left:4px solid $c;padding-left:8pt;margin:4pt 0">'
            '<p style="margin:0"><b style="color:$c">${_e(x.label)}</b></p>'
            '<p class="j" style="margin:0">${_e(x.text).replaceAll('\n', '<br>')}</p></div>');
      }
      if (notes.isNotEmpty) {
        b.writeln('<ul class="small">');
        for (final n in notes) {
          b.writeln('<li class="small">${_e(n)}</li>');
        }
        b.writeln('</ul>');
      }
    }

    for (var i = 0; i < r.sections.length; i++) {
      section(i + 1, r.sections[i].title, r.sections[i].data, r.sections[i].recs, const []);
    }
    for (var j = 0; j < extras.length; j++) {
      section(
        r.sections.length + 1 + j,
        extras[j].title,
        extras[j].data,
        [for (final x in extras[j].recs) Rec(x.label, x.text, x.level)],
        extras[j].notes,
      );
    }

    b.writeln('<h2>${r.sections.length + extras.length + 1}. Synthèse</h2>');
    b.writeln('<p style="color:${_hex(_verdictColor(r.verdict))}"><b>Verdict : ${_e(r.verdict)}</b></p>');
    b.writeln('<p class="j">${_e(r.verdictText)}</p>');

    b.writeln('<p class="small j">Analyse préliminaire à titre indicatif. Elle ne remplace ni l\'étude '
        'géotechnique, ni le certificat d\'urbanisme, ni l\'intervention d\'un architecte ou d\'un '
        'bureau d\'études.</p></body></html>');
    return b.toString();
  }

  static Future<void> shareWord(Parcel p, String goalLabel, Report r,
      {List<ExtraSection> extras = const []}) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${_fileName(p)}.doc');
    await file.writeAsBytes(utf8.encode(buildWordHtml(p, goalLabel, r, extras: extras)));
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/msword')],
      subject: 'EcoBuild DZ - ${p.label}',
    );
  }
}