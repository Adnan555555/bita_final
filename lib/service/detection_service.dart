// lib/service/detection_service.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Detection Service
//  Classifies transcript: exact revelation, AI improv, or no response.
//  Fallback pool used when AI is unavailable.
// ─────────────────────────────────────────────────────────────

import '../model/model.dart';
import 'anthropic_service.dart';

class DetectionService {
  static const double _defaultThreshold = 0.65;

  final AnthropicService _ai;
  DetectionService(this._ai);

  Future<DetectionResult> detect({
    required String transcript,
    required List<Routine> routines,
    required Persona persona,
    double? confidenceThreshold,
  }) async {
    final threshold = confidenceThreshold ?? _defaultThreshold;
    final normalized = _normalize(transcript);
    final invocationKey = _normalize(persona.invocationWord);

    // ── Step 1: Invocation check ───────────────────────────────
    if (!normalized.contains(invocationKey)) {
      return DetectionResult(
        type: DetectionType.noResponse,
        transcript: transcript,
        response: '',
        routineId: '',
        confidence: 0,
        timestamp: DateTime.now(),
      );
    }

    // ── Step 2: Exact routines (sorted by priority desc) ─────
    final exactRoutines = routines
        .where((r) => r.isExact && r.triggers.isNotEmpty)
        .toList()
      ..sort((a, b) => b.priority.compareTo(a.priority));

    for (final routine in exactRoutines) {
      double best = 0;
      for (final trigger in routine.triggers) {
        final score = _similarity(_normalize(trigger), normalized);
        if (score > best) best = score;
      }
      if (best >= threshold) {
        return DetectionResult(
          type: DetectionType.exact,
          transcript: transcript,
          response: routine.response,
          routineId: routine.name,
          confidence: best,
          timestamp: DateTime.now(),
        );
      }
    }

    // ── Step 3: AI improvisation with graceful fallback ────────
    String improv;
    try {
      improv = await _ai.improvise(
        transcript: transcript,
        persona: persona,
      );
    } catch (e) {
      // Should never reach here since AnthropicService already handles
      // exceptions internally, but extra safety net just in case.
      improv = 'El cosmos guarda silencio por un instante… pero la respuesta llegará.';
    }

    return DetectionResult(
      type: DetectionType.improv,
      transcript: transcript,
      response: improv,
      routineId: 'pregunta-libre',
      confidence: 1.0,
      timestamp: DateTime.now(),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────

  String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[áàäâ]'), 'a')
      .replaceAll(RegExp(r'[éèëê]'), 'e')
      .replaceAll(RegExp(r'[íìïî]'), 'i')
      .replaceAll(RegExp(r'[óòöô]'), 'o')
      .replaceAll(RegExp(r'[úùüû]'), 'u')
      .replaceAll(RegExp(r'[ñ]'), 'n')
      .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
      .trim();

  /// Token-based similarity: full containment → 1.0, partial overlap scaled.
  double _similarity(String pattern, String text) {
    if (text.contains(pattern)) return 1.0;
    final patternTokens =
        pattern.split(' ').where((t) => t.length > 2).toSet();
    if (patternTokens.isEmpty) return 0.0;
    final textTokens = text.split(' ').toSet();
    final overlap = patternTokens.intersection(textTokens).length;
    return overlap / patternTokens.length;
  }
}
