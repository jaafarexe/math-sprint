import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/domain/models/training_plan.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/analytics/views/adaptive_analytics_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class TrainingPlanScreen extends StatelessWidget {
  const TrainingPlanScreen({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: homeViewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = homeViewModel.strings;
        final ar = s.isArabic;
        final profile = homeViewModel.adaptiveProfile;
        final strictMult =
            homeViewModel.appSettings.latencyStrictness.multiplier;
        final currentDay = profile.currentPlanDay;
        final passedCount = profile.completedDays.values
            .where((d) => d.passedTarget)
            .length;
        final completedCount = profile.completedDays.length;
        final gradStart = Color.lerp(p.heroBg, p.accent, 0.25)!;
        final gradEnd = Color.lerp(
          p.heroBg,
          Colors.black,
          p.isOled ? 0.30 : 0.14,
        )!;

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 660),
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
                                s.plan30Title,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: p.textPrimary,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                            SoftSquareButton(
                              icon: Icons.psychology_rounded,
                              tooltip: s.smartAnalyticsTitle,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AdaptiveAnalyticsScreen(
                                    homeViewModel: homeViewModel,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                          children: [
                            // Hero Overview Card
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [gradStart, p.heroBg, gradEnd],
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
                                            alpha: p.isDark ? 0.4 : 0.26,
                                          ),
                                          blurRadius: 22,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.heroSubtleBg,
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.16,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_graph_rounded,
                                              size: 16,
                                              color: p.gold,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              'Elo ${profile.globalElo}',
                                              style: TextStyle(
                                                color: p.onHero,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              ar
                                                  ? 'اليوم $currentDay / 30'
                                                  : 'Day $currentDay / 30',
                                              maxLines: 1,
                                              style: TextStyle(
                                                color: p.onHero,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    s.eloLevelLabel(profile.globalElo),
                                    style: TextStyle(
                                      color: p.onHero,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.35,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ar
                                        ? 'أُنجز $completedCount يوماً · $passedCount بنجمة الهدف · كل جلسة: 20% إحماء، 60% ضعف، 20% كسر حواجز'
                                        : '$completedCount completed · $passedCount starred · 20% warm-up / 60% weak / 20% overload',
                                    style: TextStyle(
                                      color: p.onHero.withValues(alpha: 0.8),
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: (completedCount / 30.0).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      minHeight: 8,
                                      backgroundColor: p.heroSubtleBg,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        p.gold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: p.onHero,
                                      foregroundColor: p.heroBg,
                                      minimumSize: const Size.fromHeight(48),
                                      shape: const StadiumBorder(),
                                    ),
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: Text(
                                      ar
                                          ? 'ابدأ تمرين اليوم $currentDay'
                                          : 'Start Day $currentDay Workout',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15.5,
                                      ),
                                    ),
                                    onPressed: () => _launchDay(
                                      context,
                                      TrainingPlanCatalog.day(currentDay),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),

                            // 4 Weeks Sections
                            for (var week = 1; week <= 4; week++) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Text(
                                  TrainingPlanCatalog.weekTitle(week, ar),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: p.textPrimary,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              for (final day in TrainingPlanCatalog.days.where(
                                (d) => d.weekNumber == week,
                              )) ...[
                                _PlanDayCard(
                                  spec: day,
                                  isCurrent: day.dayNumber == currentDay,
                                  completion:
                                      profile.completedDays[day.dayNumber],
                                  strictnessMultiplier: strictMult,
                                  isArabic: ar,
                                  onTap: () => _launchDay(context, day),
                                ),
                                const SizedBox(height: 10),
                              ],
                              const SizedBox(height: 12),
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

  void _launchDay(BuildContext context, TrainingDaySpec spec) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArenaScreen(
          modeId: ExerciseModeId.dailyPlan,
          homeViewModel: homeViewModel,
          planDaySpec: spec,
        ),
      ),
    );
  }
}

class _PlanDayCard extends StatelessWidget {
  const _PlanDayCard({
    required this.spec,
    required this.isCurrent,
    required this.completion,
    required this.strictnessMultiplier,
    required this.isArabic,
    required this.onTap,
  });

  final TrainingDaySpec spec;
  final bool isCurrent;
  final DayCompletionRecord? completion;
  final double strictnessMultiplier;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final passed = completion?.passedTarget ?? false;
    final done = completion != null;
    final effectiveTargetMs = (spec.targetAvgMs * strictnessMultiplier).round();
    final targetSec = (effectiveTargetMs / 1000.0).toStringAsFixed(2);
    final accPct = (spec.targetAccuracy * 100).round();

    final neutralBadgeBg = p.isDark
        ? Colors.white.withValues(alpha: 0.09)
        : Colors.black.withValues(alpha: 0.055);
    final completedMutedBg = p.isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.075);

    return LiquidSpringPressable(
      pressedScale: 0.985,
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 20,
        blurSigma: 14,
        borderColor: isCurrent
            ? p.accent
            : passed
            ? p.fasterGreen.withValues(alpha: 0.6)
            : null,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Day Number Badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: passed
                    ? p.gold
                    : done
                    ? p.fasterGreen.withValues(alpha: 0.16)
                    : isCurrent
                    ? p.accent
                    : p.accentSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: passed
                    ? const Icon(
                        Icons.star_rounded,
                        color: Color(0xFF14232E),
                        size: 24,
                      )
                    : Text(
                        '${spec.dayNumber}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: isCurrent
                              ? p.onAccent
                              : done
                              ? p.fasterGreen
                              : p.accent,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          spec.title(isArabic),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isArabic ? 'اليوم' : 'Today',
                            style: TextStyle(
                              color: p.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    spec.focus(isArabic),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: p.textSecondary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _TinyBadge(
                        text: isArabic
                            ? '${spec.questionCount} سؤال'
                            : '${spec.questionCount} Q',
                        bg: p.accentSoft,
                        fg: p.accent,
                      ),
                      _TinyBadge(
                        text: isArabic
                            ? 'هدف $targetSecث/س'
                            : '≤ ${targetSec}s/q',
                        bg: neutralBadgeBg,
                        fg: p.textPrimary,
                      ),
                      _TinyBadge(
                        text: '$accPct%+',
                        bg: neutralBadgeBg,
                        fg: p.textSecondary,
                      ),
                      if (done)
                        _TinyBadge(
                          text: isArabic
                              ? 'أفضلك ${(completion!.avgMsPerQuestion / 1000).toStringAsFixed(2)}ث'
                              : 'Best ${(completion!.avgMsPerQuestion / 1000).toStringAsFixed(2)}s',
                          bg: passed
                              ? p.fasterGreen.withValues(alpha: 0.14)
                              : completedMutedBg,
                          fg: passed ? p.fasterGreen : p.textPrimary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({required this.text, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
