// lib/service/tts_service.dart
// ─────────────────────────────────────────────────────────────
//  Bita — TTS Service
//  Proper error handling, language fallback, and speaking state.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../model/model.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _speaking = false;

  bool get isSpeaking => _speaking;

  Future<void> init() async {
    try {
      // Try Spanish first, fall back to English if unavailable
      final voices = await _tts.getVoices;
      final hasSpanish = (voices as List?)?.any((v) {
            final vMap = v as Map?;
            final locale = vMap?['locale']?.toString() ?? '';
            return locale.startsWith('es');
          }) ??
          false;

      await _tts.setLanguage(hasSpanish ? 'es-ES' : 'en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.1);

      _tts.setStartHandler(() => _speaking = true);
      _tts.setCompletionHandler(() => _speaking = false);
      _tts.setErrorHandler((msg) {
        _speaking = false;
        debugPrint('[TTS] Error: $msg');
      });

      _ready = true;
    } catch (e) {
      debugPrint('[TTS] Init error: $e');
      // Mark ready anyway — speak() will silently fail rather than crash
      _ready = true;
    }
  }

  Future<void> applyPersona(Persona p) async {
    if (!_ready) await init();
    try {
      await _tts.setSpeechRate(p.speechRate);
      await _tts.setPitch(p.pitch);
    } catch (e) {
      debugPrint('[TTS] applyPersona error: $e');
    }
  }

  Future<void> speak(String text) async {
    if (!_ready) await init();
    if (text.trim().isEmpty) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('[TTS] speak error: $e');
      _speaking = false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _speaking = false;
  }

  void dispose() {
    stop();
  }
}
