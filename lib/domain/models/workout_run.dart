import 'exercise_mode.dart';
import 'exercise_settings.dart';

class WorkoutRun {
  const WorkoutRun({
    required this.id,
    required this.modeId,
    required this.durationMs,
    required this.totalQuestions,
    required this.solvedCount,
    required this.mistakes,
    required this.difficulty,
    required this.wrongBehavior,
    required this.completedAt,
    this.isTimeAttack = false,
    this.avgThinkingMs = 0,
    this.avgTypingMs = 0,
    this.eloBefore,
    this.eloAfter,
    this.targetSpeedMs,
    this.planDayNumber,
  });

  final String id;
  final ExerciseModeId modeId;
  final int durationMs;
  final int totalQuestions;
  final int solvedCount;
  final int mistakes;
  final DifficultyLevel difficulty;
  final WrongAnswerBehavior wrongBehavior;
  final DateTime completedAt;
  final bool isTimeAttack;

  /// v2.0 Bottleneck, Elo & 30-day Plan tracking
  final int avgThinkingMs;
  final int avgTypingMs;
  final int? eloBefore;
  final int? eloAfter;
  final int? targetSpeedMs;
  final int? planDayNumber;

  double get accuracy {
    final attempts = solvedCount + mistakes;
    if (attempts == 0) return 1.0;
    return (solvedCount / attempts).clamp(0.0, 1.0);
  }

  double get msPerQuestion {
    if (solvedCount == 0) return durationMs.toDouble();
    return durationMs / solvedCount;
  }

  int get eloDelta => (eloAfter ?? 0) - (eloBefore ?? 0);

  Map<String, dynamic> toJson() => {
    'id': id,
    'modeId': modeId.name,
    'durationMs': durationMs,
    'totalQuestions': totalQuestions,
    'solvedCount': solvedCount,
    'mistakes': mistakes,
    'difficulty': difficulty.name,
    'wrongBehavior': wrongBehavior.name,
    'completedAt': completedAt.toIso8601String(),
    'isTimeAttack': isTimeAttack,
    'avgThinkingMs': avgThinkingMs,
    'avgTypingMs': avgTypingMs,
    'eloBefore': eloBefore,
    'eloAfter': eloAfter,
    'targetSpeedMs': targetSpeedMs,
    'planDayNumber': planDayNumber,
  };

  factory WorkoutRun.fromJson(Map<String, dynamic> json) {
    return WorkoutRun(
      id: json['id'] as String? ?? '',
      modeId: ExerciseModeId.values.firstWhere(
        (m) => m.name == json['modeId'],
        orElse: () => ExerciseModeId.addition,
      ),
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 10,
      solvedCount: (json['solvedCount'] as num?)?.toInt() ?? 10,
      mistakes: (json['mistakes'] as num?)?.toInt() ?? 0,
      difficulty: DifficultyLevel.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => DifficultyLevel.medium,
      ),
      wrongBehavior: WrongAnswerBehavior.values.firstWhere(
        (b) => b.name == json['wrongBehavior'],
        orElse: () => WrongAnswerBehavior.retry,
      ),
      completedAt:
          DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      isTimeAttack: json['isTimeAttack'] as bool? ?? false,
      avgThinkingMs: (json['avgThinkingMs'] as num?)?.toInt() ?? 0,
      avgTypingMs: (json['avgTypingMs'] as num?)?.toInt() ?? 0,
      eloBefore: (json['eloBefore'] as num?)?.toInt(),
      eloAfter: (json['eloAfter'] as num?)?.toInt(),
      targetSpeedMs: (json['targetSpeedMs'] as num?)?.toInt(),
      planDayNumber: (json['planDayNumber'] as num?)?.toInt(),
    );
  }
}
