enum ExerciseCategory {
  daily,
  basics,
  tables,
  combined,
  advanced,
  percentages,
  gameModes,
}

enum ExerciseModeId {
  daily,
  dailyPlan,
  addition,
  subtraction,
  multiply,
  division,
  tables,
  addSub,
  multDiv,
  mixed,
  sqRoot,
  exponents,
  cubeRoot,
  missingNumber,
  fracToPercent,
  percentToFrac,
  percentOfNum,
  custom,
  memory,
  timeAttack,
  hybridSprint,
}

class ExerciseModeMeta {
  const ExerciseModeMeta({
    required this.id,
    required this.category,
    required this.symbolText,
    required this.isSolidAccentTile,
    this.supportsDifficultySettings = true,
    this.defaultQuestionCount = 10,
    this.allowsFractionInput = false,
    this.allowsDecimalInput = false,
  });

  final ExerciseModeId id;
  final ExerciseCategory category;
  final String symbolText;
  final bool isSolidAccentTile;
  final bool supportsDifficultySettings;
  final int defaultQuestionCount;
  final bool allowsFractionInput;
  final bool allowsDecimalInput;
}

class ExerciseCatalog {
  const ExerciseCatalog._();

  static const List<ExerciseModeMeta> allModes = [
    ExerciseModeMeta(
      id: ExerciseModeId.daily,
      category: ExerciseCategory.daily,
      symbolText: '⚡',
      isSolidAccentTile: true,
      supportsDifficultySettings: false,
      defaultQuestionCount: 30,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.dailyPlan,
      category: ExerciseCategory.daily,
      symbolText: '30D',
      isSolidAccentTile: true,
      supportsDifficultySettings: false,
      defaultQuestionCount: 30,
    ),
    // Basics
    ExerciseModeMeta(
      id: ExerciseModeId.addition,
      category: ExerciseCategory.basics,
      symbolText: '+',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.subtraction,
      category: ExerciseCategory.basics,
      symbolText: '−',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.multiply,
      category: ExerciseCategory.basics,
      symbolText: '×',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.division,
      category: ExerciseCategory.basics,
      symbolText: '÷',
      isSolidAccentTile: true,
    ),
    // Tables
    ExerciseModeMeta(
      id: ExerciseModeId.tables,
      category: ExerciseCategory.tables,
      symbolText: '⊞',
      isSolidAccentTile: true,
      defaultQuestionCount: 20,
    ),
    // Combined
    ExerciseModeMeta(
      id: ExerciseModeId.addSub,
      category: ExerciseCategory.combined,
      symbolText: 'x+y',
      isSolidAccentTile: false,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.multDiv,
      category: ExerciseCategory.combined,
      symbolText: 'x/y',
      isSolidAccentTile: false,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.mixed,
      category: ExerciseCategory.combined,
      symbolText: '+×\n−÷',
      isSolidAccentTile: false,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.missingNumber,
      category: ExerciseCategory.combined,
      symbolText: '?=',
      isSolidAccentTile: false,
    ),
    // Advanced
    ExerciseModeMeta(
      id: ExerciseModeId.sqRoot,
      category: ExerciseCategory.advanced,
      symbolText: '√x',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.exponents,
      category: ExerciseCategory.advanced,
      symbolText: 'x²',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.cubeRoot,
      category: ExerciseCategory.advanced,
      symbolText: '³√x',
      isSolidAccentTile: true,
    ),
    // Percentages & Fractions
    ExerciseModeMeta(
      id: ExerciseModeId.fracToPercent,
      category: ExerciseCategory.percentages,
      symbolText: '1/2',
      isSolidAccentTile: false,
      allowsDecimalInput: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.percentToFrac,
      category: ExerciseCategory.percentages,
      symbolText: '%',
      isSolidAccentTile: false,
      allowsFractionInput: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.percentOfNum,
      category: ExerciseCategory.percentages,
      symbolText: '%',
      isSolidAccentTile: false,
      allowsDecimalInput: true,
    ),
    // Game modes
    ExerciseModeMeta(
      id: ExerciseModeId.custom,
      category: ExerciseCategory.gameModes,
      symbolText: '⚙',
      isSolidAccentTile: true,
      supportsDifficultySettings: false,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.memory,
      category: ExerciseCategory.gameModes,
      symbolText: '🧠',
      isSolidAccentTile: true,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.timeAttack,
      category: ExerciseCategory.gameModes,
      symbolText: '⏱',
      isSolidAccentTile: true,
      defaultQuestionCount: 60,
    ),
    ExerciseModeMeta(
      id: ExerciseModeId.hybridSprint,
      category: ExerciseCategory.gameModes,
      symbolText: '√+×',
      isSolidAccentTile: true,
      defaultQuestionCount: 20,
    ),
  ];

  static ExerciseModeMeta metaFor(ExerciseModeId id) {
    return allModes.firstWhere((m) => m.id == id);
  }

  static List<ExerciseModeMeta> homeModesForCategory(
    ExerciseCategory category,
  ) {
    return switch (category) {
      ExerciseCategory.basics => [
        metaFor(ExerciseModeId.addition),
        metaFor(ExerciseModeId.subtraction),
        metaFor(ExerciseModeId.multiply),
        metaFor(ExerciseModeId.division),
      ],
      ExerciseCategory.combined => [
        metaFor(ExerciseModeId.addSub),
        metaFor(ExerciseModeId.multDiv),
        metaFor(ExerciseModeId.mixed),
      ],
      ExerciseCategory.advanced => [
        metaFor(ExerciseModeId.sqRoot),
        metaFor(ExerciseModeId.exponents),
      ],
      ExerciseCategory.percentages => [
        metaFor(ExerciseModeId.fracToPercent),
        metaFor(ExerciseModeId.percentToFrac),
        metaFor(ExerciseModeId.percentOfNum),
      ],
      ExerciseCategory.gameModes => [
        metaFor(ExerciseModeId.custom),
        metaFor(ExerciseModeId.memory),
      ],
      _ => allModes.where((m) => m.category == category).toList(),
    };
  }

  static List<ExerciseModeMeta> allModesForCategory(ExerciseCategory category) {
    return allModes.where((m) => m.category == category).toList();
  }
}
