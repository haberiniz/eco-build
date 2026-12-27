
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';

/// Real-time stream of the connected user's Firestore document.
Stream<DocumentSnapshot<Map<String, dynamic>>>? userDocStream() {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return null;

  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots();
}

/// Profile values: Firestore first, Firebase Auth as fallback.
class ProfileData {
  ProfileData(this.user, Map<String, dynamic>? doc)
      : _doc = doc ?? const {};

  final User? user;
  final Map<String, dynamic> _doc;

  String get username {
    final v = (_doc['username'] as String?)?.trim();
    if (v != null && v.isNotEmpty) return v;

    final d = user?.displayName?.trim();
    if (d != null && d.isNotEmpty) return d;

    return '';
  }

  String get email => (_doc['email'] as String?)?.isNotEmpty == true
      ? _doc['email'] as String
      : (user?.email ?? '');

  String? get photoUrl =>
      (_doc['photoUrl'] as String?)?.isNotEmpty == true
          ? _doc['photoUrl'] as String
          : user?.photoURL;

  bool get isGoogle {
    if (_doc['provider'] == 'google') return true;

    return user?.providerData.any(
          (p) => p.providerId == 'google.com',
        ) ??
        false;
  }

  DateTime? get memberSince {
    final c = _doc['createdAt'];
    if (c is Timestamp) return c.toDate();

    return user?.metadata.creationTime;
  }
}

/// Localized date format.
String formatDate(DateTime d, AppLocalizations l10n) {
  final months = [
    l10n.monthJan,
    l10n.monthFeb,
    l10n.monthMar,
    l10n.monthApr,
    l10n.monthMay,
    l10n.monthJun,
    l10n.monthJul,
    l10n.monthAug,
    l10n.monthSep,
    l10n.monthOct,
    l10n.monthNov,
    l10n.monthDec,
  ];

  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

// =====================================================
// PROFILE PAGE
// =====================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: appBarFor(context, l10n.profile),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDocStream(),
        builder: (context, snap) {
          final p = ProfileData(user, snap.data?.data());

          final username = p.username.isNotEmpty
              ? p.username
              : l10n.defaultUsername;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // ---------- Identity ----------
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        UserAvatar(
                          name: username,
                          photoUrl: p.photoUrl,
                          size: 104,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 2,
                          child: Material(
                            color: AppColors.charcoal,
                            shape: const CircleBorder(
                              side: BorderSide(
                                color: AppColors.cream,
                                width: 3,
                              ),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _editName(context, username),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 16,
                                  color: AppColors.cream,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      username,
                      textAlign: TextAlign.center,
                      style: AppText.display,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.email,
                      style: AppText.caption.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage.withValues(alpha: .3),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            p.isGoogle
                                ? Icons.g_mobiledata_rounded
                                : Icons.mail_outline_rounded,
                            size: p.isGoogle ? 22 : 16,
                            color: AppColors.leaf,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            p.isGoogle
                                ? l10n.connectedWithGoogle
                                : l10n.emailAccount,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ---------- Account information ----------
              SectionTitle(l10n.accountInformation),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: l10n.username,
                      value: username,
                      onTap: () => _editName(context, username),
                    ),
                    _divider(),
                    _InfoRow(
                      icon: Icons.mail_outline_rounded,
                      label: l10n.email,
                      value: p.email.isEmpty ? '—' : p.email,
                    ),
                    _divider(),
                    _InfoRow(
                      icon: Icons.verified_user_outlined,
                      label: l10n.loginMethod,
                      value: p.isGoogle
                          ? 'Google'
                          : l10n.emailAndPassword,
                    ),
                    _divider(),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: l10n.memberSince,
                      value: p.memberSince == null
                          ? '—'
                          : formatDate(p.memberSince!, l10n),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () => _editName(context, username),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.leaf,
                    size: 20,
                  ),
                  label: Text(
                    l10n.editUsername,
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.sage,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        indent: 66,
        endIndent: 16,
        color: AppColors.border,
      );

  void _editName(BuildContext context, String username) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) => _EditNameSheet(initial: username),
    );
  }
}

// =====================================================
// INFORMATION ROW
// =====================================================

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 2,
      ),
      leading: IconBadge(icon: icon, size: 40),
      title: Text(
        label,
        style: AppText.caption.copyWith(fontSize: 12.5),
      ),
      subtitle: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal,
        ),
      ),
      trailing: onTap == null
          ? null
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.charcoal,
            ),
    );
  }
}

// =====================================================
// EDIT USERNAME SHEET
// =====================================================

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet({required this.initial});

  final String initial;

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _ctrl.text.trim();

    if (name.isEmpty) {
      setState(() => _error = l10n.usernameRequired);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await user.updateDisplayName(name);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'username': name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.usernameSaved),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = l10n.usernameSaveError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SafeArea(
        top: false,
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
            const SizedBox(height: 18),
            Text(
              l10n.editUsername,
              style: AppText.title,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              cursorColor: AppColors.leaf,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: l10n.username,
                errorText: _error,
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: AppColors.charcoal.withValues(alpha: .65),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(29),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(29),
                  borderSide: const BorderSide(
                    color: AppColors.leaf,
                  ),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.leaf,
                  foregroundColor: AppColors.cream,
                  disabledBackgroundColor:
                      AppColors.leaf.withValues(alpha: .6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.cream,
                        ),
                      )
                    : Text(l10n.saveChanges),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
