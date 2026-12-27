
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eco_build/screens/pricing_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../generated/l10n/app_localizations.dart';
import '../providers/locale_provider.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';
import 'profile_page.dart';
import 'settings_extra_pages.dart';
import 'sign_in_screen.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;

  void _push(Widget page) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => page),
      );

  // ---------------------------------------------------------
  // Language selection
  // ---------------------------------------------------------

  void _pickLanguage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return Consumer<LocaleProvider>(
          builder: (context, localeProvider, child) {
            final l10n = AppLocalizations.of(context)!;
            final currentLanguage = localeProvider.languageCode;

            final languages = [
              {
                'code': 'fr',
                'name': 'Français',
                'flag': '🇫🇷',
              },
              {
                'code': 'en',
                'name': 'English',
                'flag': '🇬🇧',
              },
              {
                'code': 'ar',
                'name': 'العربية',
                'flag': '🇩🇿',
              },
            ];

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.sage,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      l10n.chooseLanguage,
                      style: AppText.title,
                    ),

                    const SizedBox(height: 10),

                    for (final language in languages)
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),

                        leading: Text(
                          language['flag']!,
                          style: const TextStyle(fontSize: 24),
                        ),

                        title: Text(
                          language['name']!,
                          style: TextStyle(
                            color: AppColors.charcoal,
                            fontWeight:
                                language['code'] == currentLanguage
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                          ),
                        ),

                        trailing:
                            language['code'] == currentLanguage
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.leaf,
                                  )
                                : null,

                        onTap: () async {
                          await localeProvider.changeLanguage(
                            language['code']!,
                          );

                          if (sheetContext.mounted) {
                            Navigator.pop(sheetContext);
                          }
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------
  // Logout
  // ---------------------------------------------------------

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),

        title: Text(
          l10n.logoutTitle,
          style: AppText.title,
        ),

        content: Text(
          l10n.logoutMessage,
          style: AppText.caption.copyWith(fontSize: 14),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.charcoal,
              foregroundColor: AppColors.cream,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // User is not connected with Google.
    }

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const SignInScreen(),
      ),
      (route) => false,
    );
  }

  // ---------------------------------------------------------
  // Main page
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          l10n.settings,
          style: AppText.title,
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [

          // ---------- Profile summary ----------

          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: userDocStream(),
            builder: (context, snap) {
              final p = ProfileData(user, snap.data?.data());

              return AppCard(
                onTap: () => _push(const ProfilePage()),
                padding: const EdgeInsets.all(16),

                child: Row(
                  children: [
                    UserAvatar(
                      name: p.username,
                      photoUrl: p.photoUrl,
                      size: 62,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.section.copyWith(
                              fontSize: 18,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            p.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.charcoal,
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // ---------- Preferences ----------

          SectionTitle(l10n.preferences),

          _Group(
            children: [
              _Tile(
                icon: Icons.language_rounded,
                title: l10n.language,
                value: localeProvider.languageName,
                onTap: _pickLanguage,
              ),

              _Tile(
                icon: Icons.notifications_none_rounded,
                title: l10n.notifications,
                trailing: Switch(
                  value: _notifications,
                  activeThumbColor: AppColors.cream,
                  activeTrackColor: AppColors.leaf,
                  inactiveThumbColor: AppColors.cream,
                  inactiveTrackColor: AppColors.sage,
                  onChanged: (v) {
                    setState(() => _notifications = v);
                  },
                ),
                onTap: () => _push(const NotificationsPage()),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ---------- Subscription ----------

          SectionTitle(l10n.subscription),

          _Group(
            children: [
              _Tile(
                icon: Icons.workspace_premium_rounded,
                title: l10n.goPremium,
                value: l10n.viewPricing,
                onTap: () => _push(const PricingPage()),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ---------- Support ----------

          SectionTitle(l10n.support),

          _Group(
            children: [
              _Tile(
                icon: Icons.help_outline_rounded,
                title: l10n.helpSupport,
                onTap: () => _push(const HelpSupportPage()),
              ),

              _Tile(
                icon: Icons.info_outline_rounded,
                title: l10n.aboutEcoBuild,
                onTap: () => _push(const AboutPage()),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ---------- Logout ----------

          _Group(
            children: [
              _Tile(
                icon: Icons.logout_rounded,
                title: l10n.logout,
                onTap: _confirmLogout,
                showChevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// Group
// ===========================================================

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,

      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],

            if (i != children.length - 1)
              Divider(
                height: 1,
                indent: 64,
                endIndent: 16,
                color: AppColors.border,
              ),
          ],
        ],
      ),
    );
  }
}

// ===========================================================
// Settings Tile
// ===========================================================

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 3,
      ),

      leading: IconBadge(
        icon: icon,
        size: 40,
      ),

      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.charcoal,
          fontWeight: FontWeight.w700,
          fontSize: 15.5,
        ),
      ),

      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),

              if (showChevron)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.charcoal,
                ),
            ],
          ),
    );
  }
}
