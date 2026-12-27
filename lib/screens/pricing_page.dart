
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';
import '../generated/l10n/app_localizations.dart';

// =========================================================
// FORMAT NUMBER
// =========================================================

String _fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();

  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      b.write(' ');
    }
    b.write(s[i]);
  }

  return b.toString();
}

// =========================================================
// PRICING PAGE
// =========================================================

class PricingPage extends StatefulWidget {
  const PricingPage({super.key});

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const int _priceReport = 2000;
  static const int _pricePremium = 1000;
  static const int _priceProSeat = 3000;
  static const int _priceLicence = 60000;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openPayment(String planName, int amount, String period) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EdahabiaPaymentPage(
          planName: planName,
          amount: amount,
          period: period,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // دالة إرسال البريد الإلكتروني مع حل بديل في حال الفشل
  // ---------------------------------------------------------
  Future<void> _sendEmail(String subject, String body) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'tebibnourelhoudaa@gmail.com',
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );

    // محاولة فتح تطبيق البريد الإلكتروني
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      // في حال الفشل (مثل المحاكي بدون تطبيق بريد)، نعرض الحل البديل
      _showEmailFallbackDialog(subject, body);
    }
  }

  // ---------------------------------------------------------
  // نافذة الحل البديل: عرض الإيميل ونسخ التفاصيل تلقائياً
  // ---------------------------------------------------------
  void _showEmailFallbackDialog(String subject, String body) {
    const email = 'tebibnourelhoudaa@gmail.com';
    final fullText = 'À : $email\nObjet : $subject\n\n$body';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColors.cream,
        title: const Text(
          'Aucune application de messagerie détectée',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.charcoal),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Veuillez envoyer votre demande manuellement à :',
              style: TextStyle(fontSize: 14, color: AppColors.charcoal),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.sageSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                email,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.leaf,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '💡 Astuce : Cliquez sur "Copier" ci-dessous. Toutes les informations (destinataire, objet et message) seront copiées dans votre presse-papiers pour que vous puissiez les coller facilement dans votre application de messagerie.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // نسخ كل التفاصيل إلى الحافظة
              await Clipboard.setData(ClipboardData(text: fullText));
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Informations copiées dans le presse-papiers !',
                  ),
                ),
              );
            },
            child: const Text(
              'Copier les informations',
              style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
  // =========================================================
  // TAB 1: INDIVIDUALS
  // =========================================================

  Widget _buildB2CTab() {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        SectionTitle(l10n.pricingChoosePlan),
        const SizedBox(height: 12),

        // FREE PLAN

        AppCard(
          child: Column(
            children: [
              ListTile(
                leading: const IconBadge(
                  icon: Icons.check_circle_outline,
                  size: 44,
                  filled: false,
                ),
                title: Text(
                  l10n.pricingFreePlan,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(l10n.pricingFreeDescription),
                trailing: Text(
                  '0 DZD',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.muted,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    _FeatureRow(text: l10n.pricingBasicEstimate),
                    _FeatureRow(text: l10n.pricingLimitedMaterials),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // PREMIUM PLAN

        Container(
          decoration: BoxDecoration(
            color: AppColors.sageSoft,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.leaf,
              width: 2,
            ),
          ),
          child: AppCard(
            color: Colors.transparent,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: Icons.star_rounded,
                        size: 44,
                        filled: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pricingPremium,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppColors.charcoal,
                              ),
                            ),
                            Text(
                              l10n.pricingPremiumDescription,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_fmt(_pricePremium)} DZD\n${l10n.pricingPerMonth}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.leaf,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FeatureRow(text: l10n.pricingUnlimitedProjects),
                      _FeatureRow(text: l10n.pricingAdvancedAnalysis),
                      _FeatureRow(text: l10n.pricingProjectHistory),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _openPayment(
                        l10n.pricingPremium,
                        _pricePremium,
                        l10n.paymentMonth,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.charcoal,
                        foregroundColor: AppColors.cream,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        l10n.pricingSubscribeNow,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // DETAILED REPORT

        AppCard(
          child: Column(
            children: [
              ListTile(
                leading: const IconBadge(
                  icon: Icons.description_outlined,
                  size: 44,
                ),
                title: Text(
                  l10n.pricingDetailedReport,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(l10n.pricingOneProject),
                trailing: Text(
                  '${_fmt(_priceReport)} DZD',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => _openPayment(
                      l10n.pricingDetailedReport,
                      _priceReport,
                      l10n.paymentOneTime,
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.charcoal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.pricingBuyReport,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // TAB 2: PROFESSIONALS
  // =========================================================

  Widget _buildB2BTab() {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        SectionTitle(l10n.pricingForProfessionals),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.business_center_rounded,
                      size: 44,
                      filled: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.pricingProfessional,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            l10n.pricingArchitects,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_fmt(_priceProSeat)} DZD\n${l10n.pricingPerMonth}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.leaf,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FeatureRow(text: l10n.pricingSoilClimate),
                    _FeatureRow(text: l10n.pricingExportReports),
                    _FeatureRow(text: l10n.pricingPrioritySupport),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openPayment(
                      l10n.pricingProfessional,
                      _priceProSeat,
                      l10n.paymentMonth,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: AppColors.cream,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.pricingSubscribe,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // TAB 3: INSTITUTIONS
  // =========================================================

  Widget _buildInstitutionTab() {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        SectionTitle(l10n.pricingInstitutionLicences),
        const SizedBox(height: 12),

        AppCard(
          color: AppColors.charcoal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.apartment_rounded,
                      size: 44,
                      filled: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.pricingInstitutionLicence,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: AppColors.cream,
                            ),
                          ),
                          Text(
                            l10n.pricingLargeProjects,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.sage,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '≈ ${_fmt(_priceLicence)} DZD\n${l10n.pricingPerContractYear}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.leaf,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FeatureRow(
                      text: l10n.pricingUnlimitedData,
                      isLight: true,
                    ),
                    _FeatureRow(
                      text: l10n.pricingDedicatedApi,
                      isLight: true,
                    ),
                    _FeatureRow(
                      text: l10n.pricingAccountManager,
                      isLight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _sendEmail(
                      l10n.pricingQuoteEmailSubject,
                      l10n.pricingQuoteEmailBody,
                    ),
                    icon: const Icon(
                      Icons.mail_outline_rounded,
                      size: 20,
                    ),
                    label: Text(
                      l10n.pricingRequestQuote,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.leaf,
                      foregroundColor: AppColors.charcoal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // TAB 4: PARTNERS
  // =========================================================

  Widget _buildPartnerTab() {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        SectionTitle(l10n.pricingPartnerProgram),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.handshake_outlined,
                      size: 44,
                      filled: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.pricingPartner,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            l10n.pricingPartnerDescription,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FeatureRow(text: l10n.pricingQualifiedLeads),
                    _FeatureRow(text: l10n.pricingSponsoredAds),
                    _FeatureRow(text: l10n.pricingSponsoredLabel),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l10n.pricingSponsoredNotice,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _sendEmail(
                      l10n.pricingPartnerEmailSubject,
                      l10n.pricingPartnerEmailBody,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: AppColors.cream,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.pricingBecomePartner,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.charcoal),
        title: Text(
          l10n.pricingChoosePlan,
          style: AppText.title,
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.charcoal,
          unselectedLabelColor: AppColors.muted,
          indicatorColor: AppColors.leaf,
          tabs: [
            Tab(text: l10n.pricingChoosePlan),
            Tab(text: l10n.pricingForProfessionals),
            Tab(text: l10n.pricingInstitutionLicences),
            Tab(text: l10n.pricingPartnerProgram),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildB2CTab(),
          _buildB2BTab(),
          _buildInstitutionTab(),
          _buildPartnerTab(),
        ],
      ),
    );
  }
}

// =========================================================
// PAYMENT PAGE - DEMO ONLY
// =========================================================

class EdahabiaPaymentPage extends StatefulWidget {
  final String planName;
  final int amount;
  final String period;

  const EdahabiaPaymentPage({
    super.key,
    required this.planName,
    required this.amount,
    required this.period,
  });

  @override
  State<EdahabiaPaymentPage> createState() =>
      _EdahabiaPaymentPageState();
}

class _EdahabiaPaymentPageState
    extends State<EdahabiaPaymentPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(
    String label,
    IconData icon, {
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: AppColors.muted,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.leaf,
          width: 2,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    await Future.delayed(
      const Duration(milliseconds: 1000),
    );

    if (!mounted) return;

    setState(() => _loading = false);

    final l10n = AppLocalizations.of(context)!;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: AppColors.cream,
        title: Text(
          l10n.paymentSimulatedTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.paymentSimulatedMessage(
            _fmt(widget.amount),
            widget.planName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              l10n.paymentOk,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.cream,
          elevation: 0,
          iconTheme: const IconThemeData(
            color: AppColors.charcoal,
          ),
          title: Text(
            l10n.paymentTitle,
            style: AppText.title,
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // PAYMENT SUMMARY CARD

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.charcoal,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.credit_card_rounded,
                          color: AppColors.leaf,
                          size: 30,
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.leaf,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'EDAHABIA',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.planName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cream,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_fmt(widget.amount)} DZD',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.leaf,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.period,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.sage,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // PLAN SUMMARY

              AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.planName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.period,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_fmt(widget.amount)} DZD',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: AppColors.leaf,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // DEMO FORM
              // This form does not request or store card credentials.

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization:
                          TextCapitalization.words,
                      decoration: _dec(
                        l10n.paymentCardHolder,
                        Icons.person_outline,
                        hint: l10n.paymentCardNamePlaceholder,
                      ),
                      validator: (v) {
                        if (v == null ||
                            v.trim().length < 3) {
                          return l10n.paymentEnterCardHolder;
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.sageSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        l10n.paymentSecureNotice,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.charcoal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.charcoal,
                          foregroundColor: AppColors.cream,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.cream,
                                ),
                              )
                            : Text(
                                l10n.paymentButton(
                                  _fmt(widget.amount),
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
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

// =========================================================
// FEATURE ROW
// =========================================================

class _FeatureRow extends StatelessWidget {
  final String text;
  final bool isLight;

  const _FeatureRow({
    required this.text,
    this.isLight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            Icons.check_rounded,
            size: 20,
            color: isLight
                ? AppColors.leaf
                : AppColors.charcoal,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isLight
                    ? AppColors.cream
                    : AppColors.charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
