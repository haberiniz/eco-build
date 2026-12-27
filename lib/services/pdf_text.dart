// lib/services/pdf_text.dart
// Correctif « symboles » du PDF + accord des pluriels français.
// Utiliser PdfText.clean() sur TOUT texte envoyé à pw.Text / pw.RichText.

class PdfText {
  /// Remplace les caractères invisibles ou absents des polices PDF
  /// (espaces fines, insécables étroites, tirets exotiques...) par des
  /// équivalents que NotoSans/Roboto savent dessiner.
  static String clean(String s) {
    const map = <int, String>{
      0x202F: '\u00A0', // espace insécable fine  -> insécable normale
      0x2009: ' ',      // espace fine
      0x200A: ' ',      // espace très fine
      0x2007: '\u00A0', // espace tabulaire
      0x2008: ' ',
      0x2002: ' ',
      0x2003: ' ',
      0x2005: ' ',
      0x2006: ' ',
      0x200B: '',       // zero-width space
      0x200C: '',
      0x200D: '',
      0x2060: '',       // word joiner
      0xFEFF: '',       // BOM
      0x00AD: '',       // trait d'union conditionnel
      0x2011: '-',      // tiret insécable
      0x2012: '-',
      0x2013: '–',
      0x2212: '-',      // signe moins
      0x2264: '<=',     // ≤
      0x2265: '>=',     // ≥
      0x2192: '->',     // →
      0x2248: '~',      // ≈ (cause des carrés vides dans le PDF)
      0x2014: '-',      // —
      0x2026: '...',    // …
      0x2022: '-',      // •
      0x00D7: 'x',      // ×
      0x2019: "'",
      0x2018: "'",
    };
    final b = StringBuffer();
    for (final r in s.runes) {
      b.write(map[r] ?? String.fromCharCode(r));
    }
    return b.toString();
  }

  /// Nombre + unité : « 756 m² » avec espace insécable simple (U+00A0).
  static String number(num v, String unit, {int dec = 0}) =>
      '${v.toStringAsFixed(dec).replaceAll('.', ',')}\u00A0$unit';

  // ---------------------------------------------------------- pluriels
  static const _irregular = <String, String>{
    'niveau': 'niveaux',
    'façade libre': 'façades libres',
    'point de vigilance': 'points de vigilance',
  };

  /// plural(0,'contrainte') -> "0 contrainte"; plural(2,'niveau') -> "2 niveaux"
  /// (en français 0 et 1 restent au singulier).
  static String plural(num n, String noun) {
    final many = n >= 2;
    final w = many ? (_irregular[noun] ?? _pl(noun)) : noun;
    return '${n % 1 == 0 ? n.toInt() : n.toString().replaceAll('.', ',')}\u00A0$w';
  }

  static String _pl(String w) {
    if (w.endsWith('au') || w.endsWith('eau')) return '${w}x';
    if (w.endsWith('s') || w.endsWith('x')) return w;
    if (w.endsWith('al')) return '${w.substring(0, w.length - 2)}aux';
    return '${w}s';
  }
}

// ---------------------------------------------------------------------
// POLICES : ne jamais utiliser la police par défaut (Helvetica) : elle
// n'a pas ², ·, «», °, –, •. Embarquer NotoSans (ou Roboto) :
//
// pubspec.yaml  ->  assets: [assets/fonts/NotoSans-Regular.ttf,
//                            assets/fonts/NotoSans-Bold.ttf]
//
//   final reg  = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
//   final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
//   final doc = pw.Document(theme: pw.ThemeData.withFont(
//       base: reg, bold: bold, fontFallback: [reg]));
//
// Et dans chaque pw.Text :  pw.Text(PdfText.clean(texte))