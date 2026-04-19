// lib/screens/home_screen.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Home Screen
//  Dashboard with quick actions, session stats, and API key status.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widget/bita_avatar.dart';
import '../widget/bita_button.dart';
import '../widget/bita_divider.dart';
import '../widget/stat_block.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<AppState>(
      builder: (context, state, _) => Scaffold(
        backgroundColor: BitaTheme.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                const BitaAvatar(size: 120),
                const SizedBox(height: 22),
                Text(state.persona.name.toUpperCase(),
                    style: BitaTheme.heading),
                const SizedBox(height: 7),
                Text(state.persona.tone, style: BitaTheme.subheading),
                const SizedBox(height: 24),

                // API key warning banner
                if (!state.hasApiKey)
                  GestureDetector(
                    onTap: () => _showApiKeyDialog(context, state),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: BitaTheme.warning.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: BitaTheme.warning.withOpacity(0.5),
                            width: 0.8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: BitaTheme.warning, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l.warningNoApiKey,
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: BitaTheme.warning,
                                  letterSpacing: 0.5),
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: BitaTheme.warning, size: 16),
                        ],
                      ),
                    ),
                  ),
                if (!state.hasApiKey) const SizedBox(height: 16),

                const Spacer(flex: 2),

                // Start / End Show
                BitaButton(
                  state.isLive ? l.btnEndShow : l.btnStartShow,
                  onTap: () {
                    if (state.isLive) {
                      state.endSession();
                    } else {
                      state.startSession();
                    }
                  },
                ),
                const SizedBox(height: 10),

                if (state.hasApiKey)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.vpn_key,
                            size: 10, color: BitaTheme.success),
                        const SizedBox(width: 5),
                        Text(
                          'API: ${state.maskedApiKey}',
                          style: const TextStyle(
                              fontSize: 9,
                              color: BitaTheme.success,
                              letterSpacing: 1),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showApiKeyDialog(context, state),
                          child: const Text(
                            'CAMBIAR',
                            style: TextStyle(
                                fontSize: 9,
                                color: BitaTheme.textDim,
                                letterSpacing: 1,
                                decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
                const BitaDivider(),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatBlock('${state.routines.length}', l.labelRoutines),
                    Container(
                        width: 0.5,
                        height: 40,
                        color: BitaTheme.purpleFaint),
                    StatBlock('${state.exactCount + state.improvCount}',
                        l.labelActivations),
                    Container(
                        width: 0.5,
                        height: 40,
                        color: BitaTheme.purpleFaint),
                    StatBlock(
                      '${state.errorCount}',
                      l.labelErrors,
                      color: state.errorCount > 0
                          ? BitaTheme.warning
                          : BitaTheme.success,
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showApiKeyDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BitaTheme.bgPanel,
        title: const Text(
          'CLAVE API ANTHROPIC',
          style: TextStyle(
              fontSize: 13,
              letterSpacing: 2.5,
              color: BitaTheme.textPrim,
              fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'La clave se guarda localmente. Sin ella, Bita usa respuestas predefinidas para improvisación.',
              style: TextStyle(
                  fontSize: 11,
                  color: BitaTheme.textMuted,
                  height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              style: const TextStyle(
                  fontSize: 12, color: BitaTheme.textPrim),
              decoration: BitaTheme.inputDecoration(
                  hint: 'sk-ant-api03-...'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR',
                style: TextStyle(color: BitaTheme.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              final key = ctrl.text.trim();
              if (key.isNotEmpty) {
                await state.saveApiKey(key);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('GUARDAR',
                style: TextStyle(
                    color: BitaTheme.purpleLight,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
