// lib/widget/bita_divider.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BitaDivider extends StatelessWidget {
  const BitaDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            BitaTheme.purpleFaint,
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
