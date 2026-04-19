// lib/widget/stat_block.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatBlock extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const StatBlock(
    this.value,
    this.label, {
    super.key,
    this.color = BitaTheme.purpleLight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            letterSpacing: 1.5,
            color: BitaTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
