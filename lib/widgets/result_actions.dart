import 'package:flutter/material.dart';

import '../screens/store_page.dart';
import '../services/eco_rules.dart';
import '../services/parcel_repo.dart';
import '../services/recommendation_store.dart';
import '../services/report_engine.dart';
import '../services/report_export.dart';
import '../theme/app_colors_screen.dart';

// ------------------------------------------------------------------ télécharger
/// Icône « télécharger » de la barre du haut : choix PDF ou Word.
/// Le fichier contient uniquement les recommandations affichées à l'écran.
Future<void> showExportSheet(
  BuildContext context, {
  required Parcel parcel,
  required String goalLabel,
  required Report report,
  required Future<List<ExtraSection>> extras,
}) async {
  Widget tile(BuildContext ctx, IconData icon, String label, String kind) => ListTile(
        onTap: () => Navigator.pop(ctx, kind),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: AppColors.sageSoft, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.leaf),
        ),
        title: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.charcoal)),
      );

  final kind = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Télécharger les recommandations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.charcoal)),
            const SizedBox(height: 8),
            tile(ctx, Icons.picture_as_pdf_outlined, 'Télécharger en PDF', 'pdf'),
            tile(ctx, Icons.description_outlined, 'Télécharger en Word', 'word'),
          ],
        ),
      ),
    ),
  );
  if (kind == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(const SnackBar(
      content: Text('Préparation du fichier…'), duration: Duration(seconds: 2)));
  try {
  final ex = await extras;
if (kind == 'pdf') {
  await ReportExport.sharePdf(parcel, goalLabel, report, extras: ex);
} else {
  await ReportExport.shareWord(parcel, goalLabel, report, extras: ex);
}
} catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Export impossible : $e')));
  }
}

// ---------------------------------------------------------------- promo Store
/// Matériaux de notre Store qui correspondent au projet, avec accès au Store.
class StorePromoCard extends StatelessWidget {
  const StorePromoCard({super.key, required this.ids});
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    const shown = 4;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sageSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.sage),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [
          Icon(Icons.storefront_outlined, color: AppColors.leaf),
          SizedBox(width: 8),
          Expanded(
            child: Text('Des matériaux de notre Store pour votre projet',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.charcoal)),
          ),
        ]),
        const SizedBox(height: 10),
        for (final id in ids.take(shown))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('• ${EcoRules.material(id)?['name_fr'] ?? id}',
                style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.charcoal)),
          ),
        if (ids.length > shown)
          Text('et ${ids.length - shown} autre(s)',
              style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => StorePage(recommendedIds: ids)),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.cream),
            label: const Text('Voir dans le Store',
                style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.leaf,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ------------------------------------------------------------------ enregistrer
/// Bouton « Enregistrer les recommandations » : sauvegarde dans Firebase,
/// la recommandation apparaît ensuite sur l'accueil.
class SaveRecoBar extends StatefulWidget {
  const SaveRecoBar({
    super.key,
    required this.parcel,
    required this.goalKey,
    required this.goalLabel,
    required this.verdict,
    required this.photo,
    required this.photoProvided,
  });
  final Parcel parcel;
  final String goalKey, goalLabel, verdict;
  final Map<String, dynamic> photo;
  final bool photoProvided;

  @override
  State<SaveRecoBar> createState() => _SaveRecoBarState();
}

class _SaveRecoBarState extends State<SaveRecoBar> {
  bool _saving = false, _saved = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    // Hors ligne, Firestore met l'écriture en file d'attente : on n'attend pas plus de 6 s.
    var ok = false;
    try {
      await RecoStore.save(
        p: widget.parcel,
        goalKey: widget.goalKey,
        goalLabel: widget.goalLabel,
        verdict: widget.verdict,
        photo: widget.photo,
        photoProvided: widget.photoProvided,
      ).timeout(const Duration(seconds: 6), onTimeout: () => true);
      ok = true;
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = ok;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? 'Recommandation enregistrée. Retrouvez-la sur l’accueil.'
          : 'Enregistrement impossible. Vérifiez votre connexion et votre compte.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: (_saving || _saved) ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cream))
              : Icon(_saved ? Icons.check_circle_outline : Icons.bookmark_add_outlined,
                  color: AppColors.cream),
          label: Text(_saved ? 'Recommandation enregistrée' : 'Enregistrer les recommandations',
              style: const TextStyle(color: AppColors.cream, fontWeight: FontWeight.w700, fontSize: 15)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.leaf,
            disabledBackgroundColor: AppColors.leaf.withValues(alpha: .65),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          ),
        ),
      ),
    );
  }
}