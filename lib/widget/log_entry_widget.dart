// lib/widget/log_entry_widget.dart

import 'package:flutter/material.dart';
import '../model/model.dart';
import '../theme/app_theme.dart';

class LogEntryWidget extends StatelessWidget {
  final LogEntry entry;
  const LogEntryWidget({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final statusColor =
        entry.success ? BitaTheme.success : BitaTheme.warning;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BitaTheme.bgPanel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BitaTheme.borderSoft, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(
              entry.routineId,
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 0.8,
                color: BitaTheme.textPrim,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.14),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                    color: statusColor.withOpacity(0.4), width: 0.5),
              ),
              child: Text(
                entry.success ? 'OK' : 'BAJA CONFIANZA',
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1,
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 7),
          Text(
            entry.phrase,
            style: const TextStyle(
              fontSize: 11,
              color: BitaTheme.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '→ ${entry.result}',
            style: TextStyle(
              fontSize: 10,
              color:
                  entry.success ? BitaTheme.textMuted : BitaTheme.warning,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
