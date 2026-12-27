
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../generated/l10n/app_localizations.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';

// =====================================================
// NOTIFICATIONS
// =====================================================

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _all = true;
  bool _results = true;
  bool _reminders = true;
  bool _tips = false;

  Widget _switch(bool value, ValueChanged<bool> onChanged) => Switch(
        value: value,
        activeThumbColor: AppColors.cream,
        activeTrackColor: AppColors.leaf,
        inactiveThumbColor: AppColors.cream,
        inactiveTrackColor: AppColors.sage,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: appBarFor(context, l10n.notifications),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _row(
              Icons.notifications_active_outlined,
              l10n.allowNotifications,
              l10n.allowNotificationsDesc,
              _switch(_all, (v) => setState(() => _all = v)),
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(l10n.notificationTypes),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _all ? 1 : .5,
            child: IgnorePointer(
              ignoring: !_all,
              child: AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    _row(
                      Icons.insights_rounded,
                      l10n.analysisResults,
                      l10n.analysisResultsDesc,
                      _switch(_results, (v) => setState(() => _results = v)),
                    ),
                    _div(),
                    _row(
                      Icons.water_drop_outlined,
                      l10n.maintenanceReminders,
                      l10n.maintenanceRemindersDesc,
                      _switch(
                        _reminders,
                        (v) => setState(() => _reminders = v),
                      ),
                    ),
                    _div(),
                    _row(
                      Icons.lightbulb_outline_rounded,
                      l10n.tipsAndNews,
                      l10n.tipsAndNewsDesc,
                      _switch(_tips, (v) => setState(() => _tips = v)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _div() =>
      Divider(height: 1, indent: 66, endIndent: 16, color: AppColors.border);

  Widget _row(IconData icon, String title, String sub, Widget trailing) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      leading: IconBadge(icon: icon, size: 40),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.charcoal,
          fontWeight: FontWeight.w700,
          fontSize: 15.5,
        ),
      ),
      subtitle: Text(
        sub,
        style: AppText.caption.copyWith(fontSize: 12.5),
      ),
      trailing: trailing,
    );
  }
}

// =====================================================
// HELP AND SUPPORT
// =====================================================

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final faq = <(String, String)>[
      (l10n.faqPhotoQuestion, l10n.faqPhotoAnswer),
      (l10n.faqLocationQuestion, l10n.faqLocationAnswer),
      (l10n.faqUsernameQuestion, l10n.faqUsernameAnswer),
      (l10n.faqLogoutQuestion, l10n.faqLogoutAnswer),
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: appBarFor(context, l10n.helpSupport),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SectionTitle(l10n.frequentlyAskedQuestions),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: Column(
                children: [
                  for (var i = 0; i < faq.length; i++) ...[
                    ExpansionTile(
                      tilePadding:
                          const EdgeInsets.symmetric(horizontal: 18),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(18, 0, 18, 16),
                      expandedAlignment: Alignment.centerLeft,
                      iconColor: AppColors.leaf,
                      collapsedIconColor: AppColors.charcoal,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      title: Text(
                        faq[i].$1,
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      children: [
                        Text(
                          faq[i].$2,
                          style: AppText.caption.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                    if (i != faq.length - 1)
                      Divider(
                        height: 1,
                        indent: 18,
                        endIndent: 18,
                        color: AppColors.border,
                      ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(l10n.needMoreHelp),
          AppCard(
            color: AppColors.sageSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(
                      icon: Icons.support_agent_rounded,
                      size: 44,
                      filled: true,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.contactOurTeam,
                        style: AppText.section,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.contactTeamDesc,
                  style: AppText.caption.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(
                          text: 'ghodbane.ikram77@gmail.com',
                        ),
                      );

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.supportEmailCopied),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('ghodbane.ikram77@gmail.com'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: AppColors.cream,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ABOUT
// =====================================================

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: appBarFor(context, l10n.aboutEcoBuild),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Center(
            child: Column(
              children: [
                const SizedBox(height: 60),
                Image.asset(
                  'assets/Eco-Build Logo.png',
                  height: 92,
                  errorBuilder: (_, __, ___) => const IconBadge(
                    icon: Icons.eco_rounded,
                    size: 84,
                    filled: true,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Eco-Build', style: AppText.display),
                const SizedBox(height: 4),
                Text('Version 1.0.0', style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(height: 40),
          AppCard(
            child: Text(
              l10n.aboutEcoBuildDescription,
              style: AppText.body.copyWith(height: 1.55),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
