// lib/widget/waveform_widget.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WaveformWidget extends StatelessWidget {
  final bool active;
  final AnimationController controller;

  const WaveformWidget({
    super.key,
    required this.active,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    const heights = [5.0, 10.0, 18.0, 28.0, 18.0, 10.0, 5.0];
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(heights.length, (i) {
          final h = active
              ? heights[i] * (0.55 + 0.45 * controller.value)
              : 4.0;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              width: 3,
              height: h,
              decoration: BoxDecoration(
                color: BitaTheme.purple.withOpacity(active ? 0.9 : 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}
