// lib/widget/response_bubble.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'bita_tag.dart';

class ResponseBubble extends StatelessWidget {
  final String text;
  final String routineId;
  final bool isImprov;

  const ResponseBubble({
    super.key,
    required this.text,
    required this.routineId,
    this.isImprov = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0E48),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(14),
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        border: Border.all(color: BitaTheme.purpleDim, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"$text"', style: BitaTheme.responseText),
          const SizedBox(height: 10),
          if (routineId.isNotEmpty)
            Row(
              children: [
                BitaTag(routineId, color: BitaTheme.purple),
                const SizedBox(width: 6),
                BitaTag(
                  isImprov ? 'IA LIBRE' : 'EXACTA',
                  color: isImprov
                      ? const Color(0xFFD04080)
                      : BitaTheme.purple,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
