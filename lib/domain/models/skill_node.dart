import 'package:math_sprint/domain/models/exercise_settings.dart';

enum SkillNodeId {
  addSubBasic,
  addSubCarry,
  mulTables,
  mul1x2,
  divExact,
  squares1to15,
  squares16to30,
  cubes1to15,
  sqRoots,
  cubeRoots,
  percentages,
  hybrid,
}

enum SessionPhase { warmUp, targeted, overload }

class SkillNodeMeta {
  const SkillNodeMeta({
    required this.id,
    required this.symbol,
    required this.targetLatencyMs,
    required this.baseElo,
    required this.defaultDifficulty,
  });

  final SkillNodeId id;
  final String symbol;
  final int targetLatencyMs;
  final int baseElo;
  final DifficultyLevel defaultDifficulty;
}

class SkillCatalog {
  const SkillCatalog._();

  static const List<SkillNodeMeta> all = [
    SkillNodeMeta(
      id: SkillNodeId.addSubBasic,
      symbol: '+/−',
      targetLatencyMs: 1600,
      baseElo: 900,
      defaultDifficulty: DifficultyLevel.easy,
    ),
    SkillNodeMeta(
      id: SkillNodeId.addSubCarry,
      symbol: '48+37',
      targetLatencyMs: 2000,
      baseElo: 1050,
      defaultDifficulty: DifficultyLevel.medium,
    ),
    SkillNodeMeta(
      id: SkillNodeId.mulTables,
      symbol: 'a×b',
      targetLatencyMs: 1500,
      baseElo: 920,
      defaultDifficulty: DifficultyLevel.easy,
    ),
    SkillNodeMeta(
      id: SkillNodeId.mul1x2,
      symbol: '7×18',
      targetLatencyMs: 2500,
      baseElo: 1120,
      defaultDifficulty: DifficultyLevel.hard,
    ),
    SkillNodeMeta(
      id: SkillNodeId.divExact,
      symbol: '÷',
      targetLatencyMs: 2400,
      baseElo: 1080,
      defaultDifficulty: DifficultyLevel.medium,
    ),
    SkillNodeMeta(
      id: SkillNodeId.squares1to15,
      symbol: '14²',
      targetLatencyMs: 1600,
      baseElo: 1000,
      defaultDifficulty: DifficultyLevel.medium,
    ),
    SkillNodeMeta(
      id: SkillNodeId.squares16to30,
      symbol: '23²',
      targetLatencyMs: 2000,
      baseElo: 1220,
      defaultDifficulty: DifficultyLevel.hard,
    ),
    SkillNodeMeta(
      id: SkillNodeId.cubes1to15,
      symbol: '7³',
      targetLatencyMs: 2000,
      baseElo: 1240,
      defaultDifficulty: DifficultyLevel.challenging,
    ),
    SkillNodeMeta(
      id: SkillNodeId.sqRoots,
      symbol: '√x',
      targetLatencyMs: 1800,
      baseElo: 1100,
      defaultDifficulty: DifficultyLevel.medium,
    ),
    SkillNodeMeta(
      id: SkillNodeId.cubeRoots,
      symbol: '³√x',
      targetLatencyMs: 2000,
      baseElo: 1260,
      defaultDifficulty: DifficultyLevel.challenging,
    ),
    SkillNodeMeta(
      id: SkillNodeId.percentages,
      symbol: '%',
      targetLatencyMs: 2200,
      baseElo: 1150,
      defaultDifficulty: DifficultyLevel.medium,
    ),
    SkillNodeMeta(
      id: SkillNodeId.hybrid,
      symbol: '√+×',
      targetLatencyMs: 3000,
      baseElo: 1320,
      defaultDifficulty: DifficultyLevel.expert,
    ),
  ];

  static SkillNodeMeta metaFor(SkillNodeId id) {
    return all.firstWhere((m) => m.id == id);
  }
}

class SkillNodeStats {
  const SkillNodeStats({
    required this.nodeId,
    this.priorityWeight = 1.0,
    this.elo = 1000,
    this.emaMs = 0,
    this.attempts = 0,
    this.correctCount = 0,
    this.mistakes = 0,
    this.intervalDays = 0,
    this.nextReviewAt,
    this.lastPracticedAt,
  });

  final SkillNodeId nodeId;
  final double priorityWeight;
  final int elo;
  final double emaMs;
  final int attempts;
  final int correctCount;
  final int mistakes;
  final double intervalDays;
  final DateTime? nextReviewAt;
  final DateTime? lastPracticedAt;

  double get accuracy {
    final total = correctCount + mistakes;
    if (total == 0) return 0;
    return (correctCount / total).clamp(0.0, 1.0);
  }

  /// Mastery score from 0 to 100 combining speed vs target latency & accuracy.
  int masteryPercent(int targetLatencyMs) {
    if (attempts == 0 || emaMs <= 0) return 0;
    final speedRatio = (targetLatencyMs / emaMs).clamp(0.0, 1.15);
    final speedScore = (speedRatio / 1.0).clamp(0.0, 1.0) * 65.0;
    final accScore = accuracy * 35.0;
    return (speedScore + accScore).round().clamp(0, 100);
  }

  SkillNodeStats copyWith({
    double? priorityWeight,
    int? elo,
    double? emaMs,
    int? attempts,
    int? correctCount,
    int? mistakes,
    double? intervalDays,
    DateTime? nextReviewAt,
    DateTime? lastPracticedAt,
  }) {
    return SkillNodeStats(
      nodeId: nodeId,
      priorityWeight: priorityWeight ?? this.priorityWeight,
      elo: elo ?? this.elo,
      emaMs: emaMs ?? this.emaMs,
      attempts: attempts ?? this.attempts,
      correctCount: correctCount ?? this.correctCount,
      mistakes: mistakes ?? this.mistakes,
      intervalDays: intervalDays ?? this.intervalDays,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'nodeId': nodeId.name,
    'priorityWeight': priorityWeight,
    'elo': elo,
    'emaMs': emaMs,
    'attempts': attempts,
    'correctCount': correctCount,
    'mistakes': mistakes,
    'intervalDays': intervalDays,
    'nextReviewAt': nextReviewAt?.toIso8601String(),
    'lastPracticedAt': lastPracticedAt?.toIso8601String(),
  };

  factory SkillNodeStats.fromJson(Map<String, dynamic> json) {
    final nodeId = SkillNodeId.values.firstWhere(
      (e) => e.name == json['nodeId'],
      orElse: () => SkillNodeId.addSubBasic,
    );
    return SkillNodeStats(
      nodeId: nodeId,
      priorityWeight: (json['priorityWeight'] as num?)?.toDouble() ?? 1.0,
      elo: (json['elo'] as num?)?.toInt() ?? 1000,
      emaMs: (json['emaMs'] as num?)?.toDouble() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      mistakes: (json['mistakes'] as num?)?.toInt() ?? 0,
      intervalDays: (json['intervalDays'] as num?)?.toDouble() ?? 0,
      nextReviewAt: DateTime.tryParse(json['nextReviewAt'] as String? ?? ''),
      lastPracticedAt: DateTime.tryParse(
        json['lastPracticedAt'] as String? ?? '',
      ),
    );
  }
}

class ItemMastery {
  const ItemMastery({
    required this.itemKey,
    required this.label,
    required this.answer,
    required this.nodeId,
    this.consecutiveFastHits = 0,
    this.bestMs = 0,
    this.lastMs = 0,
    this.attempts = 0,
    this.mistakes = 0,
    this.mastered = false,
    this.nextReviewAt,
  });

  final String itemKey;
  final String label;
  final String answer;
  final SkillNodeId nodeId;
  final int consecutiveFastHits;
  final int bestMs;
  final int lastMs;
  final int attempts;
  final int mistakes;
  final bool mastered;
  final DateTime? nextReviewAt;

  bool isDue(DateTime now) {
    if (!mastered || nextReviewAt == null) return true;
    return !nextReviewAt!.isAfter(now);
  }

  ItemMastery copyWith({
    int? consecutiveFastHits,
    int? bestMs,
    int? lastMs,
    int? attempts,
    int? mistakes,
    bool? mastered,
    DateTime? nextReviewAt,
  }) {
    return ItemMastery(
      itemKey: itemKey,
      label: label,
      answer: answer,
      nodeId: nodeId,
      consecutiveFastHits: consecutiveFastHits ?? this.consecutiveFastHits,
      bestMs: bestMs ?? this.bestMs,
      lastMs: lastMs ?? this.lastMs,
      attempts: attempts ?? this.attempts,
      mistakes: mistakes ?? this.mistakes,
      mastered: mastered ?? this.mastered,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'itemKey': itemKey,
    'label': label,
    'answer': answer,
    'nodeId': nodeId.name,
    'consecutiveFastHits': consecutiveFastHits,
    'bestMs': bestMs,
    'lastMs': lastMs,
    'attempts': attempts,
    'mistakes': mistakes,
    'mastered': mastered,
    'nextReviewAt': nextReviewAt?.toIso8601String(),
  };

  factory ItemMastery.fromJson(Map<String, dynamic> json) {
    return ItemMastery(
      itemKey: json['itemKey'] as String? ?? '',
      label: json['label'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      nodeId: SkillNodeId.values.firstWhere(
        (e) => e.name == json['nodeId'],
        orElse: () => SkillNodeId.squares1to15,
      ),
      consecutiveFastHits: (json['consecutiveFastHits'] as num?)?.toInt() ?? 0,
      bestMs: (json['bestMs'] as num?)?.toInt() ?? 0,
      lastMs: (json['lastMs'] as num?)?.toInt() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      mistakes: (json['mistakes'] as num?)?.toInt() ?? 0,
      mastered: json['mastered'] as bool? ?? false,
      nextReviewAt: DateTime.tryParse(json['nextReviewAt'] as String? ?? ''),
    );
  }
}

enum BottleneckType { balanced, thinking, typing, noData }

class BottleneckSnapshot {
  const BottleneckSnapshot({
    this.avgThinkingMs = 0,
    this.avgTypingMs = 0,
    this.avgInterKeyMs = 0,
    this.sampleCount = 0,
  });

  final double avgThinkingMs;
  final double avgTypingMs;
  final double avgInterKeyMs;
  final int sampleCount;

  double get totalAvgMs => avgThinkingMs + avgTypingMs;

  double get thinkingRatio {
    if (totalAvgMs <= 0) return 0.5;
    return (avgThinkingMs / totalAvgMs).clamp(0.0, 1.0);
  }

  BottleneckType get primaryBottleneck {
    if (sampleCount == 0 || totalAvgMs <= 0) return BottleneckType.noData;
    if (thinkingRatio >= 0.72 && avgThinkingMs > 700) {
      return BottleneckType.thinking;
    }
    if (thinkingRatio <= 0.45 && avgTypingMs > 650) {
      return BottleneckType.typing;
    }
    return BottleneckType.balanced;
  }

  Map<String, dynamic> toJson() => {
    'avgThinkingMs': avgThinkingMs,
    'avgTypingMs': avgTypingMs,
    'avgInterKeyMs': avgInterKeyMs,
    'sampleCount': sampleCount,
  };

  factory BottleneckSnapshot.fromJson(Map<String, dynamic> json) {
    return BottleneckSnapshot(
      avgThinkingMs: (json['avgThinkingMs'] as num?)?.toDouble() ?? 0,
      avgTypingMs: (json['avgTypingMs'] as num?)?.toDouble() ?? 0,
      avgInterKeyMs: (json['avgInterKeyMs'] as num?)?.toDouble() ?? 0,
      sampleCount: (json['sampleCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class DayCompletionRecord {
  const DayCompletionRecord({
    required this.dayNumber,
    required this.completedAt,
    required this.avgMsPerQuestion,
    required this.accuracy,
    required this.passedTarget,
    required this.eloAfter,
    required this.avgThinkingMs,
    required this.avgTypingMs,
  });

  final int dayNumber;
  final DateTime completedAt;
  final int avgMsPerQuestion;
  final double accuracy;
  final bool passedTarget;
  final int eloAfter;
  final int avgThinkingMs;
  final int avgTypingMs;

  Map<String, dynamic> toJson() => {
    'dayNumber': dayNumber,
    'completedAt': completedAt.toIso8601String(),
    'avgMsPerQuestion': avgMsPerQuestion,
    'accuracy': accuracy,
    'passedTarget': passedTarget,
    'eloAfter': eloAfter,
    'avgThinkingMs': avgThinkingMs,
    'avgTypingMs': avgTypingMs,
  };

  factory DayCompletionRecord.fromJson(Map<String, dynamic> json) {
    return DayCompletionRecord(
      dayNumber: (json['dayNumber'] as num?)?.toInt() ?? 1,
      completedAt:
          DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      avgMsPerQuestion: (json['avgMsPerQuestion'] as num?)?.toInt() ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      passedTarget: json['passedTarget'] as bool? ?? false,
      eloAfter: (json['eloAfter'] as num?)?.toInt() ?? 1000,
      avgThinkingMs: (json['avgThinkingMs'] as num?)?.toInt() ?? 0,
      avgTypingMs: (json['avgTypingMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdaptiveProfile {
  const AdaptiveProfile({
    this.globalElo = 1000,
    this.nodeStats = const {},
    this.itemMastery = const {},
    this.bottleneck = const BottleneckSnapshot(),
    this.currentPlanDay = 1,
    this.completedDays = const {},
  });

  final int globalElo;
  final Map<SkillNodeId, SkillNodeStats> nodeStats;
  final Map<String, ItemMastery> itemMastery;
  final BottleneckSnapshot bottleneck;
  final int currentPlanDay;
  final Map<int, DayCompletionRecord> completedDays;

  SkillNodeStats statsFor(SkillNodeId id) {
    return nodeStats[id] ?? SkillNodeStats(nodeId: id);
  }

  AdaptiveProfile copyWith({
    int? globalElo,
    Map<SkillNodeId, SkillNodeStats>? nodeStats,
    Map<String, ItemMastery>? itemMastery,
    BottleneckSnapshot? bottleneck,
    int? currentPlanDay,
    Map<int, DayCompletionRecord>? completedDays,
  }) {
    return AdaptiveProfile(
      globalElo: globalElo ?? this.globalElo,
      nodeStats: nodeStats ?? this.nodeStats,
      itemMastery: itemMastery ?? this.itemMastery,
      bottleneck: bottleneck ?? this.bottleneck,
      currentPlanDay: currentPlanDay ?? this.currentPlanDay,
      completedDays: completedDays ?? this.completedDays,
    );
  }

  Map<String, dynamic> toJson() => {
    'globalElo': globalElo,
    'nodeStats': {
      for (final e in nodeStats.entries) e.key.name: e.value.toJson(),
    },
    'itemMastery': {
      for (final e in itemMastery.entries) e.key: e.value.toJson(),
    },
    'bottleneck': bottleneck.toJson(),
    'currentPlanDay': currentPlanDay,
    'completedDays': {
      for (final e in completedDays.entries) '${e.key}': e.value.toJson(),
    },
  };

  factory AdaptiveProfile.fromJson(Map<String, dynamic> json) {
    final nodesRaw = json['nodeStats'] as Map<String, dynamic>? ?? const {};
    final parsedNodes = <SkillNodeId, SkillNodeStats>{};
    for (final entry in nodesRaw.entries) {
      final matches = SkillNodeId.values.where((e) => e.name == entry.key);
      if (matches.isNotEmpty && entry.value is Map<String, dynamic>) {
        parsedNodes[matches.first] = SkillNodeStats.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    final itemsRaw = json['itemMastery'] as Map<String, dynamic>? ?? const {};
    final parsedItems = <String, ItemMastery>{};
    for (final entry in itemsRaw.entries) {
      if (entry.value is Map<String, dynamic>) {
        parsedItems[entry.key] = ItemMastery.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    final daysRaw = json['completedDays'] as Map<String, dynamic>? ?? const {};
    final parsedDays = <int, DayCompletionRecord>{};
    for (final entry in daysRaw.entries) {
      final day = int.tryParse(entry.key);
      if (day != null && entry.value is Map<String, dynamic>) {
        parsedDays[day] = DayCompletionRecord.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    return AdaptiveProfile(
      globalElo: (json['globalElo'] as num?)?.toInt() ?? 1000,
      nodeStats: parsedNodes,
      itemMastery: parsedItems,
      bottleneck: json['bottleneck'] is Map<String, dynamic>
          ? BottleneckSnapshot.fromJson(
              json['bottleneck'] as Map<String, dynamic>,
            )
          : const BottleneckSnapshot(),
      currentPlanDay: ((json['currentPlanDay'] as num?)?.toInt() ?? 1).clamp(
        1,
        30,
      ),
      completedDays: parsedDays,
    );
  }
}
