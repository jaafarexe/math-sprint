import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class CustomModeScreen extends StatefulWidget {
  const CustomModeScreen({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  State<CustomModeScreen> createState() => _CustomModeScreenState();
}

class _CustomModeScreenState extends State<CustomModeScreen> {
  late CustomWorkoutConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.homeViewModel.customConfig;
  }

  String _opLabel(CustomOperation op, bool ar) {
    return switch (op) {
      CustomOperation.add => ar ? '+ جمع' : '+ Add',
      CustomOperation.subtract => ar ? '− طرح' : '− Sub',
      CustomOperation.multiply => ar ? '× ضرب' : '× Mul',
      CustomOperation.divide => ar ? '÷ قسمة' : '÷ Div',
      CustomOperation.sqRoot => ar ? '√x جذر' : '√x Root',
      CustomOperation.exponents => ar ? 'x² أسس' : 'x² Power',
      CustomOperation.percentOfNum => ar ? '% نسبة' : '% Percent',
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.homeViewModel.strings;
    final ar = s.isArabic;

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: LiquidAmbientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                    child: Row(
                      children: [
                        SoftBackButton(
                          onTap: () => Navigator.of(context).pop(),
                          tooltip: s.back,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            s.customBuilderTitle,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                      children: [
                        Text(
                          s.selectOperations,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final op in CustomOperation.values)
                              FilterChip(
                                selected: _config.operations.contains(op),
                                label: Text(_opLabel(op, ar)),
                                selectedColor: p.accent,
                                backgroundColor: p.useLiquidGlass
                                    ? p.glassBg
                                    : p.cardBg,
                                checkmarkColor: p.onAccent,
                                labelStyle: TextStyle(
                                  color: _config.operations.contains(op)
                                      ? p.onAccent
                                      : p.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(color: p.cardBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                onSelected: (selected) {
                                  final next = Set<CustomOperation>.from(
                                    _config.operations,
                                  );
                                  if (selected) {
                                    next.add(op);
                                  } else if (next.length > 1) {
                                    next.remove(op);
                                  }
                                  setState(
                                    () => _config = _config.copyWith(
                                      operations: next,
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),

                        const SizedBox(height: 22),
                        Text(
                          s.numberRange,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        LiquidGlassSurface(
                          borderRadius: 22,
                          blurSigma: 16,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${s.minLabel}: ${_config.minOperand}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${s.maxLabel}: ${_config.maxOperand}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: p.accent,
                                    ),
                                  ),
                                ],
                              ),
                              RangeSlider(
                                values: RangeValues(
                                  _config.minOperand.toDouble(),
                                  _config.maxOperand.toDouble(),
                                ),
                                min: 1,
                                max: 500,
                                activeColor: p.accent,
                                onChanged: (rv) {
                                  final minV = rv.start.round();
                                  final maxV = rv.end.round().clamp(
                                    minV + 1,
                                    500,
                                  );
                                  setState(
                                    () => _config = _config.copyWith(
                                      minOperand: minV,
                                      maxOperand: maxV,
                                    ),
                                  );
                                },
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  for (final preset in const [
                                    (2, 20),
                                    (5, 50),
                                    (10, 99),
                                    (25, 250),
                                  ])
                                    ActionChip(
                                      label: Text('${preset.$1}–${preset.$2}'),
                                      onPressed: () => setState(
                                        () => _config = _config.copyWith(
                                          minOperand: preset.$1,
                                          maxOperand: preset.$2,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),
                        Text(
                          s.modeType,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _ModeChoiceCard(
                                title: s.fixedQuestionsMode,
                                selected: !_config.isTimeAttack,
                                onTap: () => setState(
                                  () => _config = _config.copyWith(
                                    isTimeAttack: false,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ModeChoiceCard(
                                title: s.modeTitle(ExerciseModeId.timeAttack),
                                selected: _config.isTimeAttack,
                                onTap: () => setState(
                                  () => _config = _config.copyWith(
                                    isTimeAttack: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (!_config.isTimeAttack)
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final count in const [10, 20, 30, 50, 100])
                                ChoiceChip(
                                  label: Text('$count'),
                                  selected: _config.questionCount == count,
                                  selectedColor: p.accent,
                                  labelStyle: TextStyle(
                                    color: _config.questionCount == count
                                        ? p.onAccent
                                        : p.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(
                                    () => _config = _config.copyWith(
                                      questionCount: count,
                                    ),
                                  ),
                                ),
                            ],
                          )
                        else
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final sec in const [30, 60, 120])
                                ChoiceChip(
                                  label: Text('${sec}s'),
                                  selected: _config.timeAttackSeconds == sec,
                                  selectedColor: p.accent,
                                  labelStyle: TextStyle(
                                    color: _config.timeAttackSeconds == sec
                                        ? p.onAccent
                                        : p.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) => setState(
                                    () => _config = _config.copyWith(
                                      timeAttackSeconds: sec,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                        const SizedBox(height: 20),
                        Text(
                          s.ifYouAnswerWrong,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _ModeChoiceCard(
                                title: s.retry,
                                selected:
                                    _config.wrongBehavior ==
                                    WrongAnswerBehavior.retry,
                                onTap: () => setState(
                                  () => _config = _config.copyWith(
                                    wrongBehavior: WrongAnswerBehavior.retry,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ModeChoiceCard(
                                title: s.moveOn,
                                selected:
                                    _config.wrongBehavior ==
                                    WrongAnswerBehavior.moveOn,
                                onTap: () => setState(
                                  () => _config = _config.copyWith(
                                    wrongBehavior: WrongAnswerBehavior.moveOn,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.onAccent,
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () async {
                        await widget.homeViewModel.updateCustomConfig(_config);
                        if (!context.mounted) return;
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ArenaScreen(
                              modeId: ExerciseModeId.custom,
                              homeViewModel: widget.homeViewModel,
                              customConfig: _config,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        s.startCustom,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _ModeChoiceCard extends StatelessWidget {
  const _ModeChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LiquidSpringPressable(
      pressedScale: 0.96,
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 16,
        blurSigma: 12,
        tintColor: selected ? p.accent : null,
        borderColor: selected ? Colors.white.withValues(alpha: 0.24) : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? p.onAccent : p.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
