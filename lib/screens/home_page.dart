
import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../services/recommendation_store.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';
import 'result_page.dart';
import 'store_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onNavigate});

  /// Change l'onglet de navigation inférieur
  /// (1 = Analyse, 2 = Chat, 3 = Paramètres).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<List<SavedReco>>(
      stream: RecoStore.stream(),
      builder: (context, snap) {
        final loading = snap.connectionState == ConnectionState.waiting &&
            !snap.hasData;
        final recos = snap.data ?? const <SavedReco>[];

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            // ---------- Top bar: logo + Store ----------
            Row(
              children: [
                Image.asset(
                  'assets/Eco-Build Logo.png',
                  height: 38,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.eco_outlined,
                    color: AppColors.leaf,
                    size: 28,
                  ),
                ),
                const Spacer(),
                Material(
                  color: AppColors.sageSoft,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.sage),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StorePage(),
                      ),
                    ),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.storefront_outlined,
                        color: AppColors.leaf,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // ---------- Welcome message ----------
            Text(
              l10n.welcomeHome,
              style: AppText.display,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeSubtitle,
              style: AppText.caption,
            ),

            const SizedBox(height: 22),

            // ---------- Main card ----------
            Entrance(
              child: _HeroCard(
                onStart: () => onNavigate(1),
              ),
            ),

            const SizedBox(height: 28),

            // ---------- Default sections / recommendations ----------
            if (!loading)
              if (recos.isEmpty)
                ..._defaultSections(l10n)
              else
                ..._recoSections(context, recos, l10n),
          ],
        );
      },
    );
  }

  // ===========================================================
  // Default sections
  // ===========================================================

  List<Widget> _defaultSections(AppLocalizations l10n) {
    final tips = <(IconData, String, String)>[
      (
        Icons.location_city_outlined,
        l10n.tipUrbanTitle,
        l10n.tipUrbanDesc,
      ),
      (
        Icons.foundation_outlined,
        l10n.tipSoilTitle,
        l10n.tipSoilDesc,
      ),
      (
        Icons.eco_outlined,
        l10n.tipArchitectureTitle,
        l10n.tipArchitectureDesc,
      ),
    ];

    return [
      SectionTitle(l10n.getStarted),

      AppCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            _StepRow(
              icon: Icons.photo_camera_outlined,
              title: l10n.takeLandPhoto,
              subtitle: l10n.photoTip,
              onTap: () => onNavigate(1),
            ),
            _divider(),
            _StepRow(
              icon: Icons.location_on_outlined,
              title: l10n.enterLocation,
              subtitle: l10n.locationTip,
              onTap: () => onNavigate(1),
            ),
            _divider(),
            _StepRow(
              icon: Icons.agriculture_outlined,
              title: l10n.chooseBuildingType,
              subtitle: l10n.buildingTypeTip,
              onTap: () => onNavigate(1),
            ),
          ],
        ),
      ),

      const SizedBox(height: 28),

      SectionTitle(l10n.goodToKnow),

      SizedBox(
        height: 172,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: tips.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final tip = tips[i];

            return SizedBox(
              width: 236,
              child: AppCard(
                color: AppColors.sageSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(
                      icon: tip.$1,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tip.$2,
                      style: AppText.section,
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        tip.$3,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  // ===========================================================
  // Recommendation sections
  // ===========================================================

  List<Widget> _recoSections(
    BuildContext context,
    List<SavedReco> recos,
    AppLocalizations l10n,
  ) =>
      [
        SectionTitle(
          l10n.myRecommendations(recos.length),
        ),
        for (final r in recos)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _RecoCard(
              reco: r,
              onOpen: () => _open(context, r),
              onDelete: () => _confirmDelete(context, r),
            ),
          ),
      ];

  Future<void> _open(BuildContext context, SavedReco r) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(
          color: AppColors.leaf,
        ),
      ),
    );

    final res = await RecoStore.rebuild(r);

    nav.pop();

    if (res == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.parcelNotFound),
        ),
      );
      return;
    }

    nav.push(
      MaterialPageRoute(
        builder: (_) => ResultPage(
          parcel: res.parcel,
          goalLabel: r.goalLabel,
          report: res.report,
          goalKey: r.goalKey,
          saved: true,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SavedReco r,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          l10n.deleteRecommendationTitle,
          style: AppText.title,
        ),
        content: Text(
          '${r.parcelLabel} · ${r.goalLabel}',
          style: AppText.caption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: AppColors.charcoal,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.delete,
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (ok == true) {
      await RecoStore.delete(r.id);
    }
  }

  Widget _divider() => Divider(
        height: 1,
        indent: 72,
        endIndent: 16,
        color: AppColors.border,
      );
}

// ===================================================================
// Recommendation card
// ===================================================================

class _RecoCard extends StatelessWidget {
  const _RecoCard({
    required this.reco,
    required this.onOpen,
    required this.onDelete,
  });

  final SavedReco reco;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  static Color _verdict(String v) => switch (v) {
        'Favorable' => AppColors.leaf,
        'Défavorable' => Colors.red.shade700,
        _ => Colors.orange.shade800,
      };

  static String _date(DateTime d) {
    String t(int n) => n.toString().padLeft(2, '0');
    return '${t(d.day)}/${t(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final vc = _verdict(reco.verdict);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.sage),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 7,
              color: vc,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: vc.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            reco.verdict.isEmpty
                                ? l10n.analysis
                                : reco.verdict,
                            style: TextStyle(
                              color: vc,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _date(reco.createdAt),
                          style: AppText.caption.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      reco.parcelLabel,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),

                    if (reco.voie.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          reco.voie,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _pill(
                          Icons.square_foot_rounded,
                          '${reco.surface.round()} m²',
                        ),
                        _pill(
                          Icons.home_work_outlined,
                          reco.goalLabel,
                        ),
                        if (reco.photoProvided)
                          _pill(
                            Icons.photo_camera_outlined,
                            l10n.withPhoto,
                          ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: onOpen,
                              icon: const Icon(
                                Icons.visibility_outlined,
                                size: 18,
                                color: AppColors.cream,
                              ),
                              label: Text(
                                l10n.viewRecommendation,
                                style: const TextStyle(
                                  color: AppColors.cream,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.leaf,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Material(
                          color: Colors.red.shade50,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onDelete,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red.shade700,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _pill(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.sage),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              i,
              size: 14,
              color: AppColors.leaf,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                t,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ),
          ],
        ),
      );
}

// ===================================================================
// Hero card
// ===================================================================

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.onStart,
  });

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.charcoal,
              Color(0xFF2F4533),
            ],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -50,
              child: _blob(
                110,
                AppColors.sage.withValues(alpha: .45),
              ),
            ),
            Positioned(
              right: 10,
              bottom: -58,
              child: _blob(
                120,
                AppColors.sage.withValues(alpha: .20),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.discoverLand,
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: AppColors.cream,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  l10n.heroDescription,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: AppColors.cream.withValues(alpha: .72),
                  ),
                ),

                const SizedBox(height: 22),

                ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cream,
                    foregroundColor: AppColors.charcoal,
                    elevation: 0,
                    minimumSize: const Size(0, 50),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.camera_alt_rounded,
                        size: 18,
                        color: AppColors.leaf,
                      ),
                      const SizedBox(width: 10),
                      Text(l10n.startAnalysis),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      );
}

// ===================================================================
// Step row
// ===================================================================

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 2,
      ),
      leading: IconBadge(
        icon: icon,
        size: 42,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          subtitle,
          style: AppText.caption,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.charcoal,
      ),
    );
  }
}
