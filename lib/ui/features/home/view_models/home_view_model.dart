import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/data/repositories/workout_repository.dart';
import 'package:math_sprint/data/services/adaptive_training_engine.dart';
import 'package:math_sprint/data/services/native_feedback_service.dart';
import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';
import 'package:math_sprint/domain/models/workout_run.dart';
import 'package:math_sprint/ui/core/l10n/app_strings.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._repository,
    required NativeFeedbackService feedbackService,
  }) : _feedback = feedbackService;

  final WorkoutRepository _repository;
  final NativeFeedbackService _feedback;
  final AdaptiveTrainingEngine adaptiveEngine = AdaptiveTrainingEngine();

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  AppSettings _appSettings = const AppSettings();
  AppSettings get appSettings => _appSettings;

  Map<ExerciseModeId, ExerciseSettings> _exerciseSettingsMap = {};
  CustomWorkoutConfig _customConfig = const CustomWorkoutConfig();
  CustomWorkoutConfig get customConfig => _customConfig;

  List<WorkoutRun> _runs = const [];
  List<WorkoutRun> get runs => _runs;

  AdaptiveProfile _adaptiveProfile = const AdaptiveProfile();
  AdaptiveProfile get adaptiveProfile => _adaptiveProfile;

  AppStrings get strings => AppStrings(_appSettings.locale);

  TrainingDaySpec get currentPlanDaySpec =>
      TrainingPlanCatalog.day(_adaptiveProfile.currentPlanDay);

  Future<void> initialize() async {
    _appSettings = await _repository.loadAppSettings();
    _exerciseSettingsMap = await _repository.loadAllExerciseSettings();
    _customConfig = await _repository.loadCustomConfig();
    _runs = await _repository.loadAllRuns();
    _adaptiveProfile = await _repository.loadAdaptiveProfile();
    _isLoaded = true;
    notifyListeners();
  }

  ExerciseSettings settingsFor(ExerciseModeId modeId) {
    final existing = _exerciseSettingsMap[modeId];
    if (existing != null) return existing;
    final meta = ExerciseCatalog.metaFor(modeId);
    return ExerciseSettings(questionCount: meta.defaultQuestionCount);
  }

  Future<void> updateExerciseSettings(
    ExerciseModeId modeId,
    ExerciseSettings updated,
  ) async {
    _exerciseSettingsMap[modeId] = updated;
    notifyListeners();
    await _repository.saveExerciseSettings(modeId, updated);
  }

  Future<void> updateCustomConfig(CustomWorkoutConfig config) async {
    _customConfig = config;
    notifyListeners();
    await _repository.saveCustomConfig(config);
  }

  Future<void> updateAppSettings(AppSettings updated) async {
    _appSettings = updated;
    notifyListeners();
    await _repository.saveAppSettings(updated);
  }

  Future<void> saveAdaptiveProfile(AdaptiveProfile profile) async {
    _adaptiveProfile = profile;
    notifyListeners();
    await _repository.saveAdaptiveProfile(profile);
  }

  Future<void> setSoundsEnabled(bool enabled) async {
    await updateAppSettings(_appSettings.copyWith(soundsEnabled: enabled));
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    await updateAppSettings(_appSettings.copyWith(hapticsEnabled: enabled));
  }

  Future<void> setAutoSubmit(bool enabled) async {
    await updateAppSettings(_appSettings.copyWith(autoSubmit: enabled));
  }

  Future<void> setKeypadLayout(KeypadLayout layout) async {
    await updateAppSettings(_appSettings.copyWith(keypadLayout: layout));
  }

  Future<void> setLatencyStrictness(LatencyStrictness strictness) async {
    await updateAppSettings(
      _appSettings.copyWith(latencyStrictness: strictness),
    );
  }

  Future<void> setTheme(AppThemeId themeId) async {
    await updateAppSettings(_appSettings.copyWith(themeId: themeId));
  }

  Future<void> setLocale(AppLocaleCode locale) async {
    await updateAppSettings(_appSettings.copyWith(locale: locale));
    if (_appSettings.reminderEnabled) {
      final s = AppStrings(locale);
      await _feedback.scheduleDailyReminder(
        hour: _appSettings.reminderHour,
        minute: _appSettings.reminderMinute,
        title: s.dailyReminderTitle,
        body: s.dailyReminderBody,
      );
    }
  }

  Future<void> setReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    await updateAppSettings(
      _appSettings.copyWith(
        reminderEnabled: enabled,
        reminderHour: hour,
        reminderMinute: minute,
      ),
    );
    if (enabled) {
      await _feedback.scheduleDailyReminder(
        hour: hour,
        minute: minute,
        title: strings.dailyReminderTitle,
        body: strings.dailyReminderBody,
      );
    } else {
      await _feedback.cancelDailyReminder();
    }
  }

  Future<void> markTableMastered(int table, bool mastered) async {
    final next = Set<int>.from(_appSettings.masteredTables);
    if (mastered) {
      next.add(table);
    } else {
      next.remove(table);
    }
    await updateAppSettings(_appSettings.copyWith(masteredTables: next));
  }

  Future<bool> recordRun(WorkoutRun run) async {
    final prevBest = bestTimeFor(
      run.modeId,
      questionCount: run.totalQuestions,
      difficulty: run.difficulty,
    );
    _runs = await _repository.addRun(run);

    if (run.modeId == ExerciseModeId.daily ||
        run.modeId == ExerciseModeId.dailyPlan) {
      await _recordDailyCompletion(run.completedAt);
    } else {
      notifyListeners();
    }

    if (run.isTimeAttack) {
      return true;
    }
    if (prevBest == null) return true;
    return run.durationMs < prevBest.durationMs;
  }

  Future<void> _recordDailyCompletion(DateTime date) async {
    final todayStr = _isoDate(date);
    final yesterdayStr = _isoDate(date.subtract(const Duration(days: 1)));
    final existing = List<String>.from(_appSettings.completedDailyDates);

    var newStreak = _appSettings.dailyStreak;
    if (!existing.contains(todayStr)) {
      if (existing.contains(yesterdayStr)) {
        newStreak += 1;
      } else {
        newStreak = 1;
      }
      existing.add(todayStr);
      final trimmed = existing.length > 60
          ? existing.sublist(existing.length - 60)
          : existing;
      await updateAppSettings(
        _appSettings.copyWith(
          dailyStreak: newStreak,
          completedDailyDates: trimmed,
        ),
      );
    } else {
      notifyListeners();
    }
  }

  Future<void> clearAllStats() async {
    await _repository.clearAllStats();
    _runs = const [];
    _adaptiveProfile = const AdaptiveProfile();
    await updateAppSettings(
      _appSettings.copyWith(
        dailyStreak: 0,
        completedDailyDates: const <String>[],
        masteredTables: const <int>{},
      ),
    );
  }

  List<WorkoutRun> runsForMode(
    ExerciseModeId modeId, {
    int? questionCount,
    DifficultyLevel? difficulty,
  }) {
    return _runs.where((r) {
      if (r.modeId != modeId) return false;
      if (questionCount != null && r.totalQuestions != questionCount) {
        return false;
      }
      if (difficulty != null && r.difficulty != difficulty) return false;
      return true;
    }).toList();
  }

  WorkoutRun? bestTimeFor(
    ExerciseModeId modeId, {
    int? questionCount,
    DifficultyLevel? difficulty,
  }) {
    final list = runsForMode(
      modeId,
      questionCount: questionCount,
      difficulty: difficulty,
    );
    if (list.isEmpty) return null;
    final sorted = List<WorkoutRun>.from(list)
      ..sort((a, b) => a.durationMs.compareTo(b.durationMs));
    return sorted.first;
  }

  List<WorkoutRun> topRunsFor(
    ExerciseModeId modeId, {
    int? questionCount,
    DifficultyLevel? difficulty,
    int limit = 3,
  }) {
    final list = runsForMode(
      modeId,
      questionCount: questionCount,
      difficulty: difficulty,
    );
    if (list.isEmpty) return const [];
    final sorted = List<WorkoutRun>.from(list)
      ..sort((a, b) {
        if (a.isTimeAttack && b.isTimeAttack) {
          return b.solvedCount.compareTo(a.solvedCount);
        }
        return a.durationMs.compareTo(b.durationMs);
      });
    return sorted.take(limit).toList();
  }

  List<bool> currentWeekCompletionStatus([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final monday = ref.subtract(Duration(days: ref.weekday - 1));
    final set = _appSettings.completedDailyDates.toSet();
    return List<bool>.generate(7, (i) {
      final d = monday.add(Duration(days: i));
      return set.contains(_isoDate(d));
    });
  }

  String _isoDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }
}
