import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/data/services/adaptive_question_builder.dart';
import 'package:math_sprint/data/services/adaptive_training_engine.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';

void main() {
  group('AdaptiveTrainingEngine', () {
    final engine = AdaptiveTrainingEngine(random: Random(7));

    test(
      'computes exact priority weight W = (T_actual/T_target)^2 * (1 + E)',
      () {
        // Exact target speed & correct => W = 1.0
        final wExact = engine.computePriorityWeight(
          actualMs: 2000,
          targetMs: 2000,
          isCorrect: true,
        );
        expect(wExact, closeTo(1.0, 0.001));

        // Double target speed & correct => W = 4.0
        final wSlow = engine.computePriorityWeight(
          actualMs: 4000,
          targetMs: 2000,
          isCorrect: true,
        );
        expect(wSlow, closeTo(4.0, 0.001));

        // Wrong answer at target speed => W = 1 * (1 + 1.5) = 2.5
        final wWrong = engine.computePriorityWeight(
          actualMs: 2000,
          targetMs: 2000,
          isCorrect: false,
        );
        expect(wWrong, closeTo(2.5, 0.001));

        // Clamped bounds [0.25, 12.0]
        expect(
          engine.computePriorityWeight(
            actualMs: 200,
            targetMs: 3000,
            isCorrect: true,
          ),
          0.25,
        );
        expect(
          engine.computePriorityWeight(
            actualMs: 20000,
            targetMs: 1000,
            isCorrect: false,
          ),
          12.0,
        );
      },
    );

    test('Dynamic Elo increases on fast correct and decreases on wrong', () {
      final up = engine.computeEloDelta(
        playerElo: 1000,
        questionElo: 1100,
        actualMs: 1200,
        targetMs: 2000,
        isCorrect: true,
      );
      final down = engine.computeEloDelta(
        playerElo: 1000,
        questionElo: 950,
        actualMs: 2000,
        targetMs: 2000,
        isCorrect: false,
      );
      expect(up, greaterThan(0));
      expect(down, lessThan(0));
    });

    test('Individual Item Matrix marks item mastered after 3 fast hits < 1.2s for 14 days', () {
      var profile = const AdaptiveProfile();
      const q = MathQuestion(
        prompt: '17²',
        answer: '289',
        skillNodeId: SkillNodeId.squares16to30,
        complexityElo: 1250,
        targetLatencyMs: 2000,
        itemKey: 'sq_17',
      );
      final t0 = DateTime(2026, 12, 27);

      for (var i = 0; i < 2; i++) {
        profile = engine
            .recordAnswer(
              profile: profile,
              question: q,
              actualMs: 950,
              isCorrect: true,
              thinkingMs: 520,
              typingMs: 430,
              avgInterKeyMs: 215,
              now: t0,
            )
            .profile;
        expect(profile.itemMastery['sq_17']!.mastered, isFalse);
      }

      // 3rd fast hit < 1200ms -> Mastered for 14 days!
      profile = engine
          .recordAnswer(
            profile: profile,
            question: q,
            actualMs: 980,
            isCorrect: true,
            thinkingMs: 540,
            typingMs: 440,
            avgInterKeyMs: 220,
            now: t0,
          )
          .profile;
      final item = profile.itemMastery['sq_17']!;
      expect(item.mastered, isTrue);
      expect(item.isDue(t0.add(const Duration(days: 7))), isFalse);
      expect(item.isDue(t0.add(const Duration(days: 14))), isTrue);

      // Wrong answer immediately resets mastery
      profile = engine
          .recordAnswer(
            profile: profile,
            question: q,
            actualMs: 1800,
            isCorrect: false,
            thinkingMs: 1200,
            typingMs: 600,
            avgInterKeyMs: 300,
            now: t0.add(const Duration(days: 14)),
          )
          .profile;
      expect(profile.itemMastery['sq_17']!.mastered, isFalse);
      expect(profile.itemMastery['sq_17']!.consecutiveFastHits, 0);
    });

    test('Bottleneck Analyzer diagnoses thinking vs typing correctly', () {
      const thinkingHeavy = BottleneckSnapshot(
        avgThinkingMs: 1900,
        avgTypingMs: 420,
        avgInterKeyMs: 210,
        sampleCount: 15,
      );
      expect(thinkingHeavy.primaryBottleneck, BottleneckType.thinking);

      const typingHeavy = BottleneckSnapshot(
        avgThinkingMs: 450,
        avgTypingMs: 980,
        avgInterKeyMs: 490,
        sampleCount: 15,
      );
      expect(typingHeavy.primaryBottleneck, BottleneckType.typing);

      const balanced = BottleneckSnapshot(
        avgThinkingMs: 800,
        avgTypingMs: 550,
        avgInterKeyMs: 275,
        sampleCount: 15,
      );
      expect(balanced.primaryBottleneck, BottleneckType.balanced);
    });

    test('30-day curriculum covers all 30 days with 20/60/20 phase split & tightening targets', () {
      expect(TrainingPlanCatalog.days.length, 30);
      expect(
        TrainingPlanCatalog.day(1).targetAvgMs,
        greaterThan(TrainingPlanCatalog.day(30).targetAvgMs),
      );

      final builder = AdaptiveQuestionBuilder(
        engine: engine,
        random: Random(11),
      );
      for (final day in TrainingPlanCatalog.days) {
        final session = builder.buildPlanDaySession(
          daySpec: day,
          profile: const AdaptiveProfile(),
        );
        expect(session.length, day.questionCount);
        expect(
          session.where((q) => q.phase == SessionPhase.warmUp).length,
          day.warmUpCount,
        );
        expect(
          session.where((q) => q.phase == SessionPhase.targeted).length,
          day.coreCount,
        );
        expect(
          session.where((q) => q.phase == SessionPhase.overload).length,
          day.overloadCount,
        );
        for (final q in session) {
          expect(q.prompt.trim(), isNotEmpty);
          expect(q.isExactMatch(q.answer), isTrue);
          expect(q.skillNodeId, isNotNull);
        }
      }
    });
  });
}
