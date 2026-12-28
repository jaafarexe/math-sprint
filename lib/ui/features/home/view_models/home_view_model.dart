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
    if (_appSettings.reminderEnabled) {
      await _syncPlanReminder();
    }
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
    if (enabled) {
      await _feedback.playSound(SoundEffectType.correct, enabled: true);
    }
  }

  Future<void> previewLiquidSound() async {
    _feedback.triggerHaptic(
      SoundEffectType.correct,
      enabled: _appSettings.hapticsEnabled,
    );
    await _feedback.playSound(SoundEffectType.finish, enabled: true);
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
    if (_appSettings.reminderEnabled) {
      await _syncPlanReminder();
    }
  }

  Future<void> setThemeColor(AppThemeColor color) async {
    await updateAppSettings(_appSettings.copyWith(themeColor: color));
  }

  Future<void> setAppearanceMode(ThemeAppearanceMode mode) async {
    await updateAppSettings(_appSettings.copyWith(appearanceMode: mode));
  }

  Future<void> setSurfaceMode(ThemeContrastSurface surface) async {
    await updateAppSettings(_appSettings.copyWith(surfaceMode: surface));
  }

  Future<void> setLiquidGlassEnabled(bool enabled) async {
    await updateAppSettings(_appSettings.copyWith(liquidGlassEnabled: enabled));
  }

  Future<void> setLocale(AppLocaleCode locale) async {
    await updateAppSettings(_appSettings.copyWith(locale: locale));
    if (_appSettings.reminderEnabled) {
      await _syncPlanReminder();
    }
  }

  Future<void> setReminder({
    required bool enabled,
    required int hour,
    required int minute,
    required bool planAware,
    required bool followUpEnabled,
    required int followUpHours,
  }) async {
    await updateAppSettings(
      _appSettings.copyWith(
        reminderEnabled: enabled,
        reminderHour: hour,
        reminderMinute: minute,
        reminderPlanAware: planAware,
        reminderFollowUpEnabled: followUpEnabled,
        reminderFollowUpHours: followUpHours,
      ),
    );
    if (enabled) {
      await _syncPlanReminder();
    } else {
      await _feedback.cancelDailyReminder();
    }
  }

  Future<void> _syncPlanReminder() async {
    final s = strings;
    final day = currentPlanDaySpec;
    final targetSec =
        (day.targetAvgMs * _appSettings.latencyStrictness.multiplier / 1000.0)
            .toStringAsFixed(1);

    final String title;
    final String body;
    final String followUpBody;

    if (_appSettings.reminderPlanAware) {
      title = s.isArabic
          ? 'Jaafarmath · اليوم ${day.dayNumber}/30'
          : 'Jaafarmath · Day ${day.dayNumber}/30';
      body = s.isArabic
          ? '${day.title(true)} · ${day.questionCount} سؤال · هدف $targetSecث'
          : '${day.title(false)} · ${day.questionCount} Q · ≤${targetSec}s';
      followUpBody = s.isArabic
          ? 'لم تلتزم بعد بتمرين اليوم ${day.dayNumber}/30 — دقائق قليلة وتبقي سلسلتك مشتعلة!'
          : 'Day ${day.dayNumber}/30 is still waiting — keep your streak alive!';
    } else {
      title = s.dailyReminderTitle;
      body = s.dailyReminderBody;
      followUpBody = s.isArabic
          ? 'تذكير متابعة: لم تنجز تمرين الحساب الذهني اليوم بعد!'
          : 'Gentle follow-up: you haven’t trained today yet!';
    }

    await _feedback.scheduleDailyReminder(
      hour: _appSettings.reminderHour,
      minute: _appSettings.reminderMinute,
      title: title,
      body: body,
      followUpEnabled: _appSettings.reminderFollowUpEnabled,
      followUpHours: _appSettings.reminderFollowUpHours,
      followUpBody: followUpBody,
    );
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
      // Cancel today's follow-up reminder and prep next day's plan text.
      await _feedback.markPlanCompletedToday();
      if (_appSettings.reminderEnabled) {
        await _syncPlanReminder();
      }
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
    if (_appSettings.reminderEnabled) {
      await _syncPlanReminder();
    }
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
