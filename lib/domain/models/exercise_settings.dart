enum DifficultyLevel { easy, medium, hard, challenging, expert }

enum WrongAnswerBehavior { retry, moveOn }

enum CustomOperation {
  add,
  subtract,
  multiply,
  divide,
  sqRoot,
  exponents,
  percentOfNum,
}

class CustomWorkoutConfig {
  const CustomWorkoutConfig({
    this.operations = const {
      CustomOperation.add,
      CustomOperation.subtract,
      CustomOperation.multiply,
      CustomOperation.divide,
    },
    this.minOperand = 2,
    this.maxOperand = 50,
    this.questionCount = 20,
    this.isTimeAttack = false,
    this.timeAttackSeconds = 60,
    this.wrongBehavior = WrongAnswerBehavior.retry,
  });

  final Set<CustomOperation> operations;
  final int minOperand;
  final int maxOperand;
  final int questionCount;
  final bool isTimeAttack;
  final int timeAttackSeconds;
  final WrongAnswerBehavior wrongBehavior;

  CustomWorkoutConfig copyWith({
    Set<CustomOperation>? operations,
    int? minOperand,
    int? maxOperand,
    int? questionCount,
    bool? isTimeAttack,
    int? timeAttackSeconds,
    WrongAnswerBehavior? wrongBehavior,
  }) {
    return CustomWorkoutConfig(
      operations: operations ?? this.operations,
      minOperand: minOperand ?? this.minOperand,
      maxOperand: maxOperand ?? this.maxOperand,
      questionCount: questionCount ?? this.questionCount,
      isTimeAttack: isTimeAttack ?? this.isTimeAttack,
      timeAttackSeconds: timeAttackSeconds ?? this.timeAttackSeconds,
      wrongBehavior: wrongBehavior ?? this.wrongBehavior,
    );
  }

  Map<String, dynamic> toJson() => {
    'operations': operations.map((e) => e.name).toList(),
    'minOperand': minOperand,
    'maxOperand': maxOperand,
    'questionCount': questionCount,
    'isTimeAttack': isTimeAttack,
    'timeAttackSeconds': timeAttackSeconds,
    'wrongBehavior': wrongBehavior.name,
  };

  factory CustomWorkoutConfig.fromJson(Map<String, dynamic> json) {
    final opsRaw = json['operations'] as List<dynamic>? ?? const [];
    final ops = opsRaw
        .map(
          (e) => CustomOperation.values.firstWhere(
            (op) => op.name == e,
            orElse: () => CustomOperation.add,
          ),
        )
        .toSet();

    return CustomWorkoutConfig(
      operations: ops.isEmpty ? const {CustomOperation.add} : ops,
      minOperand: (json['minOperand'] as num?)?.toInt() ?? 2,
      maxOperand: (json['maxOperand'] as num?)?.toInt() ?? 50,
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 20,
      isTimeAttack: json['isTimeAttack'] as bool? ?? false,
      timeAttackSeconds: (json['timeAttackSeconds'] as num?)?.toInt() ?? 60,
      wrongBehavior: WrongAnswerBehavior.values.firstWhere(
        (b) => b.name == json['wrongBehavior'],
        orElse: () => WrongAnswerBehavior.retry,
      ),
    );
  }
}

class ExerciseSettings {
  const ExerciseSettings({
    this.questionCount = 10,
    this.difficulty = DifficultyLevel.medium,
    this.wrongBehavior = WrongAnswerBehavior.retry,
    this.memoryFlashMs = 850,
    this.timeAttackSeconds = 60,
  });

  final int questionCount;
  final DifficultyLevel difficulty;
  final WrongAnswerBehavior wrongBehavior;
  final int memoryFlashMs;
  final int timeAttackSeconds;

  ExerciseSettings copyWith({
    int? questionCount,
    DifficultyLevel? difficulty,
    WrongAnswerBehavior? wrongBehavior,
    int? memoryFlashMs,
    int? timeAttackSeconds,
  }) {
    return ExerciseSettings(
      questionCount: questionCount ?? this.questionCount,
      difficulty: difficulty ?? this.difficulty,
      wrongBehavior: wrongBehavior ?? this.wrongBehavior,
      memoryFlashMs: memoryFlashMs ?? this.memoryFlashMs,
      timeAttackSeconds: timeAttackSeconds ?? this.timeAttackSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
    'questionCount': questionCount,
    'difficulty': difficulty.name,
    'wrongBehavior': wrongBehavior.name,
    'memoryFlashMs': memoryFlashMs,
    'timeAttackSeconds': timeAttackSeconds,
  };

  factory ExerciseSettings.fromJson(Map<String, dynamic> json) {
    return ExerciseSettings(
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 10,
      difficulty: DifficultyLevel.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => DifficultyLevel.medium,
      ),
      wrongBehavior: WrongAnswerBehavior.values.firstWhere(
        (b) => b.name == json['wrongBehavior'],
        orElse: () => WrongAnswerBehavior.retry,
      ),
      memoryFlashMs: (json['memoryFlashMs'] as num?)?.toInt() ?? 850,
      timeAttackSeconds: (json['timeAttackSeconds'] as num?)?.toInt() ?? 60,
    );
  }
}
