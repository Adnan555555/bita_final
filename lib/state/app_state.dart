// lib/state/app_state.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Central App State (Provider)
//  Single source of truth for routines, persona, session, logs.
// ─────────────────────────────────────────────────────────────

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../model/model.dart';
import '../service/anthropic_service.dart';
import '../service/detection_service.dart';
import '../service/storage_service.dart';
import '../service/tts_service.dart';

const _uuid = Uuid();

enum AppStatus { idle, loading, listening, processing, responding, error }

class AppState extends ChangeNotifier {
  // ── Services ────────────────────────────────────────────────
  final StorageService _storage = StorageService();
  final AnthropicService _ai = AnthropicService();
  late final DetectionService _detector;
  final TtsService tts = TtsService();

  // ── State ────────────────────────────────────────────────────
  AppStatus status = AppStatus.idle;
  bool isLoaded = false;
  String? errorMessage;

  List<Routine> routines = [];
  Persona persona = const Persona();
  List<LogEntry> logs = [];
  double confidenceThreshold = 0.65;

  // Performance session
  bool isLive = false;
  String transcript = '';
  DetectionResult? lastDetection;
  Duration sessionTime = Duration.zero;
  int _errorCount = 0;
  int _exactCount = 0;
  int _improvCount = 0;
  Timer? _sessionTimer;

  int get errorCount => _errorCount;
  int get exactCount => _exactCount;
  int get improvCount => _improvCount;
  double get confidence =>
      logs.isEmpty ? 0 : logs.where((l) => l.success).length / logs.length;

  bool get hasApiKey => _ai.hasApiKey;
  String get maskedApiKey => _ai.maskedKey;

  // ── Init ─────────────────────────────────────────────────────
  Future<void> init() async {
    _detector = DetectionService(_ai);

    status = AppStatus.loading;
    notifyListeners();

    try {
      await _ai.loadKey();
      routines = await _storage.loadRoutines();
      persona = await _storage.loadPersona();
      logs = await _storage.loadLogs();
      confidenceThreshold = await _storage.loadThreshold();
      await tts.init();
      await tts.applyPersona(persona);
    } catch (e) {
      debugPrint('[AppState] Init error: $e');
      errorMessage = 'Error al iniciar la aplicación.';
    }

    isLoaded = true;
    status = AppStatus.idle;
    notifyListeners();
  }

  // ── API Key ──────────────────────────────────────────────────
  Future<void> saveApiKey(String key) async {
    await _ai.saveKey(key);
    notifyListeners();
  }

  // ── Confidence Threshold ─────────────────────────────────────
  Future<void> setConfidenceThreshold(double value) async {
    confidenceThreshold = value;
    await _storage.saveThreshold(value);
    notifyListeners();
  }

  // ── Routines CRUD ────────────────────────────────────────────
  void addRoutine(Routine r) {
    routines = [...routines, r];
    _saveRoutines();
  }

  void updateRoutine(Routine updated) {
    routines = routines.map((r) => r.id == updated.id ? updated : r).toList();
    _saveRoutines();
  }

  void deleteRoutine(String id) {
    routines = routines.where((r) => r.id != id).toList();
    _saveRoutines();
  }

  void reorderRoutines(int oldIndex, int newIndex) {
    final list = [...routines];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
    routines = list;
    _saveRoutines();
  }

  /// Export routines as JSON string for sharing / backup.
  Future<String> exportRoutinesJson() =>
      _storage.exportRoutines(routines);

  /// Import routines from a JSON string. Returns true on success.
  Future<bool> importRoutinesJson(String json) async {
    final imported = _storage.importRoutines(json);
    if (imported == null) return false;
    routines = imported;
    await _saveRoutines();
    return true;
  }

  Future<void> _saveRoutines() async {
    await _storage.saveRoutines(routines);
    notifyListeners();
  }

  // ── Persona ──────────────────────────────────────────────────
  Future<void> updatePersona(Persona updated) async {
    persona = updated;
    await _storage.savePersona(persona);
    await tts.applyPersona(persona);
    notifyListeners();
  }

  // ── Detection Pipeline ───────────────────────────────────────
  Future<void> onTranscript(String text) async {
    if (text.trim().isEmpty) return;
    transcript = text;
    status = AppStatus.processing;
    notifyListeners();

    DetectionResult result;
    try {
      result = await _detector.detect(
        transcript: text,
        routines: routines,
        persona: persona,
        confidenceThreshold: confidenceThreshold,
      );
    } catch (e) {
      debugPrint('[AppState] Detection error: $e');
      status = AppStatus.idle;
      notifyListeners();
      return;
    }

    lastDetection = result;

    if (result.type != DetectionType.noResponse) {
      status = AppStatus.responding;
      notifyListeners();

      try {
        await tts.speak(result.response);
      } catch (e) {
        debugPrint('[AppState] TTS speak error: $e');
      }

      if (result.type == DetectionType.exact) {
        _exactCount++;
      } else if (result.type == DetectionType.improv) {
        _improvCount++;
      }

      final entry = LogEntry(
        id: _uuid.v4(),
        routineId: result.routineId,
        phrase: '"$text"',
        result: result.response,
        success: result.confidence >= confidenceThreshold,
        type: result.type,
        timestamp: result.timestamp,
      );
      logs = [entry, ...logs];
      if (!entry.success) _errorCount++;
      await _storage.appendLog(entry);
    }

    status = AppStatus.idle;
    notifyListeners();
  }

  // ── Session ──────────────────────────────────────────────────
  void startSession() {
    isLive = true;
    _errorCount = 0;
    _exactCount = 0;
    _improvCount = 0;
    sessionTime = Duration.zero;
    lastDetection = null;
    transcript = '';
    status = AppStatus.idle;
    _startSessionTimer();
    notifyListeners();
  }

  void endSession() {
    isLive = false;
    _sessionTimer?.cancel();
    _sessionTimer = null;
    tts.stop();
    status = AppStatus.idle;
    notifyListeners();
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      sessionTime += const Duration(seconds: 1);
      notifyListeners();
    });
  }

  Future<void> clearLogs() async {
    logs = [];
    _errorCount = 0;
    await _storage.clearLogs();
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    tts.dispose();
    super.dispose();
  }
}
