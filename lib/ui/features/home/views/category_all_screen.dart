import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/mode_tile.dart';
import 'package:math_sprint/ui/features/exercise/views/custom_mode_sheet.dart';
import 'package:math_sprint/ui/features/exercise/views/exercise_detail_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class CategoryAllScreen extends StatelessWidget {
  const CategoryAllScreen({
    super.key,
    required this.category,
    required this.homeViewModel,
  });

  final ExerciseCategory category;
  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = homeViewModel.strings;
    final modes = ExerciseCatalog.allModesForCategory(category);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Row(
                    children: [
                      SoftBackButton(
                        onTap: () => Navigator.of(context).pop(),
                        tooltip: s.back,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          s.categoryTitle(category),
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    itemCount: modes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final meta = modes[idx];
                      final best = homeViewModel.bestTimeFor(meta.id);
                      return Material(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _openMode(context, meta),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: Row(
                              children: [
                                ModeTile(
                                  meta: meta,
                                  title: '',
                                  width: 66,
                                  height: 66,
                                  onTap: () => _openMode(context, meta),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.modeTitle(meta.id),
                                        style: TextStyle(
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        s.modeDescription(meta.id),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: p.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                      if (best != null) ...[
                                        const SizedBox(height: 6),
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            best.isTimeAttack
                                                ? 'Best: ${best.solvedCount} Q'
                                                : 'Best: ${s.formatDuration(best.durationMs)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: p.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  Directionality.of(context) ==
                                          TextDirection.rtl
                                      ? Icons.chevron_left_rounded
                                      : Icons.chevron_right_rounded,
                                  color: p.textSecondary,
                                ),
                              ],
                            ),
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
    );
  }

  void _openMode(BuildContext context, ExerciseModeMeta meta) {
    if (meta.id == ExerciseModeId.custom) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CustomModeScreen(homeViewModel: homeViewModel),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ExerciseDetailScreen(modeId: meta.id, homeViewModel: homeViewModel),
      ),
    );
  }
}
