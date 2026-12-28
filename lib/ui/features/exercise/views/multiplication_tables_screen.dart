import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/exercise/views/arena_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class MultiplicationTablesScreen extends StatefulWidget {
  const MultiplicationTablesScreen({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  State<MultiplicationTablesScreen> createState() =>
      _MultiplicationTablesScreenState();
}

class _MultiplicationTablesScreenState
    extends State<MultiplicationTablesScreen> {
  int _selectedRangeIndex = 0; // 0: 1-12, 1: 13-25, 2: 26-50, 3: 1-50
  int _maxFactor = 12;

  (int, int) get _currentRange => switch (_selectedRangeIndex) {
    0 => (1, 12),
    1 => (13, 25),
    2 => (26, 50),
    _ => (1, 50),
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.homeViewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = widget.homeViewModel.strings;
        final mastered = widget.homeViewModel.appSettings.masteredTables;
        final (minT, maxT) = _currentRange;
        final tables = [for (var i = minT; i <= maxT; i++) i];

        final rangeLabels = [
          s.range1to12,
          s.range13to25,
          s.range26to50,
          s.range1to50,
        ];

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.tablesTitle,
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800,
                                      color: p.textPrimary,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  Text(
                                    s.tablesSubtitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Toggle x12 / x20
                            SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 12, label: Text('×12')),
                                ButtonSegment(value: 20, label: Text('×20')),
                              ],
                              selected: {_maxFactor},
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                selectedBackgroundColor: p.accent,
                                selectedForegroundColor: p.onAccent,
                                visualDensity: VisualDensity.compact,
                              ),
                              onSelectionChanged: (val) =>
                                  setState(() => _maxFactor = val.first),
                            ),
                          ],
                        ),
                      ),

                      // Range Filter Chips
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (var idx = 0; idx < rangeLabels.length; idx++)
                                ChoiceChip(
                                  label: Text(rangeLabels[idx]),
                                  selected: _selectedRangeIndex == idx,
                                  selectedColor: p.accent,
                                  backgroundColor: p.useLiquidGlass
                                      ? p.glassBg
                                      : p.cardBg,
                                  labelStyle: TextStyle(
                                    color: _selectedRangeIndex == idx
                                        ? p.onAccent
                                        : p.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                  side: BorderSide(color: p.cardBorder),
                                  onSelected: (_) =>
                                      setState(() => _selectedRangeIndex = idx),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Grid of Tables 1..50
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 112,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: 1.08,
                              ),
                          itemCount: tables.length,
                          itemBuilder: (context, index) {
                            final t = tables[index];
                            final isMastered = mastered.contains(t);
                            return LiquidSpringPressable(
                              pressedScale: 0.94,
                              onTap: () => _openTableStudySheet(context, t),
                              child: LiquidGlassSurface(
                                borderRadius: 19,
                                blurSigma: 12,
                                tintColor: isMastered ? p.accent : null,
                                borderColor: isMastered
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : null,
                                child: Stack(
                                  children: [
                                    if (isMastered)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: p.gold,
                                        ),
                                      ),
                                    Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '$t',
                                            style: TextStyle(
                                              fontSize: 26,
                                              fontWeight: FontWeight.w800,
                                              color: isMastered
                                                  ? p.onAccent
                                                  : p.accent,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            '× 1..$_maxFactor',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: isMastered
                                                  ? p.onAccent.withValues(
                                                      alpha: 0.85,
                                                    )
                                                  : p.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Practice Range CTA
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.heroBg,
                            foregroundColor: p.onHero,
                            minimumSize: const Size.fromHeight(54),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(
                            '${s.drillMode} (${rangeLabels[_selectedRangeIndex]})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ArenaScreen(
                                  modeId: ExerciseModeId.tables,
                                  homeViewModel: widget.homeViewModel,
                                  overrideSettings: const ExerciseSettings(
                                    questionCount: 20,
                                  ),
                                  tableMin: minT,
                                  tableMax: maxT,
                                  tableMaxFactor: _maxFactor,
                                ),
                              ),
                            );
                          },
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

  Future<void> _openTableStudySheet(BuildContext context, int table) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SingleTableSheet(
        table: table,
        maxFactor: _maxFactor,
        homeViewModel: widget.homeViewModel,
      ),
    );
  }
}

class _SingleTableSheet extends StatefulWidget {
  const _SingleTableSheet({
    required this.table,
    required this.maxFactor,
    required this.homeViewModel,
  });

  final int table;
  final int maxFactor;
  final HomeViewModel homeViewModel;

  @override
  State<_SingleTableSheet> createState() => _SingleTableSheetState();
}

class _SingleTableSheetState extends State<_SingleTableSheet> {
  bool _hideAnswers = false;
  final Set<int> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.homeViewModel.strings;
    final mastered = widget.homeViewModel.appSettings.masteredTables.contains(
      widget.table,
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: p.isOled ? const Color(0xFF07090D) : p.scaffoldBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(
            color: p.useLiquidGlass ? p.glassHighlight : p.cardBorder,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: p.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.tableNumberLabel(widget.table),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: s.isArabic
                        ? 'إخفاء النواتج للمراجعة'
                        : 'Hide answers',
                    onPressed: () => setState(() {
                      _hideAnswers = !_hideAnswers;
                      _revealed.clear();
                    }),
                    icon: Icon(
                      _hideAnswers
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: p.accent,
                    ),
                  ),
                  IconButton(
                    tooltip: s.isArabic ? 'تمييز كمتقن' : 'Mark mastered',
                    onPressed: () => widget.homeViewModel.markTableMastered(
                      widget.table,
                      !mastered,
                    ),
                    icon: Icon(
                      mastered ? Icons.star_rounded : Icons.star_border_rounded,
                      color: mastered ? p.gold : p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.75,
                ),
                itemCount: widget.maxFactor,
                itemBuilder: (_, idx) {
                  final f = idx + 1;
                  final ans = widget.table * f;
                  final visible = !_hideAnswers || _revealed.contains(f);
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _hideAnswers
                        ? () => setState(() => _revealed.add(f))
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${widget.table} × $f =',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: p.textSecondary,
                              ),
                            ),
                            Text(
                              visible ? '$ans' : '?',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: visible ? p.accent : p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.bolt_rounded),
                label: Text(
                  '${s.drillMode} · ${s.tableNumberLabel(widget.table)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ArenaScreen(
                        modeId: ExerciseModeId.tables,
                        homeViewModel: widget.homeViewModel,
                        overrideSettings: const ExerciseSettings(
                          questionCount: 15,
                        ),
                        tableMin: widget.table,
                        tableMax: widget.table,
                        tableMaxFactor: widget.maxFactor,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
