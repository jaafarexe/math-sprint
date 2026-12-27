import 'package:math_sprint/domain/models/skill_node.dart';

enum AnswerInputType { integer, decimal, fraction }

class MathQuestion {
  const MathQuestion({
    required this.prompt,
    required this.answer,
    this.inputType = AnswerInputType.integer,
    this.acceptedAnswers = const {},
    this.secondaryLabel,
    this.suffixSymbol,
    this.memorySteps,
    this.skillNodeId,
    this.complexityElo = 1000,
    this.targetLatencyMs = 2000,
    this.phase,
    this.itemKey,
    this.isRetry = false,
  });

  final String prompt;
  final String answer;
  final AnswerInputType inputType;
  final Set<String> acceptedAnswers;
  final String? secondaryLabel;
  final String? suffixSymbol;
  final List<String>? memorySteps;

  /// v2.0 Adaptive engine metadata
  final SkillNodeId? skillNodeId;
  final int complexityElo;
  final int targetLatencyMs;
  final SessionPhase? phase;
  final String? itemKey;
  final bool isRetry;

  MathQuestion copyWith({
    SessionPhase? phase,
    bool? isRetry,
    int? targetLatencyMs,
  }) {
    return MathQuestion(
      prompt: prompt,
      answer: answer,
      inputType: inputType,
      acceptedAnswers: acceptedAnswers,
      secondaryLabel: secondaryLabel,
      suffixSymbol: suffixSymbol,
      memorySteps: memorySteps,
      skillNodeId: skillNodeId,
      complexityElo: complexityElo,
      targetLatencyMs: targetLatencyMs ?? this.targetLatencyMs,
      phase: phase ?? this.phase,
      itemKey: itemKey,
      isRetry: isRetry ?? this.isRetry,
    );
  }

  bool isExactMatch(String input) {
    final normalized = input.trim();
    if (normalized == answer) return true;
    return acceptedAnswers.contains(normalized);
  }

  /// Checks whether the user has typed at least the full target length (or
  /// cannot possibly be a valid prefix of the answer), so Retry/MoveOn triggers
  /// at full speed without interrupting multi-digit answers prematurely.
  bool isLengthCompleteOrInvalidPrefix(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return false;
    if (isExactMatch(trimmed)) return true;

    if (inputType == AnswerInputType.fraction) {
      return trimmed.contains('/') &&
          !trimmed.endsWith('/') &&
          trimmed.length >= answer.length;
    }

    if (inputType == AnswerInputType.decimal) {
      final hasDot = trimmed.contains('.');
      if (hasDot && trimmed.endsWith('.')) return false;
      return trimmed.length >= answer.length;
    }

    return trimmed.length >= answer.length;
  }
}
