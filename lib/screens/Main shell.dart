import 'package:flutter/material.dart';

import 'home_shell.dart'; // adjust: your existing home page (class HomePage)
import 'analyse_page.dart';
import 'Chat page.dart';
import 'Setting page.dart';

class _MainShellColors {
  static const cream = Color(0xFFF7F3E9);
  static const charcoal = Color(0xFF26332D);
  static const leaf = Color(0xFF6B8E5A);
  static const sage = Color(0xFFA8B5A2);
}

/// Use this as your app's main screen: home: const MainShell()
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.document_scanner_outlined, Icons.document_scanner_rounded, 'Analyse'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chat'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _MainShellColors.cream,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeShell(),
          AnalysePage(),
          ChatPage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _MainShellColors.charcoal,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: _MainShellColors.charcoal.withValues(alpha: .25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _index = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _index == i
                            ? _MainShellColors.leaf
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _index == i ? _items[i].$2 : _items[i].$1,
                            size: 22,
                            color: _index == i
                                ? _MainShellColors.cream
                                : _MainShellColors.sage,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _items[i].$3,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _index == i
                                  ? _MainShellColors.cream
                                  : _MainShellColors.sage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}