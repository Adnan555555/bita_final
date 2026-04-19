// lib/service/anthropic_service.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Anthropic Claude Service
//  Handles AI improvisation with proper fallbacks, timeout, and offline mode.
// ─────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/model.dart';

class AnthropicService {
  static const String _apiUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-opus-4-5';
  static const String _kApiKey = 'bita_anthropic_key';

  /// Theatrical offline fallback pool — used when no API key or no connection.
  static const List<String> _offlineFallbacks = [
    'Las energías del más allá susurran en este instante… escucha con el alma.',
    'El velo entre los mundos se adelgaza. Siento tu pregunta antes de que la formules.',
    'Los astros ya habían trazado esta respuesta mucho antes de que nacieras.',
    'Hay fuerzas que mueven los hilos de lo que preguntas. Confía en lo que ya sabes.',
    'El universo conspira en silencio. La respuesta llega cuando el alma está preparada.',
    'Tus pensamientos resuenan con claridad en el plano etéreo.',
    'Lo que buscas ya existe. Solo falta que lo veas con los ojos del espíritu.',
    'El tiempo es una ilusión, pero tu pregunta es absolutamente real para mí.',
  ];

  int _fallbackIndex = 0;
  String _runtimeKey = '';

  /// Load API key from persistent storage (call once at init).
  Future<void> loadKey() async {
    const buildKey = String.fromEnvironment('ANTHROPIC_KEY', defaultValue: '');
    if (buildKey.isNotEmpty) {
      _runtimeKey = buildKey;
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      _runtimeKey = prefs.getString(_kApiKey) ?? '';
    } catch (_) {}
  }

  /// Persist API key so the user only enters it once.
  Future<void> saveKey(String key) async {
    _runtimeKey = key.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kApiKey, _runtimeKey);
    } catch (e) {
      debugPrint('[Anthropic] Could not save key: $e');
    }
  }

  bool get hasApiKey => _runtimeKey.isNotEmpty;

  String get maskedKey {
    if (_runtimeKey.length < 8) return '••••••••';
    return '${_runtimeKey.substring(0, 8)}••••••••';
  }

  Future<String> improvise({
    required String transcript,
    required Persona persona,
  }) async {
    if (!hasApiKey) {
      debugPrint('[Anthropic] No API key — using offline fallback.');
      return _nextFallback();
    }

    final maxWords = switch (persona.maxResponseLength) {
      0 => 10,
      1 => 20,
      2 => 35,
      _ => 55,
    };

    final forbiddenList = persona.forbidden.join(', ');

    final systemPrompt = '''
Eres ${persona.name}, una medium telepática actuando en un escenario.
Tono: ${persona.tone}.
NUNCA rompas el personaje. NUNCA digas estas frases: $forbiddenList.
Responde en español. Máximo $maxWords palabras.
Tu respuesta debe ser teatral, enigmática y sobrenatural.
No empieces con "${persona.name}". Solo di la respuesta hablada, sin acotaciones ni guiones.
''';

    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'x-api-key': _runtimeKey,
              'anthropic-version': '2023-06-01',
            },
            body: jsonEncode({
              'model': _model,
              'max_tokens': 150,
              'system': systemPrompt,
              'messages': [
                {'role': 'user', 'content': transcript},
              ],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['content'] as List?;
        if (content != null && content.isNotEmpty) {
          final text = (content.first as Map)['text'] as String?;
          if (text != null && text.trim().isNotEmpty) return text.trim();
        }
      } else if (response.statusCode == 401) {
        debugPrint('[Anthropic] 401 — Invalid API key.');
      } else if (response.statusCode == 429) {
        debugPrint('[Anthropic] 429 — Rate limited, using fallback.');
      } else {
        debugPrint('[Anthropic] HTTP ${response.statusCode}');
      }
    } on TimeoutException {
      debugPrint('[Anthropic] Timeout after 8s, using fallback.');
    } catch (e) {
      debugPrint('[Anthropic] Exception: $e');
    }

    return _nextFallback();
  }

  String _nextFallback() {
    final msg = _offlineFallbacks[_fallbackIndex % _offlineFallbacks.length];
    _fallbackIndex++;
    return msg;
  }
}
