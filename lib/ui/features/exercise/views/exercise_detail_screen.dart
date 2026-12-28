import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/workout_run.dart';
import 'package:math_sprint/ui/core/l10n/app_strings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/core/widgets/progress_spline_chart.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/exercise_settings_sheet.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.modeId,
    required this.homeViewModel,
  });

  final ExerciseModeId modeId;
  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: homeViewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = homeViewModel.strings;
        final meta = ExerciseCatalog.metaFor(modeId);
        final settings = homeViewModel.settingsFor(modeId);

        final isTimeAttack = modeId == ExerciseModeId.timeAttack;
        final filteredRuns = homeViewModel.runsForMode(
          modeId,
          questionCount: isTimeAttack || !meta.supportsDifficultySettings
              ? null
              : settings.questionCount,
          difficulty: meta.supportsDifficultySettings
              ? settings.difficulty
              : null,
        );
        final runsToDisplay = filteredRuns.isNotEmpty
            ? filteredRuns
            : homeViewModel.runsForMode(modeId);

        final topRuns = _computeTopRuns(runsToDisplay);
        final recentRuns = runsToDisplay.take(5).toList();

        final subtitle = meta.supportsDifficultySettings
            ? isTimeAttack
                  ? '${settings.timeAttackSeconds}s · ${s.difficultyLabel(settings.difficulty)} · ${s.wrongBehaviorLabel(settings.wrongBehavior)}'
                  : '${s.questionsBadge(settings.questionCount)} · ${s.difficultyLabel(settings.difficulty)} · ${s.wrongBehaviorLabel(settings.wrongBehavior)}'
            : s.dailyWorkoutSubtitle;

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      // Header matching Screenshot 2
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SoftBackButton(
                              onTap: () => Navigator.of(context).pop(),
                              tooltip: s.back,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.modeTitle(modeId),
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: p.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  InkWell(
                                    onTap: meta.supportsDifficultySettings
                                        ? () => _openSettings(context, settings)
                                        : null,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              subtitle,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: p.heroBg.withValues(
                                                  alpha: p.isDark ? 0.95 : 0.85,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (meta
                                              .supportsDifficultySettings) ...[
                                            const SizedBox(width: 3),
                                            Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 17,
                                              color: p.accent,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (meta.supportsDifficultySettings)
                              SoftSquareButton(
                                icon: Icons.tune_rounded,
                                onTap: () => _openSettings(context, settings),
                                tooltip: s.exerciseSettings,
                              ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                          children: [
                            // Progress Chart Card
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s.progress,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.last10Runs,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: p.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _ElevatedSectionCard(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 12,
                                ),
                                child: ProgressSplineChart(
                                  runs: runsToDisplay,
                                  strings: s,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                            Text(
                              s.bestTimes,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _ElevatedSectionCard(
                              child: topRuns.isEmpty
                                  ? _EmptyRunsHint(text: s.noRunsYet)
                                  : Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < topRuns.length;
                                          i++
                                        ) ...[
                                          if (i > 0)
                                            Divider(
                                              height: 1,
                                              indent: 58,
                                              color: p.cardBorder,
                                            ),
                                          _BestTimeRow(
                                            rank: i + 1,
                                            run: topRuns[i],
                                            strings: s,
                                          ),
                                        ],
                                      ],
                                    ),
                            ),

                            const SizedBox(height: 20),
                            Text(
                              s.recent,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _ElevatedSectionCard(
                              child: recentRuns.isEmpty
                                  ? _EmptyRunsHint(text: s.noRunsYet)
                                  : Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < recentRuns.length;
                                          i++
                                        ) ...[
                                          if (i > 0)
                                            Divider(
                                              height: 1,
                                              indent: 58,
                                              color: p.cardBorder,
                                            ),
                                          _RecentRunRow(
                                            run: recentRuns[i],
                                            previousRun:
                                                i + 1 < runsToDisplay.length
                                                ? runsToDisplay[i + 1]
                                                : null,
                                            strings: s,
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),

                      // Sticky Start CTA Button matching Screenshot 2
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.accent,
                            foregroundColor: p.onAccent,
                            minimumSize: const Size.fromHeight(54),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ArenaScreen(
                                modeId: modeId,
                                homeViewModel: homeViewModel,
                              ),
                            ),
                          ),
                          child: Text(
                            s.start,
                            style: const TextStyle(
                              fontSize: 17,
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
      },
    );
  }

  List<WorkoutRun> _computeTopRuns(List<WorkoutRun> runs) {
    if (runs.isEmpty) return const [];
    final sorted = List<WorkoutRun>.from(runs)
      ..sort((a, b) {
        if (a.isTimeAttack && b.isTimeAttack) {
          return b.solvedCount.compareTo(a.solvedCount);
        }
        return a.durationMs.compareTo(b.durationMs);
      });
    return sorted.take(3).toList();
  }

  Future<void> _openSettings(
    BuildContext context,
    ExerciseSettings current,
  ) async {
    final updated = await showModalBottomSheet<ExerciseSettings>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExerciseSettingsSheet(
        modeId: modeId,
        initialSettings: current,
        strings: homeViewModel.strings,
      ),
    );
    if (updated != null) {
      await homeViewModel.updateExerciseSettings(modeId, updated);
    }
  }
}

class _ElevatedSectionCard extends StatelessWidget {
  const _ElevatedSectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(borderRadius: 22, blurSigma: 16, child: child);
  }
}

class _EmptyRunsHint extends StatelessWidget {
  const _EmptyRunsHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13.5, color: p.textSecondary, height: 1.4),
      ),
    );
  }
}

class _BestTimeRow extends StatelessWidget {
  const _BestTimeRow({
    required this.rank,
    required this.run,
    required this.strings,
  });

  final int rank;
  final WorkoutRun run;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final medalColor = switch (rank) {
      1 => p.gold,
      2 => p.silver,
      _ => p.bronze,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: medalColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  run.isTimeAttack
                      ? '${run.solvedCount} Q'
                      : strings.formatDuration(run.durationMs),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          Text(
            strings.formatShortDate(run.completedAt),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentRunRow extends StatelessWidget {
  const _RecentRunRow({
    required this.run,
    required this.previousRun,
    required this.strings,
  });

  final WorkoutRun run;
  final WorkoutRun? previousRun;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    bool? isFaster;
    if (previousRun != null) {
      if (run.isTimeAttack && previousRun!.isTimeAttack) {
        if (run.solvedCount != previousRun!.solvedCount) {
          isFaster = run.solvedCount > previousRun!.solvedCount;
        }
      } else if (run.msPerQuestion != previousRun!.msPerQuestion) {
        isFaster = run.msPerQuestion < previousRun!.msPerQuestion;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: p.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: p.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  run.isTimeAttack
                      ? '${run.solvedCount} Q'
                      : strings.formatDuration(run.durationMs),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          if (isFaster != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isFaster
                      ? Icons.arrow_drop_up_rounded
                      : Icons.arrow_drop_down_rounded,
                  size: 20,
                  color: isFaster ? p.fasterGreen : p.slowerRed,
                ),
                Text(
                  isFaster ? strings.faster : strings.slower,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isFaster ? p.fasterGreen : p.slowerRed,
                  ),
                ),
              ],
            )
          else
            Text(
              strings.formatShortDate(run.completedAt),
              style: TextStyle(fontSize: 13, color: p.textSecondary),
            ),
        ],
      ),
    );
  }
}
