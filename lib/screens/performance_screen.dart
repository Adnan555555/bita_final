// lib/screens/performance_screen.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Performance / Scene Screen
//  Continuous listening, real-time response display, session timer.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../l10n/app_localizations.dart';
import '../model/model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widget/bita_avatar.dart';
import '../widget/response_bubble.dart';
import '../widget/waveform_widget.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _sttAvailable = false;
  bool _listening = false;
  String _sttError = '';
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
    if (!status.isGranted) {
      setState(() => _sttError = 'Permiso de micrófono denegado.');
      return;
    }
    _sttAvailable = await _speech.initialize(
      onError: (err) {
        debugPrint('[STT] Error: ${err.errorMsg}');
        if (mounted) {
          setState(() {
            _listening = false;
            // Auto-restart on network errors (common with STT)
          });
          if (_listening) {
            final state = context.read<AppState>();
            Future.delayed(const Duration(milliseconds: 500),
                () => _listenOnce(state));
          }
        }
      },
      onStatus: (s) {
        if ((s == 'done' || s == 'notListening') && _listening && mounted) {
          final state = context.read<AppState>();
          Future.delayed(
              const Duration(milliseconds: 200), () => _listenOnce(state));
        }
      },
    );
    if (!_sttAvailable && mounted) {
      setState(() => _sttError = 'Reconocimiento de voz no disponible.');
    }
  }

  Future<void> _startContinuousListening(AppState state) async {
    if (!_sttAvailable) return;
    setState(() {
      _listening = true;
      _sttError = '';
    });
    await _listenOnce(state);
  }

  Future<void> _listenOnce(AppState state) async {
    if (!_listening || !mounted) return;
    try {
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            state.onTranscript(result.recognizedWords);
          }
        },
        localeId: 'es_ES',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('[STT] listenOnce error: $e');
      if (mounted && _listening) {
        await Future.delayed(const Duration(milliseconds: 500));
        _listenOnce(state);
      }
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _listening = false);
    context.read<AppState>().endSession();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  String _formatDuration(Duration d) =>
      '${d.inHours.toString().padLeft(2, '0')}:'
      '${(d.inMinutes % 60).toString().padLeft(2, '0')}:'
      '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<AppState>(
      builder: (context, state, _) => Scaffold(
        backgroundColor: BitaTheme.bg,
        appBar: AppBar(
          leading: null,
          title: Row(children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: (state.isLive ? BitaTheme.success : BitaTheme.purpleDim)
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: (state.isLive
                          ? BitaTheme.success
                          : BitaTheme.purpleDim)
                      .withOpacity(0.45),
                  width: 0.5,
                ),
              ),
              child: Text(
                state.isLive ? l.performanceLive : l.performanceWaiting,
                style: TextStyle(
                  fontSize: 9,
                  color: state.isLive
                      ? BitaTheme.success
                      : BitaTheme.purpleDim,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ]),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  _formatDuration(state.sessionTime),
                  style: const TextStyle(
                      fontSize: 11,
                      color: BitaTheme.textMuted,
                      letterSpacing: 1.5),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(),
                const BitaAvatar(size: 90),
                const SizedBox(height: 18),
                Text(
                  _listening ? l.statusListening : l.statusWaiting,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 3.5,
                    color: _listening
                        ? BitaTheme.purpleLight
                        : BitaTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                WaveformWidget(active: _listening, controller: _waveCtrl),
                const SizedBox(height: 22),

                // STT Error banner
                if (_sttError.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: BitaTheme.forbidden.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: BitaTheme.forbidden.withOpacity(0.4)),
                    ),
                    child: Text(_sttError,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 11, color: BitaTheme.forbidden)),
                  ),
                  const SizedBox(height: 12),
                ],

                // Response bubble
                if (state.lastDetection != null &&
                    state.lastDetection!.type !=
                        DetectionType.noResponse) ...[
                  ResponseBubble(
                    text: state.lastDetection!.response,
                    routineId: state.lastDetection!.routineId,
                    isImprov:
                        state.lastDetection!.type == DetectionType.improv,
                  ),
                  const SizedBox(height: 16),
                ],

                // Transcript display
                if (state.transcript.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BitaTheme.bgPanel,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: BitaTheme.borderSoft, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.labelTranscript,
                            style: const TextStyle(
                                fontSize: 9,
                                letterSpacing: 1.8,
                                color: BitaTheme.textDim)),
                        const SizedBox(height: 5),
                        Text('"${state.transcript}"',
                            style: const TextStyle(
                                fontSize: 13,
                                color: BitaTheme.textMuted,
                                fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                const Spacer(),

                // Mic button
                GestureDetector(
                  onTap: () {
                    if (_listening) {
                      _stopListening();
                    } else {
                      state.startSession();
                      _startContinuousListening(state);
                    }
                  },
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: _listening
                            ? [
                                const Color(0xFF7A30A8),
                                const Color(0xFFB050E0)
                              ]
                            : [
                                const Color(0xFF4A1880),
                                const Color(0xFF8030C0)
                              ],
                      ),
                      boxShadow: _listening
                          ? [
                              BoxShadow(
                                color: BitaTheme.purple.withOpacity(0.65),
                                blurRadius: 20,
                                spreadRadius: 5,
                              )
                            ]
                          : [],
                    ),
                    child: Icon(
                      _listening ? Icons.stop : Icons.mic,
                      color: BitaTheme.purpleLight,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
