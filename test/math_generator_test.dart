import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/data/services/math_generator_service.dart';
import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';

void main() {
  group('MathGeneratorService', () {
    final generator = MathGeneratorService(random: Random(42));

    test(
      'generates valid exact questions across all modes and difficulties',
      () {
        for (final meta in ExerciseCatalog.allModes) {
          for (final diff in DifficultyLevel.values) {
            final questions = generator.generateSession(
              modeId: meta.id,
              settings: ExerciseSettings(questionCount: 12, difficulty: diff),
              customConfig: const CustomWorkoutConfig(
                operations: {
                  CustomOperation.add,
                  CustomOperation.subtract,
                  CustomOperation.multiply,
                  CustomOperation.divide,
                  CustomOperation.sqRoot,
                  CustomOperation.exponents,
                  CustomOperation.percentOfNum,
                },
                minOperand: 2,
                maxOperand: 80,
                questionCount: 12,
              ),
              tableMin: 13,
              tableMax: 50,
              tableMaxFactor: 20,
            );

            expect(
              questions.length,
              meta.id == ExerciseModeId.daily ? 12 : 12,
              reason: 'Failed count for ${meta.id} / $diff',
            );

            for (final q in questions) {
              expect(q.prompt.trim(), isNotEmpty);
              expect(q.answer.trim(), isNotEmpty);
              expect(q.isExactMatch(q.answer), isTrue);

              if (meta.id == ExerciseModeId.memory) {
                expect(q.memorySteps, isNotNull);
                expect(q.memorySteps!.length, greaterThanOrEqualTo(3));
              }
            }
          }
        }
      },
    );

    test('division always yields exact integer quotient', () {
      for (final diff in DifficultyLevel.values) {
        for (var i = 0; i < 40; i++) {
          final q = generator.generateSingle(
            modeId: ExerciseModeId.division,
            difficulty: diff,
          );
          final parts = q.prompt.split('÷');
          expect(parts.length, 2);
          final dividend = int.parse(parts[0].trim());
          final divisor = int.parse(parts[1].trim());
          final expected = int.parse(q.answer);
          expect(divisor, greaterThanOrEqualTo(2));
          expect(dividend % divisor, 0);
          expect(dividend ~/ divisor, expected);
        }
      }
    });

    test('tables supports range 1-50 up to x20', () {
      for (var i = 0; i < 50; i++) {
        final q = generator.generateSingle(
          modeId: ExerciseModeId.tables,
          difficulty: DifficultyLevel.medium,
          tableMin: 26,
          tableMax: 50,
          tableMaxFactor: 20,
        );
        final parts = q.prompt.split('×');
        final a = int.parse(parts[0].trim());
        final b = int.parse(parts[1].trim());
        expect(a, inInclusiveRange(26, 50));
        expect(b, inInclusiveRange(2, 20));
        expect(int.parse(q.answer), a * b);
      }
    });
  });
}
