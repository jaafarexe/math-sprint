import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/skill_node.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class AdaptiveAnalyticsScreen extends StatefulWidget {
  const AdaptiveAnalyticsScreen({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  State<AdaptiveAnalyticsScreen> createState() =>
      _AdaptiveAnalyticsScreenState();
}

class _AdaptiveAnalyticsScreenState extends State<AdaptiveAnalyticsScreen> {
  int _itemTab = 0; // 0: squares, 1: cubes, 2: sqrt, 3: cbrt

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.homeViewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = widget.homeViewModel.strings;
        final ar = s.isArabic;
        final profile = widget.homeViewModel.adaptiveProfile;
        final strictMult =
            widget.homeViewModel.appSettings.latencyStrictness.multiplier;
        final bottleneck = profile.bottleneck;
        final gradStart = Color.lerp(p.heroBg, p.accent, 0.25)!;
        final gradEnd = Color.lerp(
          p.heroBg,
          Colors.black,
          p.isOled ? 0.30 : 0.14,
        )!;

        // Sort nodes descending by priority weight W so weakest appear first.
        final sortedNodes = List<SkillNodeMeta>.from(SkillCatalog.all)
          ..sort((a, b) {
            final wa = profile.statsFor(a.id).priorityWeight;
            final wb = profile.statsFor(b.id).priorityWeight;
            return wb.compareTo(wa);
          });

        final masteredItemsCount = profile.itemMastery.values
            .where((i) => i.mastered)
            .length;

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
                                s.smartAnalyticsTitle,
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
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                          children: [
                            // Dynamic Elo Hero Card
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
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ar
                                              ? 'تقييم المهارة الديناميكي (Elo)'
                                              : 'Dynamic Elo Rating',
                                          style: TextStyle(
                                            color: p.onHero.withValues(
                                              alpha: 0.78,
                                            ),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            '${profile.globalElo}',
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
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: p.gold,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Text(
                                            s.eloLevelLabel(profile.globalElo),
                                            style: const TextStyle(
                                              color: Color(0xFF14232E),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: p.heroSubtleBg,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.star_rounded,
                                          color: p.gold,
                                          size: 28,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$masteredItemsCount',
                                          style: TextStyle(
                                            color: p.onHero,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 18,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          ar ? 'عنصر متقن' : 'Mastered',
                                          style: TextStyle(
                                            color: p.onHero.withValues(
                                              alpha: 0.78,
                                            ),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Bottleneck Analyzer Card
                            Text(
                              s.bottleneckTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                                letterSpacing: -0.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            LiquidGlassSurface(
                              borderRadius: 22,
                              blurSigma: 16,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricMini(
                                          label: s.thinkingTimeLabel,
                                          value: bottleneck.sampleCount == 0
                                              ? '—'
                                              : '${bottleneck.avgThinkingMs.round()} ms',
                                          color: p.accent,
                                        ),
                                      ),
                                      Expanded(
                                        child: _MetricMini(
                                          label: s.typingTimeLabel,
                                          value: bottleneck.sampleCount == 0
                                              ? '—'
                                              : '${bottleneck.avgTypingMs.round()} ms',
                                          color: p.gold,
                                        ),
                                      ),
                                      Expanded(
                                        child: _MetricMini(
                                          label: s.interKeyLabel,
                                          value: bottleneck.sampleCount == 0
                                              ? '—'
                                              : '${bottleneck.avgInterKeyMs.round()} ms',
                                          color: p.fasterGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      height: 14,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex:
                                                (bottleneck.thinkingRatio * 100)
                                                    .round()
                                                    .clamp(10, 90),
                                            child: Container(color: p.accent),
                                          ),
                                          Expanded(
                                            flex:
                                                ((1 - bottleneck.thinkingRatio) *
                                                        100)
                                                    .round()
                                                    .clamp(10, 90),
                                            child: Container(color: p.gold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    s.bottleneckDiagnosis(
                                      bottleneck.primaryBottleneck,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12.8,
                                      color: p.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Skill Matrix Heatmap (12 nodes)
                            Text(
                              s.skillMatrixTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final meta in sortedNodes) ...[
                              _SkillNodeCard(
                                meta: meta,
                                stats: profile.statsFor(meta.id),
                                strictnessMultiplier: strictMult,
                                title: s.skillNodeLabel(meta.id),
                                focusCta: s.focusDrillCta,
                                isArabic: ar,
                                onDrill: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ArenaScreen(
                                      modeId: ExerciseModeId.dailyPlan,
                                      homeViewModel: widget.homeViewModel,
                                      focusNodeId: meta.id,
                                      overrideSettings: ExerciseSettings(
                                        questionCount: 15,
                                        difficulty: meta.defaultDifficulty,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                            const SizedBox(height: 14),
                            // Individual Item Mastery Matrix (Squares, Cubes, Roots)
                            Text(
                              s.itemMatrixTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _TabChip(
                                  label: ar ? 'المربعات (2²–30²)' : 'Squares',
                                  selected: _itemTab == 0,
                                  onTap: () => setState(() => _itemTab = 0),
                                ),
                                _TabChip(
                                  label: ar ? 'المكعبات (2³–15³)' : 'Cubes',
                                  selected: _itemTab == 1,
                                  onTap: () => setState(() => _itemTab = 1),
                                ),
                                _TabChip(
                                  label: ar ? 'جذر تربيعي' : 'Sq. Roots',
                                  selected: _itemTab == 2,
                                  onTap: () => setState(() => _itemTab = 2),
                                ),
                                _TabChip(
                                  label: ar ? 'جذر تكعيبي' : 'Cube Roots',
                                  selected: _itemTab == 3,
                                  onTap: () => setState(() => _itemTab = 3),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _ItemMatrixGrid(
                              tabIndex: _itemTab,
                              profile: profile,
                              isArabic: ar,
                            ),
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

class _MetricMini extends StatelessWidget {
  const _MetricMini({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkillNodeCard extends StatelessWidget {
  const _SkillNodeCard({
    required this.meta,
    required this.stats,
    required this.strictnessMultiplier,
    required this.title,
    required this.focusCta,
    required this.isArabic,
    required this.onDrill,
  });

  final SkillNodeMeta meta;
  final SkillNodeStats stats;
  final double strictnessMultiplier;
  final String title;
  final String focusCta;
  final bool isArabic;
  final VoidCallback onDrill;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final targetMs = (meta.targetLatencyMs * strictnessMultiplier).round();
    final mastery = stats.masteryPercent(targetMs);
    final wColor = stats.attempts == 0
        ? p.textSecondary
        : stats.priorityWeight >= 2.2
        ? p.slowerRed
        : stats.priorityWeight <= 0.9
        ? p.fasterGreen
        : p.accent;

    return LiquidGlassSurface(
      borderRadius: 20,
      blurSigma: 14,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 40,
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    meta.symbol,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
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
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        stats.attempts == 0
                            ? 'Target ${(targetMs / 1000).toStringAsFixed(1)}s · W ${stats.priorityWeight.toStringAsFixed(1)}'
                            : '${(stats.emaMs / 1000).toStringAsFixed(2)}s / ${(targetMs / 1000).toStringAsFixed(1)}s · W ${stats.priorityWeight.toStringAsFixed(2)} · Elo ${stats.elo}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: wColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onDrill,
                child: Text(
                  focusCta,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: p.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: mastery / 100.0,
                    minHeight: 6,
                    backgroundColor: p.cardBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(wColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$mastery%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: wColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: p.accent,
      backgroundColor: p.cardBg,
      labelStyle: TextStyle(
        color: selected ? p.onAccent : p.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      side: BorderSide(color: p.cardBorder),
      onSelected: (_) => onTap(),
    );
  }
}

class _ItemMatrixGrid extends StatelessWidget {
  const _ItemMatrixGrid({
    required this.tabIndex,
    required this.profile,
    required this.isArabic,
  });

  final int tabIndex;
  final AdaptiveProfile profile;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = switch (tabIndex) {
      0 => [for (var n = 2; n <= 30; n++) ('sq_$n', '$n²', '${n * n}')],
      1 => [for (var n = 2; n <= 15; n++) ('cb_$n', '$n³', '${n * n * n}')],
      2 => [for (var n = 2; n <= 30; n++) ('sqrt_$n', '√${n * n}', '$n')],
      _ => [for (var n = 2; n <= 15; n++) ('cbrt_$n', '³√${n * n * n}', '$n')],
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 82,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.05,
      ),
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final (key, label, ans) = items[idx];
        final rec = profile.itemMastery[key];
        final mastered = rec?.mastered ?? false;
        final isWeak =
            rec != null && !mastered && (rec.mistakes > 0 || rec.lastMs > 1500);

        final bg = mastered
            ? p.fasterGreen.withValues(alpha: 0.16)
            : isWeak
            ? p.slowerRed.withValues(alpha: 0.13)
            : p.cardBg;
        final border = mastered
            ? p.fasterGreen
            : isWeak
            ? p.slowerRed
            : p.cardBorder;

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            final msg = rec == null
                ? '$label = $ans'
                : '$label = $ans · ${isArabic ? 'أفضل' : 'Best'} ${(rec.bestMs / 1000).toStringAsFixed(2)}s · ${rec.consecutiveFastHits}/3';
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(msg, textDirection: TextDirection.ltr),
                  duration: const Duration(seconds: 2),
                ),
              );
          },
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: mastered
                          ? p.fasterGreen
                          : isWeak
                          ? p.slowerRed
                          : p.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mastered
                      ? '★'
                      : rec == null
                      ? '—'
                      : '${(rec.bestMs / 1000).toStringAsFixed(1)}s',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: mastered ? p.gold : p.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
