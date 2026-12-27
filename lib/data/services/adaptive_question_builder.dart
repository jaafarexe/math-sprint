import 'dart:math';

import 'package:math_sprint/data/services/adaptive_training_engine.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';

class AdaptiveQuestionBuilder {
  AdaptiveQuestionBuilder({
    required this._engine,
    Random? random,
  }) : _rng = random ?? Random();

  final AdaptiveTrainingEngine _engine;
  final Random _rng;

  int _rand(int min, int max) {
    if (max <= min) return min;
    return min + _rng.nextInt(max - min + 1);
  }

  /// Counts occurrences of digits that slow mental recall (7, 8, 9).
  int _heavyDigitBonus(List<int> nums) {
    var bonus = 0;
    for (final n in nums) {
      for (final ch in n.abs().toString().split('')) {
        if (ch == '7' || ch == '8' || ch == '9') bonus += 25;
      }
    }
    return bonus;
  }

  /// Builds a complete 3-phase structured session for a given 30-day plan day.
  List<MathQuestion> buildPlanDaySession({
    required TrainingDaySpec daySpec,
    required AdaptiveProfile profile,
    DateTime? now,
  }) {
    final queuePlan = _engine.buildDayQueuePlan(
      daySpec: daySpec,
      profile: profile,
      now: now,
    );

    final questions = <MathQuestion>[];
    String? prevPrompt;

    for (final (nodeId, phase) in queuePlan) {
      // Overload phase stretches target Elo up by ~10% (+110 Elo points).
      final targetElo = phase == SessionPhase.overload
          ? profile.globalElo + 110
          : phase == SessionPhase.warmUp
          ? max(780, profile.globalElo - 160)
          : profile.globalElo;

      late MathQuestion q;
      for (var attempt = 0; attempt < 12; attempt++) {
        q = generateForNode(
          nodeId,
          targetElo: targetElo,
          profile: profile,
          phase: phase,
          dayTargetMs: daySpec.targetAvgMs,
          now: now,
        );
        if (q.prompt != prevPrompt) break;
      }
      prevPrompt = q.prompt;
      questions.add(q);
    }
    return questions;
  }

  /// Builds a focused drill session targeting one specific SkillNodeId.
  List<MathQuestion> buildFocusedNodeSession({
    required SkillNodeId nodeId,
    required int count,
    required AdaptiveProfile profile,
    DateTime? now,
  }) {
    final questions = <MathQuestion>[];
    String? prevPrompt;
    final nodeElo = profile.statsFor(nodeId).elo;

    for (var i = 0; i < count; i++) {
      late MathQuestion q;
      for (var attempt = 0; attempt < 12; attempt++) {
        q = generateForNode(
          nodeId,
          targetElo: nodeElo,
          profile: profile,
          phase: SessionPhase.targeted,
          now: now,
        );
        if (q.prompt != prevPrompt) break;
      }
      prevPrompt = q.prompt;
      questions.add(q);
    }
    return questions;
  }

  /// Builds a Hybrid Sprint session combining two operations per expression.
  List<MathQuestion> buildHybridSprint({
    required int count,
    required AdaptiveProfile profile,
  }) {
    final questions = <MathQuestion>[];
    String? prevPrompt;
    for (var i = 0; i < count; i++) {
      late MathQuestion q;
      for (var attempt = 0; attempt < 10; attempt++) {
        q = _genHybrid(profile.globalElo + 60, SessionPhase.overload, null);
        if (q.prompt != prevPrompt) break;
      }
      prevPrompt = q.prompt;
      questions.add(q);
    }
    return questions;
  }

  MathQuestion generateForNode(
    SkillNodeId nodeId, {
    required int targetElo,
    required AdaptiveProfile profile,
    SessionPhase? phase,
    int? dayTargetMs,
    DateTime? now,
  }) {
    final meta = SkillCatalog.metaFor(nodeId);
    final nodeTargetMs = dayTargetMs != null
        ? ((meta.targetLatencyMs + dayTargetMs) ~/ 2)
        : meta.targetLatencyMs;

    return switch (nodeId) {
      SkillNodeId.addSubBasic => _genAddSubBasic(
        targetElo,
        phase,
        nodeTargetMs,
      ),
      SkillNodeId.addSubCarry => _genAddSubCarry(
        targetElo,
        phase,
        nodeTargetMs,
      ),
      SkillNodeId.mulTables => _genMulTables(targetElo, phase, nodeTargetMs),
      SkillNodeId.mul1x2 => _genMul1x2(targetElo, phase, nodeTargetMs),
      SkillNodeId.divExact => _genDivExact(targetElo, phase, nodeTargetMs),
      SkillNodeId.squares1to15 => _genSquares(
        minBase: 2,
        maxBase: 15,
        nodeId: nodeId,
        profile: profile,
        phase: phase,
        targetMs: nodeTargetMs,
        now: now,
      ),
      SkillNodeId.squares16to30 => _genSquares(
        minBase: 16,
        maxBase: 30,
        nodeId: nodeId,
        profile: profile,
        phase: phase,
        targetMs: nodeTargetMs,
        now: now,
      ),
      SkillNodeId.cubes1to15 => _genCubes(
        profile: profile,
        phase: phase,
        targetMs: nodeTargetMs,
        targetElo: targetElo,
        now: now,
      ),
      SkillNodeId.sqRoots => _genSqRoots(
        profile: profile,
        phase: phase,
        targetMs: nodeTargetMs,
        targetElo: targetElo,
        now: now,
      ),
      SkillNodeId.cubeRoots => _genCubeRoots(
        profile: profile,
        phase: phase,
        targetMs: nodeTargetMs,
        targetElo: targetElo,
        now: now,
      ),
      SkillNodeId.percentages => _genPercentages(
        targetElo,
        phase,
        nodeTargetMs,
      ),
      SkillNodeId.hybrid => _genHybrid(targetElo, phase, nodeTargetMs),
    };
  }

  MathQuestion _genAddSubBasic(
    int targetElo,
    SessionPhase? phase,
    int targetMs,
  ) {
    final upper = targetElo >= 1150 ? 29 : 19;
    final a = _rand(3, upper);
    final b = _rand(2, upper);
    final isAdd = _rng.nextBool();
    final elo = 840 + _heavyDigitBonus([a, b]) + (upper > 20 ? 60 : 0);

    if (isAdd) {
      return MathQuestion(
        prompt: '$a + $b',
        answer: '${a + b}',
        skillNodeId: SkillNodeId.addSubBasic,
        complexityElo: elo,
        targetLatencyMs: targetMs,
        phase: phase,
      );
    }
    final big = max(a, b) + _rand(2, 12);
    final small = min(a, b);
    return MathQuestion(
      prompt: '$big − $small',
      answer: '${big - small}',
      skillNodeId: SkillNodeId.addSubBasic,
      complexityElo: elo + 20,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  MathQuestion _genAddSubCarry(
    int targetElo,
    SessionPhase? phase,
    int targetMs,
  ) {
    final high = targetElo >= 1250
        ? 199
        : targetElo >= 1080
        ? 98
        : 79;
    // Guarantee carry or borrow across tens boundary
    int a = _rand(14, high);
    int b = _rand(14, high);
    final isAdd = _rng.nextBool();

    if (isAdd) {
      if ((a % 10) + (b % 10) < 10) {
        final unitA = _rand(5, 9);
        final unitB = _rand(max(5, 10 - unitA), 9);
        a = (a ~/ 10) * 10 + unitA;
        b = (b ~/ 10) * 10 + unitB;
      }
      final elo =
          990 + (high > 100 ? 110 : 40) + _heavyDigitBonus([a % 10, b % 10]);
      return MathQuestion(
        prompt: '$a + $b',
        answer: '${a + b}',
        skillNodeId: SkillNodeId.addSubCarry,
        complexityElo: elo,
        targetLatencyMs: targetMs,
        phase: phase,
      );
    }

    var big = max(a, b);
    var small = min(a, b);
    if (big - small < 10) big += 19;
    if ((big % 10) >= (small % 10)) {
      final unitBig = _rand(0, 4);
      final unitSmall = _rand(unitBig + 2, 9);
      big = (big ~/ 10) * 10 + unitBig;
      small = (small ~/ 10) * 10 + unitSmall;
      if (big <= small) big += 20;
    }
    final elo =
        1030 +
        (high > 100 ? 110 : 40) +
        _heavyDigitBonus([big % 10, small % 10]);
    return MathQuestion(
      prompt: '$big − $small',
      answer: '${big - small}',
      skillNodeId: SkillNodeId.addSubCarry,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  MathQuestion _genMulTables(int targetElo, SessionPhase? phase, int targetMs) {
    final maxF = targetElo >= 1150 ? 12 : 9;
    final a = _rand(2, maxF);
    final b = _rand(2, maxF);
    final elo = 850 + _heavyDigitBonus([a, b]) + (maxF > 9 ? 50 : 0);
    return MathQuestion(
      prompt: '$a × $b',
      answer: '${a * b}',
      skillNodeId: SkillNodeId.mulTables,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  MathQuestion _genMul1x2(int targetElo, SessionPhase? phase, int targetMs) {
    // Emphasize speed-slowing single digits (6, 7, 8, 9) as Elo climbs.
    final single = targetElo >= 1080
        ? [3, 4, 6, 7, 7, 8, 8, 9, 9][_rng.nextInt(9)]
        : _rand(3, 9);
    final twoMax = targetElo >= 1250
        ? 49
        : targetElo >= 1100
        ? 35
        : 24;
    final two = _rand(12, twoMax);
    final swap = _rng.nextBool();
    final prompt = swap ? '$single × $two' : '$two × $single';
    final elo = 1040 + (two > 25 ? 90 : 30) + _heavyDigitBonus([single, two]);

    return MathQuestion(
      prompt: prompt,
      answer: '${single * two}',
      skillNodeId: SkillNodeId.mul1x2,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  MathQuestion _genDivExact(int targetElo, SessionPhase? phase, int targetMs) {
    final divisorMax = targetElo >= 1200
        ? 16
        : targetElo >= 1050
        ? 12
        : 9;
    final qMax = targetElo >= 1200
        ? 29
        : targetElo >= 1050
        ? 18
        : 12;
    final divisor = _rand(3, divisorMax);
    final quotient = _rand(3, qMax);
    final dividend = divisor * quotient;
    final elo =
        960 +
        (dividend > 150 ? 110 : 40) +
        _heavyDigitBonus([divisor, quotient]);

    return MathQuestion(
      prompt: '$dividend ÷ $divisor',
      answer: '$quotient',
      skillNodeId: SkillNodeId.divExact,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  MathQuestion _genSquares({
    required int minBase,
    required int maxBase,
    required SkillNodeId nodeId,
    required AdaptiveProfile profile,
    SessionPhase? phase,
    required int targetMs,
    DateTime? now,
  }) {
    final candidates = [for (var i = minBase; i <= maxBase; i++) i];
    final base = _engine.pickAdaptiveItem<int>(
      items: candidates,
      keyOf: (n) => 'sq_$n',
      profile: profile,
      now: now,
    );
    final elo =
        (minBase >= 16 ? 1180 : 940) +
        (base - minBase) * 10 +
        _heavyDigitBonus([base]);
    return MathQuestion(
      prompt: '$base²',
      answer: '${base * base}',
      skillNodeId: nodeId,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
      itemKey: 'sq_$base',
    );
  }

  MathQuestion _genCubes({
    required AdaptiveProfile profile,
    SessionPhase? phase,
    required int targetMs,
    required int targetElo,
    DateTime? now,
  }) {
    final maxBase = targetElo >= 1220
        ? 15
        : targetElo >= 1060
        ? 12
        : 9;
    final candidates = [for (var i = 2; i <= maxBase; i++) i];
    final base = _engine.pickAdaptiveItem<int>(
      items: candidates,
      keyOf: (n) => 'cb_$n',
      profile: profile,
      now: now,
    );
    final elo = 1080 + base * 18 + _heavyDigitBonus([base]);
    return MathQuestion(
      prompt: '$base³',
      answer: '${base * base * base}',
      skillNodeId: SkillNodeId.cubes1to15,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
      itemKey: 'cb_$base',
    );
  }

  MathQuestion _genSqRoots({
    required AdaptiveProfile profile,
    SessionPhase? phase,
    required int targetMs,
    required int targetElo,
    DateTime? now,
  }) {
    final maxRoot = targetElo >= 1220
        ? 30
        : targetElo >= 1060
        ? 22
        : 15;
    final candidates = [for (var i = 2; i <= maxRoot; i++) i];
    final root = _engine.pickAdaptiveItem<int>(
      items: candidates,
      keyOf: (n) => 'sqrt_$n',
      profile: profile,
      now: now,
    );
    final elo = 960 + root * 14 + _heavyDigitBonus([root]);
    return MathQuestion(
      prompt: '√${root * root}',
      answer: '$root',
      skillNodeId: SkillNodeId.sqRoots,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
      itemKey: 'sqrt_$root',
    );
  }

  MathQuestion _genCubeRoots({
    required AdaptiveProfile profile,
    SessionPhase? phase,
    required int targetMs,
    required int targetElo,
    DateTime? now,
  }) {
    final maxRoot = targetElo >= 1220 ? 15 : 12;
    final candidates = [for (var i = 2; i <= maxRoot; i++) i];
    final root = _engine.pickAdaptiveItem<int>(
      items: candidates,
      keyOf: (n) => 'cbrt_$n',
      profile: profile,
      now: now,
    );
    final elo = 1100 + root * 18 + _heavyDigitBonus([root]);
    return MathQuestion(
      prompt: '³√${root * root * root}',
      answer: '$root',
      skillNodeId: SkillNodeId.cubeRoots,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
      itemKey: 'cbrt_$root',
    );
  }

  MathQuestion _genPercentages(
    int targetElo,
    SessionPhase? phase,
    int targetMs,
  ) {
    final pctChoices = targetElo >= 1200
        ? const [15, 20, 25, 35, 45, 60, 75, 80]
        : const [10, 15, 20, 25, 30, 40, 50, 75];
    final pct = pctChoices[_rng.nextInt(pctChoices.length)];
    final g = _gcd(pct, 100);
    final step = 100 ~/ g;
    final multMax = targetElo >= 1200
        ? max(4, 360 ~/ step)
        : max(3, 220 ~/ step);
    final base = step * _rand(1, multMax);
    final ans = (pct * base) ~/ 100;
    final elo = 1020 + (base > 150 ? 90 : 30) + _heavyDigitBonus([pct, base]);

    return MathQuestion(
      prompt: '$pct% × $base',
      answer: '$ans',
      skillNodeId: SkillNodeId.percentages,
      complexityElo: elo,
      targetLatencyMs: targetMs,
      phase: phase,
    );
  }

  /// Hybrid chains combining two operations (e.g., √144 + 8 × 7, 14² − 48 ÷ 6).
  MathQuestion _genHybrid(int targetElo, SessionPhase? phase, int? targetMs) {
    final effectiveTarget = targetMs ?? 3000;
    final pattern = _rng.nextInt(4);
    late String prompt;
    late int ans;

    switch (pattern) {
      case 0:
        final r = _rand(4, targetElo >= 1250 ? 20 : 14);
        final a = _rand(3, 9);
        final b = _rand(3, 9);
        prompt = '√${r * r} + $a × $b';
        ans = r + a * b;
      case 1:
        final base = _rand(4, targetElo >= 1250 ? 18 : 13);
        final d = _rand(2, 9);
        final q = _rand(2, 10);
        final sq = base * base;
        if (q < sq) {
          prompt = '$base² − ${d * q} ÷ $d';
          ans = sq - q;
        } else {
          prompt = '$base² + ${d * q} ÷ $d';
          ans = sq + q;
        }
      case 2:
        final r = _rand(2, targetElo >= 1250 ? 10 : 8);
        final a = _rand(4, 12);
        final b = _rand(2, 9);
        prompt = '³√${r * r * r} + $a × $b';
        ans = r + a * b;
      default:
        final a = _rand(5, 14);
        final b = _rand(3, 9);
        final r = _rand(3, 12);
        final sq = r * r;
        final prod = a * b;
        if (prod > r) {
          prompt = '$a × $b − √$sq';
          ans = prod - r;
        } else {
          prompt = '$a × $b + √$sq';
          ans = prod + r;
        }
    }

    return MathQuestion(
      prompt: prompt,
      answer: '$ans',
      skillNodeId: SkillNodeId.hybrid,
      complexityElo: max(1220, targetElo + 30),
      targetLatencyMs: effectiveTarget,
      phase: phase,
    );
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
