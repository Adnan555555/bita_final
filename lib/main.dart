// lib/main.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Entry Point
//  Localization: English, Spanish, Urdu
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/persona_screen.dart';
import 'screens/performance_screen.dart';
import 'screens/rehearsal_screen.dart';
import 'screens/script_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const BitaApp(),
    ),
  );
}

class BitaApp extends StatelessWidget {
  const BitaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Bita',
        debugShowCheckedModeBanner: false,
        theme: BitaTheme.theme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('es'),
          Locale('ur'),
        ],
        localeResolutionCallback: (locale, supportedLocales) {
          if (locale == null) return const Locale('en');
          for (final supported in supportedLocales) {
            if (supported.languageCode == locale.languageCode) {
              return supported;
            }
          }
          return const Locale('en');
        },
        home: const BitaShell(),
      );
}

class BitaShell extends StatefulWidget {
  const BitaShell({super.key});

  @override
  State<BitaShell> createState() => _BitaShellState();
}

class _BitaShellState extends State<BitaShell> {
  int _tab = 0;

  static const _screens = [
    HomeScreen(),
    ScriptScreen(),
    RehearsalScreen(),
    PerformanceScreen(),
    PersonaScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final navItems = [
      _NavItem(l!.navHome, Iconsax.home, Iconsax.home_15),
      _NavItem(l.navScript, Iconsax.document_text, Iconsax.document_text5),
      _NavItem(l.navRehearsal, Iconsax.repeat, Iconsax.repeat5),
      _NavItem(l.navScene, Iconsax.microphone, Iconsax.microphone5),
      _NavItem(l.navBita, Iconsax.user, Iconsax.user5),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: _BitaNavBar(
        current: _tab,
        items: navItems,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem(this.label, this.icon, this.activeIcon);
}

class _BitaNavBar extends StatelessWidget {
  final int current;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;
  const _BitaNavBar({required this.current, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) => Container(
        height: 72,
        decoration: const BoxDecoration(
          color: BitaTheme.bgDeep,
          border: Border(top: BorderSide(color: BitaTheme.borderSoft, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = current == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? items[i].activeIcon : items[i].icon,
                        size: 20,
                        color: active ? BitaTheme.purpleLight : BitaTheme.textDim,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].label,
                        style: BitaTheme.navLabel.copyWith(
                          color: active ? BitaTheme.purpleLight : BitaTheme.textDim,
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: active ? 16 : 0,
                        height: 2,
                        decoration: BoxDecoration(
                          color: BitaTheme.purple,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      );
}
