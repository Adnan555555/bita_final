// lib/widget/bita_tag.dart

import 'package:flutter/material.dart';

class BitaTag extends StatelessWidget {
  final String label;
  final Color color;

  const BitaTag(this.label, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 8,
          letterSpacing: 1,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
