// lib/widget/bita_input.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BitaInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final Widget? suffix;

  const BitaInput({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 13, color: BitaTheme.textPrim),
      decoration: BitaTheme.inputDecoration(hint: hint, suffix: suffix),
    );
  }
}
