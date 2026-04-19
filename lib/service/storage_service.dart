// lib/service/storage_service.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Storage Service
//  JSON persistence via SharedPreferences with full error handling.
//  Also supports export/import of routines as JSON strings.
// ─────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/model.dart';

class StorageService {
  static const _kRoutines = 'bita_routines_v2';
  static const _kPersona = 'bita_persona_v2';
  static const _kLogs = 'bita_logs_v1';
  static const _kThreshold = 'bita_threshold_v1';

  // ── Routines ─────────────────────────────────────────────────

  Future<List<Routine>> loadRoutines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kRoutines);
      if (raw == null) return Routine.defaults;
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Routine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[Storage] routines parse error: $e');
      return Routine.defaults;
    }
  }

  Future<bool> saveRoutines(List<Routine> routines) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kRoutines,
        jsonEncode(routines.map((r) => r.toJson()).toList()),
      );
      return true;
    } catch (e) {
      debugPrint('[Storage] saveRoutines error: $e');
      return false;
    }
  }

  /// Export routines as a JSON string for sharing / backup.
  Future<String> exportRoutines(List<Routine> routines) async {
    try {
      return const JsonEncoder.withIndent('  ')
          .convert(routines.map((r) => r.toJson()).toList());
    } catch (e) {
      debugPrint('[Storage] exportRoutines error: $e');
      return '[]';
    }
  }

  /// Import routines from a JSON string. Returns parsed list or null on error.
  List<Routine>? importRoutines(String json) {
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((e) => Routine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[Storage] importRoutines parse error: $e');
      return null;
    }
  }

  // ── Persona ───────────────────────────────────────────────────

  Future<Persona> loadPersona() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPersona);
      if (raw == null) return const Persona();
      return Persona.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('[Storage] loadPersona error: $e');
      return const Persona();
    }
  }

  Future<bool> savePersona(Persona persona) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPersona, jsonEncode(persona.toJson()));
      return true;
    } catch (e) {
      debugPrint('[Storage] savePersona error: $e');
      return false;
    }
  }

  // ── Confidence Threshold ───────────────────────────────────

  Future<double> loadThreshold() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_kThreshold) ?? 0.65;
    } catch (_) {
      return 0.65;
    }
  }

  Future<void> saveThreshold(double value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kThreshold, value);
    } catch (e) {
      debugPrint('[Storage] saveThreshold error: $e');
    }
  }

  // ── Logs ──────────────────────────────────────────────────────

  Future<List<LogEntry>> loadLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kLogs);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[Storage] loadLogs error: $e');
      return [];
    }
  }

  Future<void> appendLog(LogEntry entry) async {
    try {
      final logs = await loadLogs();
      logs.insert(0, entry);
      final trimmed = logs.take(200).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kLogs,
        jsonEncode(trimmed.map((l) => l.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('[Storage] appendLog error: $e');
    }
  }

  Future<void> clearLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kLogs);
    } catch (e) {
      debugPrint('[Storage] clearLogs error: $e');
    }
  }
}
