import 'package:flutter/material.dart';

import '../theme/app_colors_screen.dart';

/// بطاقة واحدة للمهندس : أرقام القطعة والشارع + ما رُصد في الصورة + الملخص.
/// الاستعمال:  EngineerBriefCard(report: report, photo: photo)
class EngineerBriefCard extends StatelessWidget {
  const EngineerBriefCard({super.key, required this.report, required this.photo});

  final Map<String, dynamic> report;
  final Map<String, dynamic> photo;

  static const _briefSections = <(String, String)>[
    ('☀️ الشمس والرياح', 'soleil_et_vent'),
    ('🏠 توزيع الغرف', 'distribution'),
    ('🪟 النوافذ والفتحات', 'ouvertures'),
    ('⚠️ نقاط انتباه', 'points_attention'),
    ('🔎 للتحقق في الموقع', 'a_verifier_sur_place'),
  ];

  List<String> _list(dynamic v) =>
      (v as List?)?.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() ??
      const [];

  @override
  Widget build(BuildContext context) {
    final brief = report['brief'] as Map<String, dynamic>?;
    final facts = _list(report['facts']);
    final photoOk = photo['photo_exploitable'] == true &&
        ((photo['confiance_globale'] as num?) ?? 0) >= 0.4;
    final desc = (photo['description'] ?? '').toString();
    final seen = _list(photo['elements_visibles']);

    final niveaux = (brief?['niveaux'] as Map?) ?? const {};
    final reco = (niveaux['recommandes'] ?? '').toString();
    final why = (niveaux['pourquoi'] ?? '').toString();
    final resume = (brief?['resume'] ?? '').toString();

    if (brief == null && facts.isEmpty && !photoOk) return const SizedBox.shrink();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.sage),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📐 ملخص للمهندس',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            if (resume.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(resume, style: const TextStyle(height: 1.5)),
            ],
            if (reco.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Text(reco,
                        style: TextStyle(
                            color: AppColors.leaf,
                            fontSize: 20,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(why,
                          style: const TextStyle(fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
            ],
            ..._section('📌 من بيانات القطعة والشارع', facts),
            if (photoOk) ...[
              ..._section('📷 ما رُصد في الصورة', [
                if (desc.isNotEmpty) desc,
                ...seen,
              ]),
            ] else if (photo['photo_exploitable'] == false && photo.length > 1)
              ..._section('📷 الصورة', const ['الصورة غير واضحة بما يكفي، لم نعتمد عليها.']),
            if (brief != null)
              for (final s in _briefSections) ..._section(s.$1, _list(brief[s.$2])),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(String title, List<String> items) {
    if (items.isEmpty) return const [];
    return [
      const SizedBox(height: 14),
      Text(title,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      for (final t in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• '),
              Expanded(
                child: Text(t, style: const TextStyle(fontSize: 13.5, height: 1.45)),
              ),
            ],
          ),
        ),
    ];
  }
}