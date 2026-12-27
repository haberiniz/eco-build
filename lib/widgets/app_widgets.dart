import 'package:flutter/material.dart';

import '../theme/app_colors_screen.dart';

/// Rounded surface used for every grouped block in the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
    this.radius = AppRadius.card,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return Material(
      color: color ?? AppColors.surface,
      borderRadius: shape,
      child: InkWell(
        onTap: onTap,
        borderRadius: shape,
        splashColor: AppColors.sage.withValues(alpha: .25),
        highlightColor: AppColors.sage.withValues(alpha: .12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(color: AppColors.border, width: 1.1),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Soft square icon holder used in lists, fields and cards.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.filled = false,
  });

  final IconData icon;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? AppColors.leaf : AppColors.sage.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(size * .32),
      ),
      child: Icon(
        icon,
        size: size * .5,
        color: filled ? AppColors.cream : AppColors.leaf,
      ),
    );
  }
}

/// Consistent app bar for pushed pages (Profile, Help, About…).
PreferredSizeWidget appBarFor(
  BuildContext context,
  String title, {
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: AppColors.cream,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_rounded, color: AppColors.charcoal),
      onPressed: () => Navigator.maybePop(context),
    ),
    title: Text(title, style: AppText.title),
    actions: actions,
  );
}

/// One-shot fade + rise. Used once per screen on the hero, not on every block.
class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.offset = 18,
  });

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * offset), child: c),
      ),
      child: child,
    );
  }
}

/// Small bold heading above a group of content.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Row(
        children: [
          Expanded(child: Text(text, style: AppText.section)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Avatar that shows the Google photo when available, otherwise initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.size = 44,
  });

  final String name;
  final String? photoUrl;
  final double size;

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.leaf,
        border: Border.all(color: AppColors.cream, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasPhoto
          ? Image.network(
              photoUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _text(),
            )
          : _text(),
    );
  }

  Widget _text() => Text(
        _initials,
        style: TextStyle(
          color: AppColors.cream,
          fontWeight: FontWeight.w800,
          fontSize: size * .36,
        ),
      );
}