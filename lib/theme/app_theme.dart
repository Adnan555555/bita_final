// lib/theme/app_theme.dart

import 'package:flutter/material.dart';

class BitaTheme {
  // ── Backgrounds ──────────────────────────────────────────────
  static const Color bg = Color(0xFF0D0D12);
  static const Color bgDeep = Color(0xFF07070D);
  static const Color bgPanel = Color(0xFF1E1830);
  static const Color bgCard = Color(0xFF1A1628);
  static const Color inputFill = Color(0xFF120E1E);

  // ── Purple Palette ───────────────────────────────────────────
  static const Color purple = Color(0xFF9040D0);
  static const Color purpleLight = Color(0xFFE0B8FF);
  static const Color purpleDim = Color(0xFF7050A0);
  static const Color purpleFaint = Color(0xFF3A2060);

  // ── Borders ──────────────────────────────────────────────────
  static const Color border = Color(0xFF3A2E50);
  static const Color borderSoft = Color(0xFF2A1E40);

  // ── Text ─────────────────────────────────────────────────────
  static const Color textPrim = Color(0xFFF0E0FF);
  static const Color textMuted = Color(0xFFB890E0);
  static const Color textDim = Color(0xFF8060A8);
  static const Color textHint = Color(0xFF6A4E90);

  // ── Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF50D070);
  static const Color warning = Color(0xFFE09040);
  static const Color forbidden = Color(0xFFD05060);

  // ── Gradients ────────────────────────────────────────────────
  static const LinearGradient primaryButton = LinearGradient(
    colors: [Color(0xFF4A1E78), Color(0xFF7030B0)],
  );

  static const RadialGradient avatarOrb = RadialGradient(
    center: Alignment(-0.3, -0.3),
    colors: [Color(0xFF3A1870), Color(0xFF0D0819)],
  );

  // ── Text Styles ───────────────────────────────────────────────
  static const TextStyle heading = TextStyle(
    fontSize: 38,
    letterSpacing: 12,
    color: purpleLight,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: 12,
    letterSpacing: 4,
    color: textMuted,
    fontStyle: FontStyle.italic,
  );

  static const TextStyle label = TextStyle(
    fontSize: 9,
    letterSpacing: 1.8,
    color: textDim,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 8,
    letterSpacing: 1.2,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 11,
    letterSpacing: 2.2,
    color: textPrim,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle responseText = TextStyle(
    fontSize: 17,
    color: purpleLight,
    fontStyle: FontStyle.italic,
    height: 1.5,
  );

  // ── Input Decoration ─────────────────────────────────────────
  static InputDecoration inputDecoration(
      {required String hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: textHint, fontSize: 12),
      filled: true,
      fillColor: inputFill,
      suffixIcon: suffix,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: purpleFaint, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: purple, width: 1.2),
      ),
    );
  }

  // ── Card Decoration ───────────────────────────────────────────
  static BoxDecoration cardDecoration({bool active = false}) {
    return BoxDecoration(
      color: active ? const Color(0xFF2A1050) : bgPanel,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: active ? purple : border,
        width: active ? 1.5 : 0.5,
      ),
    );
  }

  // ── ThemeData ────────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: purple),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgDeep,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 14,
            letterSpacing: 4,
            color: textPrim,
            fontWeight: FontWeight.w700,
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: bgPanel,
          contentTextStyle: TextStyle(color: textPrim),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: bgPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: border, width: 0.5),
          ),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: purple,
          selectionColor: Color(0x559040D0),
          selectionHandleColor: purple,
        ),
      );
}
