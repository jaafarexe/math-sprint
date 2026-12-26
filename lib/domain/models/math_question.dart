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
  });

  final String prompt;
  final String answer;
  final AnswerInputType inputType;
  final Set<String> acceptedAnswers;
  final String? secondaryLabel;
  final String? suffixSymbol;
  final List<String>? memorySteps;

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
      // Wait until the user entered a slash and at least as many chars as the answer.
      return trimmed.contains('/') &&
          !trimmed.endsWith('/') &&
          trimmed.length >= answer.length;
    }

    if (inputType == AnswerInputType.decimal) {
      final hasDot = trimmed.contains('.');
      if (hasDot && trimmed.endsWith('.')) return false;
      return trimmed.length >= answer.length;
    }

    // Integer: wait until typed length reaches expected answer length
    // unless the first character isn't even a prefix when auto-checking isn't desired;
    // waiting for exact length gives natural speed without premature false-errors!
    return trimmed.length >= answer.length;
  }
}
