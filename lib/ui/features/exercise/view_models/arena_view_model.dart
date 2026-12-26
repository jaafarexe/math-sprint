import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/data/services/math_generator_service.dart';
import 'package:math_sprint/data/services/native_feedback_service.dart';
import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/math_question.dart';
import 'package:math_sprint/domain/models/workout_run.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

enum ArenaFeedbackState { none, correct, wrong }

class ArenaViewModel extends ChangeNotifier {
  ArenaViewModel({
    required this.modeId,
    required this.settings,
    required this.appSettings,
    required this.homeViewModel,
    required this._generator,
    required NativeFeedbackService feedbackService,
    this.customConfig,
    this.tableMin,
    this.tableMax,
    this.tableMaxFactor = 12,
  }) : _feedback = feedbackService;

  final ExerciseModeId modeId;
  final ExerciseSettings settings;
  final AppSettings appSettings;
  final HomeViewModel homeViewModel;
  final MathGeneratorService _generator;
  final NativeFeedbackService _feedback;
  final CustomWorkoutConfig? customConfig;
  final int? tableMin;
  final int? tableMax;
  final int tableMaxFactor;

  bool get isTimeAttack =>
      modeId == ExerciseModeId.timeAttack ||
      (modeId == ExerciseModeId.custom &&
          (customConfig?.isTimeAttack ?? false));

  int get timeAttackTotalMs =>
      (modeId == ExerciseModeId.custom
          ? (customConfig?.timeAttackSeconds ?? 60)
          : settings.timeAttackSeconds) *
      1000;

  WrongAnswerBehavior get wrongBehavior => modeId == ExerciseModeId.custom
      ? (customConfig?.wrongBehavior ?? settings.wrongBehavior)
      : settings.wrongBehavior;

  List<MathQuestion> _questions = const [];
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;
  int get totalQuestions => isTimeAttack ? _solvedCount : _questions.length;

  MathQuestion? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
      ? _questions[_currentIndex]
      : null;

  String _typedInput = '';
  String get typedInput => _typedInput;

  int _solvedCount = 0;
  int get solvedCount => _solvedCount;

  int _mistakes = 0;
  int get mistakes => _mistakes;

  ArenaFeedbackState _feedbackState = ArenaFeedbackState.none;
  ArenaFeedbackState get feedbackState => _feedbackState;

  bool _isFinished = false;
  bool get isFinished => _isFinished;

  bool _isNewPersonalBest = false;
  bool get isNewPersonalBest => _isNewPersonalBest;

  WorkoutRun? _completedRun;
  WorkoutRun? get completedRun => _completedRun;

  // Memory mode flash state
  int _memoryVisibleStepIndex = 0;
  int get memoryVisibleStepIndex => _memoryVisibleStepIndex;

  bool _memoryReadyForInput = true;
  bool get memoryReadyForInput => _memoryReadyForInput;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _clockTimer;
  Timer? _memoryTimer;
  bool _inputLocked = false;
  bool _disposed = false;

  int _elapsedMs = 0;
  int get elapsedMs => _elapsedMs;

  int get displayClockMs {
    if (!isTimeAttack) return _elapsedMs;
    final rem = timeAttackTotalMs - _elapsedMs;
    return rem < 0 ? 0 : rem;
  }

  void start() {
    if (isTimeAttack) {
      _questions = _generator.generateSession(
        modeId: modeId,
        settings: settings.copyWith(questionCount: 150),
        customConfig: customConfig?.copyWith(questionCount: 150),
        tableMin: tableMin,
        tableMax: tableMax,
        tableMaxFactor: tableMaxFactor,
      );
    } else {
      _questions = _generator.generateSession(
        modeId: modeId,
        settings: settings,
        customConfig: customConfig,
        tableMin: tableMin,
        tableMax: tableMax,
        tableMaxFactor: tableMaxFactor,
      );
    }

    _currentIndex = 0;
    _solvedCount = 0;
    _mistakes = 0;
    _typedInput = '';
    _feedbackState = ArenaFeedbackState.none;
    _isFinished = false;
    _completedRun = null;
    _isNewPersonalBest = false;
    _inputLocked = false;

    _stopwatch
      ..reset()
      ..start();

    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (_disposed || _isFinished) return;
      _elapsedMs = _stopwatch.elapsedMilliseconds;
      if (isTimeAttack && _elapsedMs >= timeAttackTotalMs) {
        _finishSession();
        return;
      }
      notifyListeners();
    });

    _prepareCurrentQuestion();
    notifyListeners();
  }

  void _prepareCurrentQuestion() {
    _memoryTimer?.cancel();
    final q = currentQuestion;
    if (q == null || q.memorySteps == null || q.memorySteps!.isEmpty) {
      _memoryReadyForInput = true;
      _memoryVisibleStepIndex = 0;
      return;
    }

    _memoryReadyForInput = false;
    _memoryVisibleStepIndex = 0;
    final stepDuration = Duration(milliseconds: settings.memoryFlashMs);

    _memoryTimer = Timer.periodic(stepDuration, (timer) {
      if (_disposed || _isFinished) {
        timer.cancel();
        return;
      }
      if (_memoryVisibleStepIndex + 1 < q.memorySteps!.length) {
        _memoryVisibleStepIndex++;
        _feedback.playSound(
          SoundEffectType.tap,
          enabled: appSettings.soundsEnabled,
        );
        notifyListeners();
      } else {
        timer.cancel();
        _memoryReadyForInput = true;
        notifyListeners();
      }
    });
  }

  void replayMemorySequence() {
    if (_isFinished) return;
    _typedInput = '';
    _prepareCurrentQuestion();
    notifyListeners();
  }

  void appendChar(String char) {
    if (_isFinished || _inputLocked || !_memoryReadyForInput) return;
    final q = currentQuestion;
    if (q == null) return;

    if (char == '.' && _typedInput.contains('.')) return;
    if (char == '/' && (_typedInput.contains('/') || _typedInput.isEmpty)) {
      return;
    }
    if (char == '−' || char == '-') {
      if (_typedInput.isEmpty) {
        _typedInput = '-';
      } else if (_typedInput.startsWith('-')) {
        _typedInput = _typedInput.substring(1);
      } else {
        _typedInput = '-$_typedInput';
      }
      _feedback.triggerHaptic(
        SoundEffectType.tap,
        enabled: appSettings.hapticsEnabled,
      );
      _feedback.playSound(
        SoundEffectType.tap,
        enabled: appSettings.soundsEnabled,
      );
      notifyListeners();
      return;
    }

    if (_typedInput.length >= 10) return;

    _typedInput += char;
    _feedback.triggerHaptic(
      SoundEffectType.tap,
      enabled: appSettings.hapticsEnabled,
    );
    _feedback.playSound(
      SoundEffectType.tap,
      enabled: appSettings.soundsEnabled,
    );

    if (appSettings.autoSubmit) {
      if (q.isExactMatch(_typedInput)) {
        _handleCorrect();
        return;
      }
      if (q.isLengthCompleteOrInvalidPrefix(_typedInput)) {
        _handleWrong();
        return;
      }
    }

    notifyListeners();
  }

  void backspace() {
    if (_isFinished || _inputLocked || _typedInput.isEmpty) return;
    _typedInput = _typedInput.substring(0, _typedInput.length - 1);
    _feedback.triggerHaptic(
      SoundEffectType.tap,
      enabled: appSettings.hapticsEnabled,
    );
    notifyListeners();
  }

  void clearInput() {
    if (_isFinished || _inputLocked || _typedInput.isEmpty) return;
    _typedInput = '';
    _feedback.triggerHaptic(
      SoundEffectType.tap,
      enabled: appSettings.hapticsEnabled,
    );
    notifyListeners();
  }

  void submitManual() {
    if (_isFinished || _inputLocked || !_memoryReadyForInput) return;
    final q = currentQuestion;
    if (q == null || _typedInput.isEmpty) return;
    if (q.isExactMatch(_typedInput)) {
      _handleCorrect();
    } else {
      _handleWrong();
    }
  }

  void _handleCorrect() {
    _inputLocked = true;
    _solvedCount++;
    _feedbackState = ArenaFeedbackState.correct;
    _feedback.triggerHaptic(
      SoundEffectType.correct,
      enabled: appSettings.hapticsEnabled,
    );
    _feedback.playSound(
      SoundEffectType.correct,
      enabled: appSettings.soundsEnabled,
    );
    notifyListeners();

    Future<void>.delayed(const Duration(milliseconds: 95), () {
      if (_disposed || _isFinished) return;
      _advanceToNextQuestion();
    });
  }

  void _handleWrong() {
    _inputLocked = true;
    _mistakes++;
    _feedbackState = ArenaFeedbackState.wrong;
    _feedback.triggerHaptic(
      SoundEffectType.wrong,
      enabled: appSettings.hapticsEnabled,
    );
    _feedback.playSound(
      SoundEffectType.wrong,
      enabled: appSettings.soundsEnabled,
    );
    notifyListeners();

    Future<void>.delayed(const Duration(milliseconds: 210), () {
      if (_disposed || _isFinished) return;
      if (wrongBehavior == WrongAnswerBehavior.moveOn) {
        _advanceToNextQuestion();
      } else {
        _typedInput = '';
        _feedbackState = ArenaFeedbackState.none;
        _inputLocked = false;
        notifyListeners();
      }
    });
  }

  void _advanceToNextQuestion() {
    _typedInput = '';
    _feedbackState = ArenaFeedbackState.none;
    _inputLocked = false;

    if (isTimeAttack) {
      if (_currentIndex + 1 >= _questions.length) {
        _questions = [
          ..._questions,
          ..._generator.generateSession(
            modeId: modeId,
            settings: settings.copyWith(questionCount: 40),
            customConfig: customConfig?.copyWith(questionCount: 40),
            tableMin: tableMin,
            tableMax: tableMax,
            tableMaxFactor: tableMaxFactor,
          ),
        ];
      }
      _currentIndex++;
      _prepareCurrentQuestion();
      notifyListeners();
      return;
    }

    if (_currentIndex + 1 >= _questions.length) {
      _finishSession();
    } else {
      _currentIndex++;
      _prepareCurrentQuestion();
      notifyListeners();
    }
  }

  Future<void> _finishSession() async {
    if (_isFinished) return;
    _isFinished = true;
    _stopwatch.stop();
    _clockTimer?.cancel();
    _memoryTimer?.cancel();
    _elapsedMs = isTimeAttack
        ? timeAttackTotalMs
        : _stopwatch.elapsedMilliseconds;

    _feedback.triggerHaptic(
      SoundEffectType.finish,
      enabled: appSettings.hapticsEnabled,
    );
    _feedback.playSound(
      SoundEffectType.finish,
      enabled: appSettings.soundsEnabled,
    );

    final run = WorkoutRun(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      modeId: modeId,
      durationMs: _elapsedMs,
      totalQuestions: isTimeAttack ? _solvedCount : _questions.length,
      solvedCount: _solvedCount,
      mistakes: _mistakes,
      difficulty: settings.difficulty,
      wrongBehavior: wrongBehavior,
      completedAt: DateTime.now(),
      isTimeAttack: isTimeAttack,
    );

    _completedRun = run;
    _isNewPersonalBest = await homeViewModel.recordRun(run);
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _clockTimer?.cancel();
    _memoryTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }
}
