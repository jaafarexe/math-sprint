import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/data/services/math_generator_service.dart';
import 'package:math_sprint/data/services/native_feedback_service.dart';
import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';
import 'package:math_sprint/ui/core/l10n/app_strings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/core/widgets/math_keypad.dart';
import 'package:math_sprint/ui/features/exercise/view_models/arena_view_model.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class ArenaScreen extends StatefulWidget {
  const ArenaScreen({
    super.key,
    required this.modeId,
    required this.homeViewModel,
    this.overrideSettings,
    this.customConfig,
    this.tableMin,
    this.tableMax,
    this.tableMaxFactor = 12,
    this.planDaySpec,
    this.focusNodeId,
  });

  final ExerciseModeId modeId;
  final HomeViewModel homeViewModel;
  final ExerciseSettings? overrideSettings;
  final CustomWorkoutConfig? customConfig;
  final int? tableMin;
  final int? tableMax;
  final int tableMaxFactor;
  final TrainingDaySpec? planDaySpec;
  final SkillNodeId? focusNodeId;

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  late final ArenaViewModel _arena;
  final FocusNode _keyboardFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _arena = ArenaViewModel(
      modeId: widget.modeId,
      settings:
          widget.overrideSettings ??
          widget.homeViewModel.settingsFor(widget.modeId),
      appSettings: widget.homeViewModel.appSettings,
      homeViewModel: widget.homeViewModel,
      generator: MathGeneratorService(),
      feedbackService: NativeFeedbackService(),
      customConfig: widget.customConfig,
      tableMin: widget.tableMin,
      tableMax: widget.tableMax,
      tableMaxFactor: widget.tableMaxFactor,
      planDaySpec: widget.planDaySpec,
      focusNodeId: widget.focusNodeId,
    )..start();
  }

  @override
  void dispose() {
    _keyboardFocus.dispose();
    _arena.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final char = event.character;

    if (char != null && RegExp(r'^[0-9./\-]$').hasMatch(char)) {
      _arena.appendChar(char);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _arena.backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _arena.submitManual();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _arena.clearInput();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_arena, widget.homeViewModel]),
      builder: (context, _) {
        final p = context.palette;
        final s = widget.homeViewModel.strings;

        if (_arena.isFinished) {
          return _ResultsView(
            arena: _arena,
            strings: s,
            onPlayAgain: _arena.start,
            onClose: () => Navigator.of(context).pop(),
          );
        }

        final q = _arena.currentQuestion;
        final totalQ = _arena.totalQuestions;
        final progress = _arena.isTimeAttack
            ? (_arena.displayClockMs / _arena.timeAttackTotalMs).clamp(0.0, 1.0)
            : (totalQ == 0
                  ? 0.0
                  : (_arena.currentIndex / totalQ).clamp(0.0, 1.0));

        final showManualSubmit =
            !widget.homeViewModel.appSettings.autoSubmit ||
            (q?.inputType == AnswerInputType.fraction);
        final isUrgent = _arena.isTimeAttack && _arena.displayClockMs < 10000;

        return Focus(
          focusNode: _keyboardFocus,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          child: Scaffold(
            backgroundColor: p.scaffoldBg,
            body: LiquidAmbientBackdrop(
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      children: [
                        // Top Header: Close, Counter, Live Timer, Sound toggle
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Row(
                            children: [
                              SoftSquareButton(
                                icon: Icons.close_rounded,
                                onTap: () => Navigator.of(context).pop(),
                                tooltip: s.cancel,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.modeTitle(widget.modeId),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        _arena.isTimeAttack
                                            ? '${s.solved}: ${_arena.solvedCount}'
                                            : '${_arena.currentIndex + 1} / $totalQ',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: p.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Live Liquid Glass Stopwatch
                              LiquidGlassSurface(
                                borderRadius: 15,
                                blurSigma: 14,
                                tintColor: isUrgent
                                    ? p.slowerRed.withValues(alpha: 0.16)
                                    : null,
                                borderColor: isUrgent
                                    ? p.slowerRed.withValues(alpha: 0.45)
                                    : null,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    s.formatDuration(_arena.displayClockMs),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: isUrgent ? p.slowerRed : p.accent,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SoftSquareButton(
                                icon:
                                    widget
                                        .homeViewModel
                                        .appSettings
                                        .soundsEnabled
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                onTap: () =>
                                    widget.homeViewModel.setSoundsEnabled(
                                      !widget
                                          .homeViewModel
                                          .appSettings
                                          .soundsEnabled,
                                    ),
                              ),
                            ],
                          ),
                        ),

                        // Progress indicator
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: p.cardBorder,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _arena.isTimeAttack &&
                                        _arena.displayClockMs < 10000
                                    ? p.slowerRed
                                    : p.accent,
                              ),
                            ),
                          ),
                        ),

                        // Question + Input Display
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: q == null
                                ? const SizedBox.shrink()
                                : _QuestionDisplay(
                                    question: q,
                                    arena: _arena,
                                    strings: s,
                                  ),
                          ),
                        ),

                        // Zero-latency numeric keypad
                        MathKeypad(
                          layout: widget.homeViewModel.appSettings.keypadLayout,
                          inputType: q?.inputType ?? AnswerInputType.integer,
                          showSubmitButton: showManualSubmit,
                          onDigit: _arena.appendChar,
                          onBackspace: _arena.backspace,
                          onClear: _arena.clearInput,
                          onSubmit: _arena.submitManual,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuestionDisplay extends StatelessWidget {
  const _QuestionDisplay({
    required this.question,
    required this.arena,
    required this.strings,
  });

  final MathQuestion question;
  final ArenaViewModel arena;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final borderColor = switch (arena.feedbackState) {
      ArenaFeedbackState.correct => p.fasterGreen,
      ArenaFeedbackState.wrong => p.slowerRed,
      ArenaFeedbackState.none => p.accent.withValues(alpha: 0.35),
    };

    final boxBg = switch (arena.feedbackState) {
      ArenaFeedbackState.correct => p.fasterGreen.withValues(alpha: 0.14),
      ArenaFeedbackState.wrong => p.slowerRed.withValues(alpha: 0.14),
      ArenaFeedbackState.none => p.cardBg,
    };

    final isMemory =
        question.memorySteps != null && question.memorySteps!.isNotEmpty;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (question.phase != null ||
            question.isRetry ||
            arena.isAdaptiveSession)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                if (question.phase != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: switch (question.phase!) {
                        SessionPhase.warmUp => p.fasterGreen.withValues(
                          alpha: 0.14,
                        ),
                        SessionPhase.targeted => p.accentSoft,
                        SessionPhase.overload => p.gold.withValues(alpha: 0.22),
                      },
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      strings.phaseLabel(question.phase!),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: switch (question.phase!) {
                          SessionPhase.warmUp => p.fasterGreen,
                          SessionPhase.targeted => p.accent,
                          SessionPhase.overload =>
                            p.isDark ? p.gold : const Color(0xFF8C6200),
                        },
                      ),
                    ),
                  ),
                if (question.isRetry)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.slowerRed.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      strings.retryBadge,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: p.slowerRed,
                      ),
                    ),
                  ),
                if (arena.isAdaptiveSession)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text(
                        arena.lastEloDelta == 0
                            ? 'Elo ${arena.liveElo}'
                            : 'Elo ${arena.liveElo} (${arena.lastEloDelta > 0 ? '+' : ''}${arena.lastEloDelta})',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: arena.lastEloDelta > 0
                              ? p.fasterGreen
                              : arena.lastEloDelta < 0
                              ? p.slowerRed
                              : p.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (isMemory) ...[
          _MemoryPromptView(
            steps: question.memorySteps!,
            visibleStepIndex: arena.memoryVisibleStepIndex,
            readyForInput: arena.memoryReadyForInput,
            strings: strings,
            onReplay: arena.replayMemorySequence,
          ),
        ] else ...[
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                question.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
          if (question.inputType == AnswerInputType.fraction) ...[
            const SizedBox(height: 8),
            Text(
              strings.simplifiedFracHint,
              style: TextStyle(
                fontSize: 13,
                color: p.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
        const SizedBox(height: 22),

        // Answer Pill Box — frosted glass surface with live accuracy rim
        AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: 244,
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient:
                p.useLiquidGlass &&
                    arena.feedbackState == ArenaFeedbackState.none
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        p.glassBg,
                        p.glassHighlight,
                        p.isDark ? 0.1 : 0.3,
                      )!,
                      p.glassBg,
                    ],
                  )
                : null,
            color:
                p.useLiquidGlass &&
                    arena.feedbackState == ArenaFeedbackState.none
                ? null
                : boxBg,
            border: Border.all(color: borderColor, width: 2.0),
            boxShadow: p.isOled
                ? null
                : [
                    BoxShadow(
                      color:
                          (arena.feedbackState == ArenaFeedbackState.correct
                                  ? p.fasterGreen
                                  : arena.feedbackState ==
                                        ArenaFeedbackState.wrong
                                  ? p.slowerRed
                                  : p.accent)
                              .withValues(alpha: p.isDark ? 0.22 : 0.10),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    arena.typedInput.isEmpty ? '?' : arena.typedInput,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: arena.typedInput.isEmpty
                          ? p.textSecondary.withValues(alpha: 0.45)
                          : switch (arena.feedbackState) {
                              ArenaFeedbackState.correct => p.fasterGreen,
                              ArenaFeedbackState.wrong => p.slowerRed,
                              ArenaFeedbackState.none => p.accent,
                            },
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (question.suffixSymbol != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    question.suffixSymbol!,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemoryPromptView extends StatelessWidget {
  const _MemoryPromptView({
    required this.steps,
    required this.visibleStepIndex,
    required this.readyForInput,
    required this.strings,
    required this.onReplay,
  });

  final List<String> steps;
  final int visibleStepIndex;
  final bool readyForInput;
  final AppStrings strings;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Text(
          readyForInput ? strings.enterTotalPrompt : strings.memorizePrompt,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: p.accent,
          ),
        ),
        const SizedBox(height: 14),
        if (!readyForInput)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 140),
            child: Directionality(
              key: ValueKey<int>(visibleStepIndex),
              textDirection: TextDirection.ltr,
              child: Text(
                steps[visibleStepIndex],
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '= ?',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onReplay,
                icon: Icon(Icons.replay_rounded, size: 18, color: p.accent),
                label: Text(
                  strings.isArabic ? 'إعادة العرض' : 'Replay',
                  style: TextStyle(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < steps.length; i++)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= visibleStepIndex ? p.accent : p.cardBorder,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.arena,
    required this.strings,
    required this.onPlayAgain,
    required this.onClose,
  });

  final ArenaViewModel arena;
  final AppStrings strings;
  final VoidCallback onPlayAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final run = arena.completedRun;
    final accPct = run == null ? 100 : (run.accuracy * 100).round();
    final avgSec = run == null || run.solvedCount == 0
        ? '0.00s'
        : '${(run.msPerQuestion / 1000).toStringAsFixed(2)}s';
    final eloDelta = arena.liveElo - arena.eloBefore;
    final thinkMs = arena.sessionAvgThinkingMs;
    final typeMs = arena.sessionAvgTypingMs;
    final totalSplit = (thinkMs + typeMs) <= 0 ? 1 : (thinkMs + typeMs);
    final thinkFlex = ((thinkMs / totalSplit) * 100).round().clamp(10, 90);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: LiquidAmbientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.lerp(p.heroBg, p.accent, 0.25)!,
                            p.heroBg,
                            Color.lerp(
                              p.heroBg,
                              Colors.black,
                              p.isOled ? 0.30 : 0.14,
                            )!,
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: p.isDark ? 0.18 : 0.24,
                          ),
                        ),
                        boxShadow: p.isOled
                            ? null
                            : [
                                BoxShadow(
                                  color: p.heroBg.withValues(
                                    alpha: p.isDark ? 0.42 : 0.26,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: p.heroSubtleBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                            child: Icon(
                              arena.passedDayTarget || arena.isNewPersonalBest
                                  ? Icons.emoji_events_rounded
                                  : Icons.check_circle_rounded,
                              color:
                                  arena.passedDayTarget ||
                                      arena.isNewPersonalBest
                                  ? p.gold
                                  : p.onHero,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            arena.isTimeAttack
                                ? strings.timeAttackComplete
                                : strings.workoutComplete,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: p.onHero,
                              letterSpacing: -0.35,
                            ),
                          ),
                          if (run?.planDayNumber != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: arena.passedDayTarget
                                    ? p.gold
                                    : p.heroSubtleBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                arena.passedDayTarget
                                    ? strings.passedDayBadge
                                    : strings.completedDayBadge,
                                style: TextStyle(
                                  color: arena.passedDayTarget
                                      ? const Color(0xFF14232E)
                                      : p.onHero,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ] else if (arena.isNewPersonalBest &&
                              !arena.isTimeAttack) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: p.gold,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                strings.newPersonalBest,
                                style: const TextStyle(
                                  color: Color(0xFF14232E),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              arena.isTimeAttack
                                  ? '${arena.solvedCount}'
                                  : strings.formatDuration(arena.elapsedMs),
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w800,
                                color: p.onHero,
                                letterSpacing: -1.0,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: p.heroSubtleBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Elo ${arena.eloBefore} → ${arena.liveElo} (${eloDelta >= 0 ? '+' : ''}$eloDelta)',
                                style: TextStyle(
                                  color: eloDelta >= 0
                                      ? const Color(0xFF6EE7B7)
                                      : const Color(0xFFFCA5A5),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStatCard(
                            label: strings.avgPerQuestion,
                            value: avgSec,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ResultStatCard(
                            label: strings.accuracy,
                            value: '$accPct%',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStatCard(
                            label: strings.solved,
                            value: '${arena.solvedCount}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ResultStatCard(
                            label: strings.mistakes,
                            value: '${arena.mistakes}',
                          ),
                        ),
                      ],
                    ),
                    if (thinkMs > 0 || typeMs > 0) ...[
                      const SizedBox(height: 12),
                      LiquidGlassSurface(
                        borderRadius: 20,
                        blurSigma: 14,
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              strings.bottleneckTitle,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${strings.thinkingTimeLabel}: ${thinkMs}ms',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: p.accent,
                                  ),
                                ),
                                Text(
                                  '${strings.typingTimeLabel}: ${typeMs}ms',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: p.isDark
                                        ? p.gold
                                        : const Color(0xFFB58000),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: SizedBox(
                                height: 12,
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: thinkFlex,
                                      child: Container(color: p.accent),
                                    ),
                                    Expanded(
                                      flex: 100 - thinkFlex,
                                      child: Container(color: p.gold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.onAccent,
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: onPlayAgain,
                      child: Text(
                        strings.playAgain,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        side: BorderSide(color: p.cardBorder, width: 1.5),
                        backgroundColor: p.useLiquidGlass
                            ? p.glassBg
                            : p.cardBg,
                        minimumSize: const Size.fromHeight(50),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: onClose,
                      child: Text(
                        strings.viewProgress,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  const _ResultStatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LiquidGlassSurface(
      borderRadius: 20,
      blurSigma: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
