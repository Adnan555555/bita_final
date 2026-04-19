// lib/screens/rehearsal_screen.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Rehearsal Screen
//  Single-shot voice test, activation history, confidence meter,
//  export/import routines, and confidence threshold slider.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../l10n/app_localizations.dart';
import '../model/model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widget/bita_button.dart';
import '../widget/log_entry_widget.dart';
import '../widget/response_bubble.dart';
import '../widget/section_label.dart';
import '../widget/stat_block.dart';

class RehearsalScreen extends StatefulWidget {
  const RehearsalScreen({super.key});

  @override
  State<RehearsalScreen> createState() => _RehearsalScreenState();
}

class _RehearsalScreenState extends State<RehearsalScreen>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _sttAvailable = false;
  bool _listening = false;
  late AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      _sttAvailable = await _speech.initialize(
        onError: (err) => debugPrint('[STT] ${err.errorMsg}'),
        onStatus: (s) {
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _listening = false);
          }
        },
      );
      if (mounted) setState(() {});
    }
  }

  Future<void> _toggleListen(AppState state) async {
    final l = AppLocalizations.of(context)!;
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    if (!_sttAvailable) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.micNotAvailable)));
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          setState(() => _listening = false);
          state.onTranscript(result.recognizedWords);
        }
      },
      localeId: 'es_ES',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> _showExportDialog(BuildContext context, AppState state) async {
    final json = await state.exportRoutinesJson();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: BitaTheme.bgPanel,
        title: const Text('EXPORTAR RUTINAS',
            style: TextStyle(
                fontSize: 13,
                letterSpacing: 2,
                color: BitaTheme.textPrim,
                fontWeight: FontWeight.w700)),
        content: SizedBox(
          height: 200,
          child: SingleChildScrollView(
            child: SelectableText(json,
                style: const TextStyle(
                    fontSize: 10, color: BitaTheme.textMuted, height: 1.4)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copiado al portapapeles')),
              );
            },
            child: const Text('COPIAR',
                style: TextStyle(color: BitaTheme.purpleLight)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CERRAR',
                style: TextStyle(color: BitaTheme.textMuted)),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: BitaTheme.bgPanel,
        title: const Text('IMPORTAR RUTINAS',
            style: TextStyle(
                fontSize: 13,
                letterSpacing: 2,
                color: BitaTheme.textPrim,
                fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pega el JSON de rutinas exportado previamente.',
              style: TextStyle(
                  fontSize: 11, color: BitaTheme.textMuted, height: 1.5),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              maxLines: 5,
              style: const TextStyle(
                  fontSize: 10, color: BitaTheme.textPrim),
              decoration:
                  BitaTheme.inputDecoration(hint: '[{"id": ...}]'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR',
                style: TextStyle(color: BitaTheme.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              final success =
                  await state.importRoutinesJson(ctrl.text.trim());
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(success
                      ? 'Rutinas importadas correctamente'
                      : 'Error al importar — JSON inválido'),
                ));
              }
            },
            child: const Text('IMPORTAR',
                style: TextStyle(
                    color: BitaTheme.purpleLight,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<AppState>(
      builder: (context, state, _) => Scaffold(
        backgroundColor: BitaTheme.bg,
        appBar: AppBar(
          title: Text(l.rehearsalTitle),
          actions: [
            // Export button
            IconButton(
              icon: const Icon(Icons.upload_outlined,
                  size: 18, color: BitaTheme.textMuted),
              tooltip: 'Exportar rutinas',
              onPressed: () => _showExportDialog(context, state),
            ),
            // Import button
            IconButton(
              icon: const Icon(Icons.download_outlined,
                  size: 18, color: BitaTheme.textMuted),
              tooltip: 'Importar rutinas',
              onPressed: () => _showImportDialog(context, state),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Stats row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BitaTheme.cardDecoration(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StatBlock('${state.exactCount}', l.labelExactas),
                  Container(
                      width: 0.5, height: 40, color: BitaTheme.purpleFaint),
                  StatBlock('${state.improvCount}', l.labelLibres,
                      color: const Color(0xFFE060A0)),
                  Container(
                      width: 0.5, height: 40, color: BitaTheme.purpleFaint),
                  StatBlock('${state.errorCount}', l.labelErrors,
                      color: BitaTheme.warning),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Confidence meter
            SectionLabel(l.labelGlobalConfidence),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: state.confidence,
                backgroundColor: BitaTheme.bgDeep,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(BitaTheme.purple),
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'UMBRAL: ${(state.confidenceThreshold * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      fontSize: 9,
                      color: BitaTheme.textDim,
                      letterSpacing: 1),
                ),
                Text(
                  '${(state.confidence * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      fontSize: 10,
                      color: BitaTheme.textMuted,
                      letterSpacing: 1),
                ),
              ],
            ),

            // Confidence threshold slider
            Slider(
              value: state.confidenceThreshold,
              min: 0.4,
              max: 0.95,
              divisions: 11,
              activeColor: BitaTheme.purple,
              inactiveColor: BitaTheme.purpleFaint,
              onChanged: (v) => state.setConfidenceThreshold(v),
            ),

            const SizedBox(height: 8),

            // Voice test button
            GestureDetector(
              onTap: () => _toggleListen(state),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: _listening
                      ? const LinearGradient(colors: [
                          Color(0xFF7A30A8),
                          Color(0xFFB050E0)
                        ])
                      : BitaTheme.primaryButton,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _listening
                          ? Icons.stop_circle_outlined
                          : Icons.mic,
                      color: BitaTheme.purpleLight,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _listening ? l.btnListening : l.btnTestVoice,
                      style: BitaTheme.buttonText,
                    ),
                  ],
                ),
              ),
            ),

            // Transcript
            if (state.transcript.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BitaTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(l.labelTranscript),
                    Text(
                      '"${state.transcript}"',
                      style: const TextStyle(
                          fontSize: 13,
                          color: BitaTheme.textMuted,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ],

            // Response bubble
            if (state.lastDetection != null &&
                state.lastDetection!.type != DetectionType.noResponse) ...[
              const SizedBox(height: 14),
              ResponseBubble(
                text: state.lastDetection!.response,
                routineId: state.lastDetection!.routineId,
                isImprov:
                    state.lastDetection!.type == DetectionType.improv,
              ),
            ],

            const SizedBox(height: 22),

            // History
            Text(
              l.labelActivationHistory,
              style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 2,
                  color: BitaTheme.textMuted),
            ),
            const SizedBox(height: 10),
            if (state.logs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    l.noActivationsYet,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12, color: BitaTheme.textDim),
                  ),
                ),
              )
            else ...[
              ...state.logs.take(20).map((e) => LogEntryWidget(entry: e)),
              if (state.logs.length > 5)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: BitaButton(l.btnClearHistory,
                      ghost: true, onTap: () => state.clearLogs()),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
