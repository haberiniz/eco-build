import 'package:flutter/material.dart';

import '../theme/app_colors_screen.dart';
import 'analyse_page.dart';
import 'Chat page.dart';
import 'Setting page.dart';
import 'home_page.dart';

/// App shell shown after sign in / sign up.
/// Floating rounded nav (Home / Analyse / Chat / Settings).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const _items = [
    _NavItemData(
        icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItemData(
        icon: Icons.camera_alt_outlined,
        activeIcon: Icons.camera_alt_rounded,
        label: 'Analyse'),
    _NavItemData(
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
        label: 'Chat'),
    _NavItemData(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
        label: 'Settings'),
  ];

  void _go(int i) => setState(() => _currentIndex = i);

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppColors.cream,
      // Inner pages handle the keyboard themselves.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            HomePage(onNavigate: _go),
            const AnalysePage(),
            const ChatPage(),
            const SettingsPage(),
          ],
        ),
      ),
      // The bar slides out of the way while typing in Chat.
      bottomNavigationBar: keyboardOpen
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(
                        AppColors.sage.withValues(alpha: .38), AppColors.cream),
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.charcoal.withValues(alpha: .10),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_items.length, (i) {
                      final selected = i == _currentIndex;
                      final item = _items[i];
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: item.label,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _go(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            height: 50,
                            padding: EdgeInsets.symmetric(
                                horizontal: selected ? 18 : 14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.leaf
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  selected ? item.activeIcon : item.icon,
                                  size: 24,
                                  color: selected
                                      ? AppColors.cream
                                      : AppColors.charcoal
                                          .withValues(alpha: .6),
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                  child: selected
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.only(left: 8),
                                          child: Text(
                                            item.label,
                                            style: const TextStyle(
                                              color: AppColors.cream,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItemData(
      {required this.icon, required this.activeIcon, required this.label});
}