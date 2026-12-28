import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/workout_run.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class OverallStatsScreen extends StatelessWidget {
  const OverallStatsScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = viewModel.strings;
        final runs = viewModel.runs;

        final totalSessions = runs.length;
        final totalSolved = runs.fold<int>(
          0,
          (int acc, WorkoutRun r) => acc + r.solvedCount,
        );
        final totalMistakes = runs.fold<int>(
          0,
          (int acc, WorkoutRun r) => acc + r.mistakes,
        );
        final avgAccuracy = totalSolved + totalMistakes == 0
            ? 100
            : ((totalSolved / (totalSolved + totalMistakes)) * 100).round();

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                    children: [
                      Row(
                        children: [
                          SoftBackButton(
                            onTap: () => Navigator.of(context).pop(),
                            tooltip: s.back,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s.overallStats,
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
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryBox(
                              label: s.isArabic
                                  ? 'الجولات المكتملة'
                                  : 'Sessions',
                              value: '$totalSessions',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SummaryBox(
                              label: s.solved,
                              value: '$totalSolved',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SummaryBox(
                              label: s.accuracy,
                              value: '$avgAccuracy%',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        s.isArabic
                            ? 'أفضل السجلات حسب الوضع'
                            : 'Best Records by Mode',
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
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < ExerciseCatalog.allModes.length;
                              i++
                            ) ...[
                              if (i > 0)
                                Divider(height: 1, color: p.cardBorder),
                              Builder(
                                builder: (_) {
                                  final m = ExerciseCatalog.allModes[i];
                                  final modeRuns = viewModel.runsForMode(m.id);
                                  final best = viewModel.bestTimeFor(m.id);
                                  return ListTile(
                                    leading: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: p.accentSoft,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Center(
                                        child: Text(
                                          m.symbolText.replaceAll('\n', ' '),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: p.accent,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      s.modeTitle(m.id),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${modeRuns.length} ${s.isArabic ? 'جولة' : 'runs'}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    trailing: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        best == null
                                            ? '—'
                                            : best.isTimeAttack
                                            ? '${best.solvedCount} Q'
                                            : s.formatDuration(best.durationMs),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: best == null
                                              ? p.textSecondary
                                              : p.accent,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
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
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LiquidGlassSurface(
      borderRadius: 20,
      blurSigma: 14,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: p.accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
