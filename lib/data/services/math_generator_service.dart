import 'dart:math';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/skill_node.dart';

class MathGeneratorService {
  MathGeneratorService({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  List<MathQuestion> generateSession({
    required ExerciseModeId modeId,
    required ExerciseSettings settings,
    CustomWorkoutConfig? customConfig,
    int? tableMin,
    int? tableMax,
    int tableMaxFactor = 12,
  }) {
    if (modeId == ExerciseModeId.daily) {
      return _generateDailyWorkout();
    }

    final count = modeId == ExerciseModeId.custom
        ? (customConfig?.questionCount ?? settings.questionCount)
        : settings.questionCount;

    final questions = <MathQuestion>[];
    String? prevPrompt;

    for (var i = 0; i < count; i++) {
      late MathQuestion q;
      for (var attempt = 0; attempt < 12; attempt++) {
        q = generateSingle(
          modeId: modeId,
          difficulty: settings.difficulty,
          customConfig: customConfig,
          tableMin: tableMin,
          tableMax: tableMax,
          tableMaxFactor: tableMaxFactor,
        );
        if (q.prompt != prevPrompt) break;
      }
      prevPrompt = q.prompt;
      questions.add(q);
    }
    return questions;
  }

  MathQuestion generateSingle({
    required ExerciseModeId modeId,
    required DifficultyLevel difficulty,
    CustomWorkoutConfig? customConfig,
    int? tableMin,
    int? tableMax,
    int tableMaxFactor = 12,
  }) {
    return switch (modeId) {
      ExerciseModeId.addition => _genAddition(difficulty),
      ExerciseModeId.subtraction => _genSubtraction(difficulty),
      ExerciseModeId.multiply => _genMultiplication(difficulty),
      ExerciseModeId.division => _genDivision(difficulty),
      ExerciseModeId.tables => _genTableQuestion(
        minTable: tableMin ?? 2,
        maxTable: tableMax ?? 12,
        maxFactor: tableMaxFactor,
      ),
      ExerciseModeId.addSub => _genAddSub(difficulty),
      ExerciseModeId.multDiv => _genMultDiv(difficulty),
      ExerciseModeId.mixed => _genMixed(difficulty),
      ExerciseModeId.sqRoot => _genSqRoot(difficulty),
      ExerciseModeId.exponents => _genExponents(difficulty),
      ExerciseModeId.cubeRoot => _genCubeRoot(difficulty),
      ExerciseModeId.missingNumber => _genMissingNumber(difficulty),
      ExerciseModeId.fracToPercent => _genFracToPercent(difficulty),
      ExerciseModeId.percentToFrac => _genPercentToFrac(difficulty),
      ExerciseModeId.percentOfNum => _genPercentOfNum(difficulty),
      ExerciseModeId.memory => _genMemory(difficulty),
      ExerciseModeId.custom => _genCustom(
        customConfig ?? const CustomWorkoutConfig(),
      ),
      ExerciseModeId.timeAttack => _genMixed(difficulty),
      ExerciseModeId.daily => _genMixed(DifficultyLevel.medium),
      ExerciseModeId.dailyPlan => _genMixed(difficulty),
      ExerciseModeId.hybridSprint => _genHybridQuick(difficulty),
    };
  }

  MathQuestion _genHybridQuick(DifficultyLevel d) {
    final maxR = d == DifficultyLevel.easy ? 10 : 18;
    final r = _randRange(3, maxR);
    final a = _randRange(3, 12);
    final b = _randRange(2, 9);
    return MathQuestion(
      prompt: '√${r * r} + $a × $b',
      answer: '${r + a * b}',
      skillNodeId: SkillNodeId.hybrid,
      complexityElo: 1280,
      targetLatencyMs: 3000,
    );
  }

  List<MathQuestion> _generateDailyWorkout() {
    return [
      _genAddition(DifficultyLevel.easy),
      _genSubtraction(DifficultyLevel.easy),
      _genMultiplication(DifficultyLevel.easy),
      _genAddition(DifficultyLevel.medium),
      _genSubtraction(DifficultyLevel.medium),
      _genDivision(DifficultyLevel.medium),
      _genAddSub(DifficultyLevel.medium),
      _genMultDiv(DifficultyLevel.medium),
      _genSqRoot(DifficultyLevel.medium),
      _genExponents(DifficultyLevel.medium),
      _genPercentOfNum(DifficultyLevel.medium),
      _genMixed(DifficultyLevel.hard),
    ];
  }

  int _randRange(int min, int max) {
    if (max <= min) return min;
    return min + _rng.nextInt(max - min + 1);
  }

  (int, int) _addBounds(DifficultyLevel d) => switch (d) {
    DifficultyLevel.easy => (2, 18),
    DifficultyLevel.medium => (12, 79),
    DifficultyLevel.hard => (28, 199),
    DifficultyLevel.challenging => (110, 499),
    DifficultyLevel.expert => (220, 999),
  };

  MathQuestion _genAddition(DifficultyLevel d) {
    final (minV, maxV) = _addBounds(d);
    final a = _randRange(minV, maxV);
    final b = _randRange(minV, maxV);
    return MathQuestion(prompt: '$a + $b', answer: '${a + b}');
  }

  MathQuestion _genSubtraction(DifficultyLevel d) {
    final (minV, maxV) = switch (d) {
      DifficultyLevel.easy => (2, 22),
      DifficultyLevel.medium => (15, 95),
      DifficultyLevel.hard => (35, 240),
      DifficultyLevel.challenging => (110, 650),
      DifficultyLevel.expert => (240, 999),
    };
    final a = _randRange(minV + 4, maxV);
    final b = _randRange(minV ~/ 2 + 1, a - 1);
    return MathQuestion(prompt: '$a − $b', answer: '${a - b}');
  }

  MathQuestion _genMultiplication(DifficultyLevel d) {
    final (aMin, aMax, bMin, bMax) = switch (d) {
      DifficultyLevel.easy => (2, 9, 2, 9),
      DifficultyLevel.medium => (2, 12, 3, 19),
      DifficultyLevel.hard => (4, 19, 6, 26),
      DifficultyLevel.challenging => (11, 35, 6, 29),
      DifficultyLevel.expert => (12, 89, 11, 49),
    };
    final a = _randRange(aMin, aMax);
    final b = _randRange(bMin, bMax);
    return _rng.nextBool()
        ? MathQuestion(prompt: '$a × $b', answer: '${a * b}')
        : MathQuestion(prompt: '$b × $a', answer: '${a * b}');
  }

  MathQuestion _genDivision(DifficultyLevel d) {
    final (qMin, qMax, bMin, bMax) = switch (d) {
      DifficultyLevel.easy => (2, 9, 2, 9),
      DifficultyLevel.medium => (3, 15, 2, 12),
      DifficultyLevel.hard => (5, 25, 3, 16),
      DifficultyLevel.challenging => (8, 36, 4, 22),
      DifficultyLevel.expert => (12, 65, 6, 29),
    };
    final q = _randRange(qMin, qMax);
    final b = _randRange(bMin, bMax);
    final dividend = q * b;
    return MathQuestion(prompt: '$dividend ÷ $b', answer: '$q');
  }

  MathQuestion _genTableQuestion({
    required int minTable,
    required int maxTable,
    required int maxFactor,
  }) {
    final t = _randRange(minTable, maxTable);
    final f = _randRange(2, maxFactor);
    return MathQuestion(prompt: '$t × $f', answer: '${t * f}');
  }

  MathQuestion _genAddSub(DifficultyLevel d) {
    if (d == DifficultyLevel.easy || d == DifficultyLevel.medium) {
      return _rng.nextBool() ? _genAddition(d) : _genSubtraction(d);
    }
    final (minV, maxV) = switch (d) {
      DifficultyLevel.hard => (12, 85),
      DifficultyLevel.challenging => (25, 190),
      DifficultyLevel.expert => (50, 420),
      _ => (5, 30),
    };
    final a = _randRange(minV, maxV);
    final b = _randRange(minV, maxV);
    final c = _randRange(minV ~/ 2, (a + b) - 2);
    if (_rng.nextBool()) {
      return MathQuestion(prompt: '$a + $b − $c', answer: '${a + b - c}');
    }
    final big = max(a, b) + 15;
    final small = min(a, b);
    final addBack = _randRange(minV, maxV);
    return MathQuestion(
      prompt: '$big − $small + $addBack',
      answer: '${big - small + addBack}',
    );
  }

  MathQuestion _genMultDiv(DifficultyLevel d) {
    if (d == DifficultyLevel.easy || d == DifficultyLevel.medium) {
      return _rng.nextBool() ? _genMultiplication(d) : _genDivision(d);
    }
    final factorMax = switch (d) {
      DifficultyLevel.hard => 12,
      DifficultyLevel.challenging => 18,
      DifficultyLevel.expert => 25,
      _ => 9,
    };
    if (_rng.nextBool()) {
      // (a * b) ÷ c where c divides a or b cleanly
      final c = _randRange(2, factorMax);
      final k = _randRange(2, factorMax);
      final a = c * _randRange(1, 5);
      final product = a * k;
      return MathQuestion(prompt: '$a × $k ÷ $c', answer: '${product ~/ c}');
    }
    final q = _randRange(2, factorMax);
    final b = _randRange(2, 12);
    final dividend = q * b;
    final m = _randRange(2, factorMax);
    return MathQuestion(prompt: '$dividend ÷ $b × $m', answer: '${q * m}');
  }

  MathQuestion _genMixed(DifficultyLevel d) {
    final opRoll = _rng.nextInt(5);
    if (d == DifficultyLevel.easy ||
        d == DifficultyLevel.medium ||
        opRoll < 3) {
      return switch (_rng.nextInt(4)) {
        0 => _genAddition(d),
        1 => _genSubtraction(d),
        2 => _genMultiplication(d),
        _ => _genDivision(d),
      };
    }

    // Order of operations expressions for Hard+
    final m1 = _randRange(3, d == DifficultyLevel.expert ? 19 : 12);
    final m2 = _randRange(3, d == DifficultyLevel.expert ? 16 : 12);
    final c = _randRange(4, d == DifficultyLevel.expert ? 95 : 40);
    if (_rng.nextBool()) {
      return MathQuestion(prompt: '$m1 × $m2 + $c', answer: '${m1 * m2 + c}');
    }
    final prod = m1 * m2;
    final sub = _randRange(2, max(2, prod - 1));
    return MathQuestion(prompt: '$m1 × $m2 − $sub', answer: '${prod - sub}');
  }

  MathQuestion _genSqRoot(DifficultyLevel d) {
    final (minRoot, maxRoot) = switch (d) {
      DifficultyLevel.easy => (2, 10),
      DifficultyLevel.medium => (3, 15),
      DifficultyLevel.hard => (6, 25),
      DifficultyLevel.challenging => (10, 40),
      DifficultyLevel.expert => (12, 70),
    };
    final root = _randRange(minRoot, maxRoot);
    final square = root * root;
    final meta = SkillCatalog.metaFor(SkillNodeId.sqRoots);
    return MathQuestion(
      prompt: '√$square',
      answer: '$root',
      skillNodeId: SkillNodeId.sqRoots,
      complexityElo: meta.baseElo + (root > 15 ? 120 : 0),
      targetLatencyMs: meta.targetLatencyMs,
      itemKey: root <= 30 ? 'sqrt_$root' : null,
    );
  }

  MathQuestion _genCubeRoot(DifficultyLevel d) {
    final (minRoot, maxRoot) = switch (d) {
      DifficultyLevel.easy => (2, 5),
      DifficultyLevel.medium => (2, 9),
      DifficultyLevel.hard => (4, 12),
      DifficultyLevel.challenging => (6, 16),
      DifficultyLevel.expert => (8, 22),
    };
    final root = _randRange(minRoot, maxRoot);
    final cube = root * root * root;
    final meta = SkillCatalog.metaFor(SkillNodeId.cubeRoots);
    return MathQuestion(
      prompt: '³√$cube',
      answer: '$root',
      skillNodeId: SkillNodeId.cubeRoots,
      complexityElo: meta.baseElo + (root > 9 ? 110 : 0),
      targetLatencyMs: meta.targetLatencyMs,
      itemKey: root <= 15 ? 'cbrt_$root' : null,
    );
  }

  MathQuestion _genExponents(DifficultyLevel d) {
    const sup = {2: '²', 3: '³', 4: '⁴', 5: '⁵'};
    late int base;
    late int exp;
    switch (d) {
      case DifficultyLevel.easy:
        exp = 2;
        base = _randRange(2, 10);
      case DifficultyLevel.medium:
        exp = _rng.nextInt(3) == 0 ? 3 : 2;
        base = exp == 3 ? _randRange(2, 5) : _randRange(3, 15);
      case DifficultyLevel.hard:
        exp = _rng.nextInt(3) == 0 ? 3 : 2;
        base = exp == 3 ? _randRange(2, 8) : _randRange(5, 22);
      case DifficultyLevel.challenging:
        final roll = _rng.nextInt(5);
        if (roll == 0) {
          exp = 4;
          base = _randRange(2, 5);
        } else if (roll <= 2) {
          exp = 3;
          base = _randRange(3, 11);
        } else {
          exp = 2;
          base = _randRange(11, 32);
        }
      case DifficultyLevel.expert:
        final roll = _rng.nextInt(5);
        if (roll == 0) {
          exp = 5;
          base = _randRange(2, 4);
        } else if (roll == 1) {
          exp = 4;
          base = _randRange(3, 7);
        } else if (roll == 2) {
          exp = 3;
          base = _randRange(6, 15);
        } else {
          exp = 2;
          base = _randRange(15, 45);
        }
    }
    var val = 1;
    for (var i = 0; i < exp; i++) {
      val *= base;
    }
    final SkillNodeId node;
    String? itemKey;
    if (exp == 2 && base <= 15) {
      node = SkillNodeId.squares1to15;
      itemKey = 'sq_$base';
    } else if (exp == 2) {
      node = SkillNodeId.squares16to30;
      if (base <= 30) itemKey = 'sq_$base';
    } else {
      node = SkillNodeId.cubes1to15;
      if (exp == 3 && base <= 15) itemKey = 'cb_$base';
    }
    final meta = SkillCatalog.metaFor(node);
    return MathQuestion(
      prompt: '$base${sup[exp]}',
      answer: '$val',
      skillNodeId: node,
      complexityElo: meta.baseElo + (base > 15 ? 80 : 0),
      targetLatencyMs: meta.targetLatencyMs,
      itemKey: itemKey,
    );
  }

  MathQuestion _genMissingNumber(DifficultyLevel d) {
    final op = _rng.nextInt(4);
    final (minV, maxV) = switch (d) {
      DifficultyLevel.easy => (2, 15),
      DifficultyLevel.medium => (8, 45),
      DifficultyLevel.hard => (12, 90),
      DifficultyLevel.challenging => (20, 180),
      DifficultyLevel.expert => (35, 350),
    };
    switch (op) {
      case 0:
        final x = _randRange(minV, maxV);
        final b = _randRange(minV, maxV);
        final sum = x + b;
        return _rng.nextBool()
            ? MathQuestion(prompt: '? + $b = $sum', answer: '$x')
            : MathQuestion(prompt: '$b + ? = $sum', answer: '$x');
      case 1:
        final x = _randRange(minV, maxV);
        final b = _randRange(minV, maxV);
        final start = x + b;
        return MathQuestion(prompt: '$start − ? = $b', answer: '$x');
      case 2:
        final aMax = switch (d) {
          DifficultyLevel.easy => 9,
          DifficultyLevel.medium => 12,
          DifficultyLevel.hard => 18,
          DifficultyLevel.challenging => 24,
          DifficultyLevel.expert => 35,
        };
        final x = _randRange(2, aMax);
        final b = _randRange(2, aMax);
        return MathQuestion(prompt: '$b × ? = ${b * x}', answer: '$x');
      default:
        final aMax = switch (d) {
          DifficultyLevel.easy => 9,
          DifficultyLevel.medium => 12,
          DifficultyLevel.hard => 18,
          DifficultyLevel.challenging => 25,
          DifficultyLevel.expert => 35,
        };
        final q = _randRange(2, aMax);
        final x = _randRange(2, 15);
        return MathQuestion(prompt: '${q * x} ÷ ? = $q', answer: '$x');
    }
  }

  MathQuestion _genFracToPercent(DifficultyLevel d) {
    final easyPairs = <(String, String)>[
      ('1/2', '50'),
      ('1/4', '25'),
      ('3/4', '75'),
      ('1/5', '20'),
      ('2/5', '40'),
      ('3/5', '60'),
      ('4/5', '80'),
      ('1/10', '10'),
      ('3/10', '30'),
      ('7/10', '70'),
      ('9/10', '90'),
    ];
    final mediumPairs = <(String, String)>[
      ...easyPairs,
      ('1/20', '5'),
      ('3/20', '15'),
      ('7/20', '35'),
      ('9/20', '45'),
      ('11/20', '55'),
      ('13/20', '65'),
      ('1/25', '4'),
      ('2/25', '8'),
      ('3/25', '12'),
      ('6/25', '24'),
      ('7/25', '28'),
      ('12/25', '48'),
    ];
    final hardPairs = <(String, String)>[
      ...mediumPairs,
      ('1/8', '12.5'),
      ('3/8', '37.5'),
      ('5/8', '62.5'),
      ('7/8', '87.5'),
      ('1/50', '2'),
      ('3/50', '6'),
      ('17/50', '34'),
      ('19/50', '38'),
      ('23/50', '46'),
    ];
    final challengingPairs = <(String, String)>[
      ('6/12', '50'),
      ('9/15', '60'),
      ('12/16', '75'),
      ('14/35', '40'),
      ('6/24', '25'),
      ('18/45', '40'),
      ('21/30', '70'),
      ('16/40', '40'),
      ('15/60', '25'),
      ('27/45', '60'),
      ('3/8', '37.5'),
      ('5/8', '62.5'),
    ];
    final expertPairs = <(String, String)>[
      ...challengingPairs,
      ('1/40', '2.5'),
      ('3/40', '7.5'),
      ('7/40', '17.5'),
      ('9/40', '22.5'),
      ('18/24', '75'),
      ('28/35', '80'),
      ('9/8', '112.5'),
      ('5/4', '125'),
      ('3/2', '150'),
      ('14/16', '87.5'),
    ];

    final pool = switch (d) {
      DifficultyLevel.easy => easyPairs,
      DifficultyLevel.medium => mediumPairs,
      DifficultyLevel.hard => hardPairs,
      DifficultyLevel.challenging => challengingPairs,
      DifficultyLevel.expert => expertPairs,
    };

    final pair = pool[_rng.nextInt(pool.length)];
    final isDecimal = pair.$2.contains('.');
    return MathQuestion(
      prompt: pair.$1,
      answer: pair.$2,
      inputType: isDecimal ? AnswerInputType.decimal : AnswerInputType.integer,
      suffixSymbol: '%',
    );
  }

  MathQuestion _genPercentToFrac(DifficultyLevel d) {
    final easyPairs = <(String, String)>[
      ('50%', '1/2'),
      ('25%', '1/4'),
      ('75%', '3/4'),
      ('20%', '1/5'),
      ('40%', '2/5'),
      ('60%', '3/5'),
      ('80%', '4/5'),
      ('10%', '1/10'),
      ('30%', '3/10'),
      ('70%', '7/10'),
      ('90%', '9/10'),
    ];
    final mediumPairs = <(String, String)>[
      ...easyPairs,
      ('5%', '1/20'),
      ('15%', '3/20'),
      ('35%', '7/20'),
      ('45%', '9/20'),
      ('55%', '11/20'),
      ('65%', '13/20'),
      ('85%', '17/20'),
      ('4%', '1/25'),
      ('8%', '2/25'),
      ('12%', '3/25'),
      ('16%', '4/25'),
      ('24%', '6/25'),
      ('28%', '7/25'),
    ];
    final hardPairs = <(String, String)>[
      ...mediumPairs,
      ('12.5%', '1/8'),
      ('37.5%', '3/8'),
      ('62.5%', '5/8'),
      ('87.5%', '7/8'),
      ('2%', '1/50'),
      ('6%', '3/50'),
      ('14%', '7/50'),
      ('38%', '19/50'),
    ];
    final expertPairs = <(String, String)>[
      ...hardPairs,
      ('2.5%', '1/40'),
      ('7.5%', '3/40'),
      ('17.5%', '7/40'),
      ('22.5%', '9/40'),
      ('125%', '5/4'),
      ('150%', '3/2'),
      ('36%', '9/25'),
      ('64%', '16/25'),
      ('95%', '19/20'),
    ];

    final pool = switch (d) {
      DifficultyLevel.easy => easyPairs,
      DifficultyLevel.medium => mediumPairs,
      DifficultyLevel.hard => hardPairs,
      DifficultyLevel.challenging => hardPairs,
      DifficultyLevel.expert => expertPairs,
    };
    final pair = pool[_rng.nextInt(pool.length)];
    return MathQuestion(
      prompt: pair.$1,
      answer: pair.$2,
      inputType: AnswerInputType.fraction,
    );
  }

  MathQuestion _genPercentOfNum(DifficultyLevel d) {
    final pctChoices = switch (d) {
      DifficultyLevel.easy => [10, 20, 25, 50],
      DifficultyLevel.medium => [10, 15, 20, 25, 30, 40, 50, 75],
      DifficultyLevel.hard => [5, 15, 20, 25, 30, 35, 45, 60, 75, 80],
      DifficultyLevel.challenging => [12, 15, 18, 24, 35, 45, 55, 65, 85],
      DifficultyLevel.expert => [8, 12, 15, 16, 22, 35, 45, 65, 72, 85, 95],
    };

    // Pick base so pct * base / 100 is always an exact integer!
    final pct = pctChoices[_rng.nextInt(pctChoices.length)];
    final g = _gcd(pct, 100);
    final step = 100 ~/ g; // Base must be multiple of `step`
    final multMax = switch (d) {
      DifficultyLevel.easy => max(2, 120 ~/ step),
      DifficultyLevel.medium => max(3, 240 ~/ step),
      DifficultyLevel.hard => max(4, 420 ~/ step),
      DifficultyLevel.challenging => max(4, 650 ~/ step),
      DifficultyLevel.expert => max(5, 950 ~/ step),
    };
    final mult = _randRange(1, multMax);
    final base = step * mult;
    final result = (pct * base) ~/ 100;
    return MathQuestion(prompt: '$pct% × $base', answer: '$result');
  }

  MathQuestion _genMemory(DifficultyLevel d) {
    final stepCount = switch (d) {
      DifficultyLevel.easy => 3,
      DifficultyLevel.medium => 4,
      DifficultyLevel.hard => 4,
      DifficultyLevel.challenging => 5,
      DifficultyLevel.expert => 6,
    };
    final maxNum = switch (d) {
      DifficultyLevel.easy => 12,
      DifficultyLevel.medium => 25,
      DifficultyLevel.hard => 45,
      DifficultyLevel.challenging => 65,
      DifficultyLevel.expert => 95,
    };

    var running = _randRange(4, maxNum);
    final steps = <String>['$running'];

    for (var i = 1; i < stepCount; i++) {
      final allowMul = d != DifficultyLevel.easy && running <= 35;
      final roll = allowMul ? _rng.nextInt(3) : _rng.nextInt(2);
      if (roll == 2) {
        final factor = _randRange(2, d == DifficultyLevel.expert ? 5 : 3);
        running *= factor;
        steps.add('× $factor');
      } else if (roll == 1 && running > 6) {
        final sub = _randRange(2, min(maxNum, running - 1));
        running -= sub;
        steps.add('− $sub');
      } else {
        final add = _randRange(2, maxNum);
        running += add;
        steps.add('+ $add');
      }
    }

    return MathQuestion(
      prompt: steps.join(' '),
      answer: '$running',
      memorySteps: steps,
    );
  }

  MathQuestion _genCustom(CustomWorkoutConfig config) {
    final ops = config.operations.isEmpty
        ? [CustomOperation.add]
        : config.operations.toList();
    final op = ops[_rng.nextInt(ops.length)];
    final low = max(1, min(config.minOperand, config.maxOperand));
    final high = max(low + 1, config.maxOperand);

    switch (op) {
      case CustomOperation.add:
        final a = _randRange(low, high);
        final b = _randRange(low, high);
        return MathQuestion(prompt: '$a + $b', answer: '${a + b}');
      case CustomOperation.subtract:
        final a = _randRange(low + 1, high);
        final b = _randRange(low, a);
        return MathQuestion(prompt: '$a − $b', answer: '${a - b}');
      case CustomOperation.multiply:
        final a = _randRange(low, high);
        final b = _randRange(low, min(high, 50));
        return MathQuestion(prompt: '$a × $b', answer: '${a * b}');
      case CustomOperation.divide:
        final divisor = _randRange(max(2, low), min(high, 25));
        final q = _randRange(max(2, low), min(high, 40));
        return MathQuestion(prompt: '${divisor * q} ÷ $divisor', answer: '$q');
      case CustomOperation.sqRoot:
        final r = _randRange(max(2, min(low, 15)), min(max(12, high), 60));
        return MathQuestion(prompt: '√${r * r}', answer: '$r');
      case CustomOperation.exponents:
        final base = _randRange(max(2, min(low, 12)), min(max(10, high), 30));
        return MathQuestion(prompt: '$base²', answer: '${base * base}');
      case CustomOperation.percentOfNum:
        const pcts = [10, 15, 20, 25, 30, 40, 50, 75];
        final pct = pcts[_rng.nextInt(pcts.length)];
        final g = _gcd(pct, 100);
        final step = 100 ~/ g;
        final mult = _randRange(1, max(2, high ~/ step));
        final base = step * mult;
        return MathQuestion(
          prompt: '$pct% × $base',
          answer: '${(pct * base) ~/ 100}',
        );
    }
  }

  int _gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }
}
