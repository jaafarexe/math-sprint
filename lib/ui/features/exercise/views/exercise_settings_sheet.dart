import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/ui/core/l10n/app_strings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';

class ExerciseSettingsSheet extends StatefulWidget {
  const ExerciseSettingsSheet({
    super.key,
    required this.modeId,
    required this.initialSettings,
    required this.strings,
  });

  final ExerciseModeId modeId;
  final ExerciseSettings initialSettings;
  final AppStrings strings;

  @override
  State<ExerciseSettingsSheet> createState() => _ExerciseSettingsSheetState();
}

class _ExerciseSettingsSheetState extends State<ExerciseSettingsSheet> {
  late ExerciseSettings _draft;

  static const List<int> _questionOptions = [10, 20, 30, 40, 50, 60];
  static const List<int> _timeOptions = [30, 60, 120];

  @override
  void initState() {
    super.initState();
    _draft = widget.initialSettings;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.strings;
    final isTimeAttack = widget.modeId == ExerciseModeId.timeAttack;
    final isMemory = widget.modeId == ExerciseModeId.memory;

    return Container(
      decoration: BoxDecoration(
        color: p.scaffoldBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                s.exerciseSettings,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 18),

              if (isTimeAttack) ...[
                Text(
                  s.timeAttackSecondsLabel,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < _timeOptions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _OptionPill(
                          label: '${_timeOptions[i]}s',
                          selected: _draft.timeAttackSeconds == _timeOptions[i],
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              timeAttackSeconds: _timeOptions[i],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ] else ...[
                Text(
                  s.questions,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.35,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final q in _questionOptions)
                      _OptionPill(
                        label: '$q',
                        selected: _draft.questionCount == q,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(questionCount: q),
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 18),
              Text(
                s.difficulty,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.35,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final level in DifficultyLevel.values)
                    _OptionPill(
                      label: s.difficultyLabel(level),
                      selected: _draft.difficulty == level,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(difficulty: level),
                      ),
                    ),
                ],
              ),

              if (isMemory) ...[
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.memorySpeed,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      '${_draft.memoryFlashMs} ms',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _draft.memoryFlashMs.toDouble(),
                  min: 450,
                  max: 1500,
                  divisions: 7,
                  activeColor: p.accent,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(memoryFlashMs: v.round()),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              Text(
                s.ifYouAnswerWrong,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _OptionPill(
                      icon: Icons.refresh_rounded,
                      label: s.retry,
                      selected:
                          _draft.wrongBehavior == WrongAnswerBehavior.retry,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          wrongBehavior: WrongAnswerBehavior.retry,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OptionPill(
                      icon: Icons.redo_rounded,
                      label: s.moveOn,
                      selected:
                          _draft.wrongBehavior == WrongAnswerBehavior.moveOn,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          wrongBehavior: WrongAnswerBehavior.moveOn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _draft.wrongBehavior == WrongAnswerBehavior.retry
                    ? s.retryHint
                    : s.moveOnHint,
                style: TextStyle(
                  fontSize: 12.5,
                  color: p.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.of(context).pop(_draft),
                child: Text(
                  s.done,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: selected ? p.accent : p.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: selected ? null : Border.all(color: p.cardBorder, width: 1),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: selected ? p.onAccent : p.accent,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? p.onAccent : p.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
