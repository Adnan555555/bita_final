// lib/model/model.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ── Routine ───────────────────────────────────────────────────
class Routine {
  final String id;
  final String name;
  final List<String> triggers;
  final String response;
  final bool isExact;
  final int priority;

  const Routine({
    required this.id,
    required this.name,
    required this.triggers,
    required this.response,
    this.isExact = true,
    this.priority = 0,
  });

  factory Routine.create({
    required String name,
    required List<String> triggers,
    required String response,
    bool isExact = true,
  }) {
    return Routine(
      id: _uuid.v4(),
      name: name,
      triggers: triggers,
      response: response,
      isExact: isExact,
    );
  }

  Routine copyWith({
    String? id,
    String? name,
    List<String>? triggers,
    String? response,
    bool? isExact,
    int? priority,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      triggers: triggers ?? this.triggers,
      response: response ?? this.response,
      isExact: isExact ?? this.isExact,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'triggers': triggers,
        'response': response,
        'isExact': isExact,
        'priority': priority,
      };

  factory Routine.fromJson(Map<String, dynamic> json) => Routine(
        id: json['id'] as String,
        name: json['name'] as String,
        triggers: List<String>.from(json['triggers'] as List),
        response: json['response'] as String,
        isExact: json['isExact'] as bool? ?? true,
        priority: json['priority'] as int? ?? 0,
      );

  static List<Routine> get defaults => [
        const Routine(
          id: 'carta-elegida',
          name: 'carta-elegida',
          triggers: ['que carta ha elegido', 'carta ha elegido'],
          response: 'El as de picas',
          isExact: true,
          priority: 10,
        ),
        const Routine(
          id: 'carta-pensada',
          name: 'carta-pensada',
          triggers: ['que carta esta pensando', 'carta ha pensado'],
          response: 'El cinco de corazones',
          isExact: true,
          priority: 10,
        ),
        const Routine(
          id: 'objeto-sujeta',
          name: 'objeto-sujeta',
          triggers: ['sujeta en la mano'],
          response: 'Unas llaves',
          isExact: true,
          priority: 10,
        ),
        const Routine(
          id: 'objeto-tiene',
          name: 'objeto-tiene',
          triggers: ['tiene en las manos'],
          response: 'Un móvil',
          isExact: true,
          priority: 10,
        ),
        const Routine(
          id: 'pregunta-libre',
          name: 'pregunta-libre',
          triggers: [],
          response: '',
          isExact: false,
          priority: 0,
        ),
      ];
}

// ── Persona ───────────────────────────────────────────────────
class Persona {
  final String name;
  final String tone;
  final String invocationWord;
  final List<String> forbidden;
  final int maxResponseLength;
  final int voiceIndex;
  final double speechRate;
  final double pitch;

  const Persona({
    this.name = 'Bita',
    this.tone = 'místico, ceremonioso, seguro',
    this.invocationWord = 'Bita',
    this.forbidden = const ['soy una IA', 'no lo sé', 'no puedo'],
    this.maxResponseLength = 1,
    this.voiceIndex = 1,
    this.speechRate = 0.5,
    this.pitch = 1.1,
  });

  Persona copyWith({
    String? name,
    String? tone,
    String? invocationWord,
    List<String>? forbidden,
    int? maxResponseLength,
    int? voiceIndex,
    double? speechRate,
    double? pitch,
  }) =>
      Persona(
        name: name ?? this.name,
        tone: tone ?? this.tone,
        invocationWord: invocationWord ?? this.invocationWord,
        forbidden: forbidden ?? this.forbidden,
        maxResponseLength: maxResponseLength ?? this.maxResponseLength,
        voiceIndex: voiceIndex ?? this.voiceIndex,
        speechRate: speechRate ?? this.speechRate,
        pitch: pitch ?? this.pitch,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'tone': tone,
        'invocationWord': invocationWord,
        'forbidden': forbidden,
        'maxResponseLength': maxResponseLength,
        'voiceIndex': voiceIndex,
        'speechRate': speechRate,
        'pitch': pitch,
      };

  factory Persona.fromJson(Map<String, dynamic> json) => Persona(
        name: json['name'] as String? ?? 'Bita',
        tone: json['tone'] as String? ?? 'místico, ceremonioso, seguro',
        invocationWord: json['invocationWord'] as String? ?? 'Bita',
        forbidden: List<String>.from(json['forbidden'] as List? ?? []),
        maxResponseLength: json['maxResponseLength'] as int? ?? 1,
        voiceIndex: json['voiceIndex'] as int? ?? 1,
        speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.5,
        pitch: (json['pitch'] as num?)?.toDouble() ?? 1.1,
      );
}

// ── Detection ─────────────────────────────────────────────────
enum DetectionType { exact, improv, noResponse }

class DetectionResult {
  final DetectionType type;
  final String transcript;
  final String response;
  final String routineId;
  final double confidence;
  final DateTime timestamp;

  const DetectionResult({
    required this.type,
    required this.transcript,
    required this.response,
    required this.routineId,
    required this.confidence,
    required this.timestamp,
  });
}

// ── Log Entry ─────────────────────────────────────────────────
class LogEntry {
  final String id;
  final String routineId;
  final String phrase;
  final String result;
  final bool success;
  final DetectionType type;
  final DateTime timestamp;

  const LogEntry({
    required this.id,
    required this.routineId,
    required this.phrase,
    required this.result,
    required this.success,
    required this.type,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'routineId': routineId,
        'phrase': phrase,
        'result': result,
        'success': success,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
        id: json['id'] as String,
        routineId: json['routineId'] as String,
        phrase: json['phrase'] as String,
        result: json['result'] as String,
        success: json['success'] as bool,
        type: DetectionType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => DetectionType.exact,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
