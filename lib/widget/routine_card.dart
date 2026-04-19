// lib/widget/routine_card.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'bita_tag.dart';

class RoutineCard extends StatelessWidget {
  final String id;
  final String response;
  final bool isExact;
  final bool active;
  final VoidCallback? onTap;

  const RoutineCard({
    super.key,
    required this.id,
    required this.response,
    this.isExact = true,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF2A1050)
              : const Color(0xFF180A30).withOpacity(0.6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? BitaTheme.purple : BitaTheme.purpleFaint,
            width: active ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? BitaTheme.purple
                    : BitaTheme.purpleDim.withOpacity(0.5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    id,
                    style: const TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.8,
                      color: BitaTheme.textPrim,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isExact ? '→ $response' : '→ improvisación IA',
                    style: const TextStyle(
                        fontSize: 11, color: BitaTheme.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            BitaTag(
              isExact ? 'EXACTA' : 'LIBRE',
              color: isExact
                  ? BitaTheme.purple
                  : const Color(0xFFD04080),
            ),
          ],
        ),
      ),
    );
  }
}
