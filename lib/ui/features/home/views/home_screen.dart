import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/core/widgets/mode_tile.dart';
import 'package:math_sprint/ui/features/analytics/views/adaptive_analytics_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/custom_mode_sheet.dart';
import 'package:math_sprint/ui/features/exercise/views/exercise_detail_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/multiplication_tables_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/overall_stats_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';
import 'package:math_sprint/ui/features/home/views/category_all_screen.dart';
import 'package:math_sprint/ui/features/plan/views/training_plan_screen.dart';
import 'package:math_sprint/ui/features/settings/views/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = viewModel.strings;
        final weekStatus = viewModel.currentWeekCompletionStatus();
        final todayWeekdayIdx = DateTime.now().weekday - 1; // 0..6

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                    children: [
                      // Top Bar — crisp Apple wordmark, frosted Elo pill & glass settings button
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.appTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                                letterSpacing: -0.7,
                              ),
                            ),
                          ),
                          LiquidSpringPressable(
                            pressedScale: 0.94,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AdaptiveAnalyticsScreen(
                                  homeViewModel: viewModel,
                                ),
                              ),
                            ),
                            child: LiquidGlassSurface(
                              borderRadius: 20,
                              blurSigma: 14,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.auto_graph_rounded,
                                      size: 15,
                                      color: p.accent,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${viewModel.adaptiveProfile.globalElo}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: p.textPrimary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SoftSquareButton(
                            icon: Icons.settings_rounded,
                            tooltip: s.settings,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SettingsScreen(viewModel: viewModel),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Daily 30-Day Adaptive Workout Hero Card
                      Builder(
                        builder: (_) {
                          final planDay = viewModel.currentPlanDaySpec;
                          final targetSec =
                              (planDay.targetAvgMs *
                                      viewModel
                                          .appSettings
                                          .latencyStrictness
                                          .multiplier /
                                      1000.0)
                                  .toStringAsFixed(1);
                          final subtitleText = s.isArabic
                              ? 'اليوم ${planDay.dayNumber}/30 · ${planDay.questionCount} سؤال · هدف $targetSecث'
                              : 'Day ${planDay.dayNumber}/30 · ${planDay.questionCount} Q · ≤${targetSec}s';
                          return _DailyWorkoutCard(
                            title: s.dailyWorkout,
                            subtitle: subtitleText,
                            startLabel: s.start,
                            streak: viewModel.appSettings.dailyStreak,
                            weekdayLabels: s.weekdayShortLabels,
                            weekCompleted: weekStatus,
                            todayIndex: todayWeekdayIdx,
                            onCardTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TrainingPlanScreen(
                                  homeViewModel: viewModel,
                                ),
                              ),
                            ),
                            onStartTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ArenaScreen(
                                  modeId: ExerciseModeId.dailyPlan,
                                  homeViewModel: viewModel,
                                  planDaySpec: planDay,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),

                      // Quick Smart Analytics & 30-Day Plan Action Row
                      Row(
                        children: [
                          Expanded(
                            child: _QuickPillBanner(
                              icon: Icons.calendar_month_rounded,
                              label: s.plan30Title,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TrainingPlanScreen(
                                    homeViewModel: viewModel,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickPillBanner(
                              icon: Icons.psychology_rounded,
                              label: s.smartAnalyticsTitle,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AdaptiveAnalyticsScreen(
                                    homeViewModel: viewModel,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Basics
                      _CategoryHeader(
                        title: s.categoryTitle(ExerciseCategory.basics),
                        seeAllLabel: s.seeAll,
                        onSeeAll: () =>
                            _openCategory(context, ExerciseCategory.basics),
                      ),
                      const SizedBox(height: 12),
                      _HorizontalFourTileGrid(
                        modes: ExerciseCatalog.homeModesForCategory(
                          ExerciseCategory.basics,
                        ),
                        viewModel: viewModel,
                        onModeTap: (m) => _openMode(context, m),
                      ),
                      const SizedBox(height: 18),

                      // Multiplication Tables 1-50 Banner
                      _TablesBannerCard(
                        title: s.tablesTitle,
                        subtitle: s.tablesSubtitle,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MultiplicationTablesScreen(
                              homeViewModel: viewModel,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Combined
                      _CategoryHeader(
                        title: s.categoryTitle(ExerciseCategory.combined),
                        seeAllLabel: s.seeAll,
                        onSeeAll: () =>
                            _openCategory(context, ExerciseCategory.combined),
                      ),
                      const SizedBox(height: 12),
                      _CompactTileRow(
                        modes: ExerciseCatalog.homeModesForCategory(
                          ExerciseCategory.combined,
                        ),
                        viewModel: viewModel,
                        onModeTap: (m) => _openMode(context, m),
                      ),
                      const SizedBox(height: 22),

                      // Advanced
                      _CategoryHeader(
                        title: s.categoryTitle(ExerciseCategory.advanced),
                        seeAllLabel: s.seeAll,
                        onSeeAll: () =>
                            _openCategory(context, ExerciseCategory.advanced),
                      ),
                      const SizedBox(height: 12),
                      _CompactTileRow(
                        modes: ExerciseCatalog.homeModesForCategory(
                          ExerciseCategory.advanced,
                        ),
                        viewModel: viewModel,
                        onModeTap: (m) => _openMode(context, m),
                      ),
                      const SizedBox(height: 22),

                      // Percentages & Fractions
                      _CategoryHeader(
                        title: s.categoryTitle(ExerciseCategory.percentages),
                        seeAllLabel: s.seeAll,
                        onSeeAll: () => _openCategory(
                          context,
                          ExerciseCategory.percentages,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _CompactTileRow(
                        modes: ExerciseCatalog.homeModesForCategory(
                          ExerciseCategory.percentages,
                        ),
                        viewModel: viewModel,
                        onModeTap: (m) => _openMode(context, m),
                      ),
                      const SizedBox(height: 22),

                      // Game modes
                      _CategoryHeader(
                        title: s.categoryTitle(ExerciseCategory.gameModes),
                        seeAllLabel: s.seeAll,
                        onSeeAll: () =>
                            _openCategory(context, ExerciseCategory.gameModes),
                      ),
                      const SizedBox(height: 12),
                      _CompactTileRow(
                        modes: [
                          ...ExerciseCatalog.homeModesForCategory(
                            ExerciseCategory.gameModes,
                          ),
                          ExerciseCatalog.metaFor(ExerciseModeId.timeAttack),
                          ExerciseCatalog.metaFor(ExerciseModeId.hybridSprint),
                        ],
                        viewModel: viewModel,
                        onModeTap: (m) => _openMode(context, m),
                      ),
                      const SizedBox(height: 26),

                      // Clean Liquid Glass Overall Stats card at the bottom
                      LiquidSpringPressable(
                        pressedScale: 0.98,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                OverallStatsScreen(viewModel: viewModel),
                          ),
                        ),
                        child: LiquidGlassSurface(
                          borderRadius: 20,
                          blurSigma: 16,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: p.accentSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.bar_chart_rounded,
                                  color: p.accent,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.overallStats,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      s.isArabic
                                          ? '${viewModel.runs.length} جلسة مكتملة · Elo ${viewModel.adaptiveProfile.globalElo}'
                                          : '${viewModel.runs.length} sessions · Elo ${viewModel.adaptiveProfile.globalElo}',
                                      style: TextStyle(
                                        color: p.textSecondary,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12.5,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Directionality.of(context) == TextDirection.rtl
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                color: p.textSecondary,
                              ),
                            ],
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

  void _openCategory(BuildContext context, ExerciseCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CategoryAllScreen(category: category, homeViewModel: viewModel),
      ),
    );
  }

  void _openMode(BuildContext context, ExerciseModeMeta meta) {
    if (meta.id == ExerciseModeId.custom) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CustomModeScreen(homeViewModel: viewModel),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ExerciseDetailScreen(modeId: meta.id, homeViewModel: viewModel),
      ),
    );
  }
}

class _DailyWorkoutCard extends StatelessWidget {
  const _DailyWorkoutCard({
    required this.title,
    required this.subtitle,
    required this.startLabel,
    required this.streak,
    required this.weekdayLabels,
    required this.weekCompleted,
    required this.todayIndex,
    required this.onCardTap,
    required this.onStartTap,
  });

  final String title;
  final String subtitle;
  final String startLabel;
  final int streak;
  final List<String> weekdayLabels;
  final List<bool> weekCompleted;
  final int todayIndex;
  final VoidCallback onCardTap;
  final VoidCallback onStartTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final gradStart = Color.lerp(p.heroBg, p.accent, p.isDark ? 0.24 : 0.30)!;
    final gradEnd = p.isOled
        ? Color.lerp(p.heroBg, Colors.black, 0.30)!
        : Color.lerp(p.heroBg, Colors.black, 0.14)!;

    return LiquidSpringPressable(
      pressedScale: 0.985,
      onTap: onCardTap,
      child: Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradStart, p.heroBg, gradEnd],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: p.isDark ? 0.18 : 0.24),
            width: 1,
          ),
          boxShadow: p.isOled
              ? null
              : [
                  BoxShadow(
                    color: p.heroBg.withValues(alpha: p.isDark ? 0.42 : 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.heroSubtleBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Color(0xFFFFD056),
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: p.onHero,
                          letterSpacing: -0.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.8,
                          color: p.onHero.withValues(alpha: 0.80),
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.heroSubtleBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: Color(0xFFFFB246),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak',
                        style: TextStyle(
                          color: p.onHero,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      for (var i = 0; i < 7; i++) ...[
                        if (i > 0) const SizedBox(width: 5),
                        Flexible(
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: weekCompleted[i]
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : p.heroSubtleBg,
                              border: i == todayIndex
                                  ? Border.all(color: p.onHero, width: 1.8)
                                  : Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                    ),
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  weekdayLabels[i],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: weekCompleted[i] || i == todayIndex
                                        ? p.onHero
                                        : p.onHero.withValues(alpha: 0.68),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                LiquidSpringPressable(
                  pressedScale: 0.93,
                  onTap: onStartTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.onHero,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          color: p.heroBg,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          startLabel,
                          style: TextStyle(
                            color: p.heroBg,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TablesBannerCard extends StatelessWidget {
  const _TablesBannerCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final gradStart = Color.lerp(p.heroBg, p.accent, 0.20)!;
    return LiquidSpringPressable(
      pressedScale: 0.985,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradStart, p.heroBg],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: p.isDark ? 0.16 : 0.22),
          ),
          boxShadow: p.isOled
              ? null
              : [
                  BoxShadow(
                    color: p.heroBg.withValues(alpha: p.isDark ? 0.34 : 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
              ),
              child: Icon(Icons.grid_view_rounded, color: p.onHero, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: p.onHero,
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: p.onHero.withValues(alpha: 0.80),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: p.onHero.withValues(alpha: 0.82),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.title,
    required this.seeAllLabel,
    required this.onSeeAll,
  });

  final String title;
  final String seeAllLabel;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: Text(
              seeAllLabel,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HorizontalFourTileGrid extends StatelessWidget {
  const _HorizontalFourTileGrid({
    required this.modes,
    required this.viewModel,
    required this.onModeTap,
  });

  final List<ExerciseModeMeta> modes;
  final HomeViewModel viewModel;
  final ValueChanged<ExerciseModeMeta> onModeTap;

  @override
  Widget build(BuildContext context) {
    final s = viewModel.strings;
    return Row(
      children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: ModeTile(
              meta: modes[i],
              title: s.modeTitle(modes[i].id),
              height: 92,
              onTap: () => onModeTap(modes[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _CompactTileRow extends StatelessWidget {
  const _CompactTileRow({
    required this.modes,
    required this.viewModel,
    required this.onModeTap,
  });

  final List<ExerciseModeMeta> modes;
  final HomeViewModel viewModel;
  final ValueChanged<ExerciseModeMeta> onModeTap;

  @override
  Widget build(BuildContext context) {
    final s = viewModel.strings;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = ((constraints.maxWidth - 20) / 3).clamp(92.0, 128.0);
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final m in modes)
              ModeTile(
                meta: m,
                title: s.modeTitle(m.id),
                width: tileWidth,
                height: 94,
                onTap: () => onModeTap(m),
              ),
          ],
        );
      },
    );
  }
}

class _QuickPillBanner extends StatelessWidget {
  const _QuickPillBanner({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LiquidSpringPressable(
      pressedScale: 0.96,
      onTap: onTap,
      child: LiquidGlassSurface(
        borderRadius: 18,
        blurSigma: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: p.accent),
            const SizedBox(width: 7),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                    letterSpacing: -0.15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
