import '../../domain/models/app_settings.dart';
import '../../domain/models/exercise_mode.dart';
import '../../domain/models/exercise_settings.dart';
import '../../domain/models/skill_node.dart';
import '../../domain/models/workout_run.dart';
import '../services/local_storage_service.dart';

class WorkoutRepository {
  WorkoutRepository({required this._storage});

  final LocalStorageService _storage;

  static const String _appSettingsKey = 'math_sprint_app_settings_v1';
  static const String _exerciseSettingsKey = 'math_sprint_exercise_settings_v1';
  static const String _customConfigKey = 'math_sprint_custom_config_v1';
  static const String _runsKey = 'math_sprint_workout_runs_v1';
  static const String _adaptiveProfileKey = 'math_sprint_adaptive_profile_v2';

  Future<AppSettings> loadAppSettings() async {
    final map = await _storage.readJsonMap(_appSettingsKey);
    if (map == null) return const AppSettings();
    return AppSettings.fromJson(map);
  }

  Future<void> saveAppSettings(AppSettings settings) async {
    await _storage.writeJsonMap(_appSettingsKey, settings.toJson());
  }

  Future<Map<ExerciseModeId, ExerciseSettings>>
  loadAllExerciseSettings() async {
    final map = await _storage.readJsonMap(_exerciseSettingsKey);
    if (map == null) return {};
    final result = <ExerciseModeId, ExerciseSettings>{};
    for (final entry in map.entries) {
      final mode = ExerciseModeId.values.where((e) => e.name == entry.key);
      if (mode.isNotEmpty && entry.value is Map<String, dynamic>) {
        result[mode.first] = ExerciseSettings.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return result;
  }

  Future<void> saveExerciseSettings(
    ExerciseModeId modeId,
    ExerciseSettings settings,
  ) async {
    final all = await loadAllExerciseSettings();
    all[modeId] = settings;
    final serialized = <String, dynamic>{
      for (final entry in all.entries) entry.key.name: entry.value.toJson(),
    };
    await _storage.writeJsonMap(_exerciseSettingsKey, serialized);
  }

  Future<CustomWorkoutConfig> loadCustomConfig() async {
    final map = await _storage.readJsonMap(_customConfigKey);
    if (map == null) return const CustomWorkoutConfig();
    return CustomWorkoutConfig.fromJson(map);
  }

  Future<void> saveCustomConfig(CustomWorkoutConfig config) async {
    await _storage.writeJsonMap(_customConfigKey, config.toJson());
  }

  Future<List<WorkoutRun>> loadAllRuns() async {
    final raw = await _storage.readJsonList(_runsKey);
    final runs = raw.map(WorkoutRun.fromJson).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return runs;
  }

  Future<List<WorkoutRun>> addRun(WorkoutRun run) async {
    final current = await loadAllRuns();
    final updated = [run, ...current];
    // Retain up to 500 recent runs cleanly across modes
    final capped = updated.take(500).toList();
    await _storage.writeJsonList(
      _runsKey,
      capped.map((r) => r.toJson()).toList(),
    );
    return capped;
  }

  Future<AdaptiveProfile> loadAdaptiveProfile() async {
    final map = await _storage.readJsonMap(_adaptiveProfileKey);
    if (map == null) return const AdaptiveProfile();
    return AdaptiveProfile.fromJson(map);
  }

  Future<void> saveAdaptiveProfile(AdaptiveProfile profile) async {
    await _storage.writeJsonMap(_adaptiveProfileKey, profile.toJson());
  }

  Future<void> clearAllStats() async {
    await _storage.remove(_runsKey);
    await _storage.remove(_adaptiveProfileKey);
  }
}
