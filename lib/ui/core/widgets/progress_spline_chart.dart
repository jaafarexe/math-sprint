import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/workout_run.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

class ProgressSplineChart extends StatefulWidget {
  const ProgressSplineChart({
    super.key,
    required this.runs,
    required this.strings,
  });

  final List<WorkoutRun> runs;
  final AppStrings strings;

  @override
  State<ProgressSplineChart> createState() => _ProgressSplineChartState();
}

class _ProgressSplineChartState extends State<ProgressSplineChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Last 10 runs ordered oldest -> newest (left -> right)
    final chronological = widget.runs.take(10).toList().reversed.toList();

    if (chronological.isEmpty) {
      return SizedBox(
        height: 145,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.strings.noRunsYet,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ),
      );
    }

    // Score higher = better (faster msPerQuestion, or higher solvedCount for time attack)
    final scores = chronological.map((r) {
      if (r.isTimeAttack) return r.solvedCount.toDouble();
      final msPerQ = max(120.0, r.msPerQuestion);
      return 60000.0 / msPerQ; // questions per minute
    }).toList();

    final selectedRun =
        _selectedIndex != null && _selectedIndex! < chronological.length
        ? chronological[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selectedRun != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      selectedRun.isTimeAttack
                          ? '${selectedRun.solvedCount} Q · ${widget.strings.formatShortDate(selectedRun.completedAt)}'
                          : '${widget.strings.formatDuration(selectedRun.durationMs)} · ${(selectedRun.accuracy * 100).round()}% · ${widget.strings.formatShortDate(selectedRun.completedAt)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 145,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    if (chronological.length == 1) {
                      setState(() => _selectedIndex = 0);
                      return;
                    }
                    const padH = 14.0;
                    final w = constraints.maxWidth - padH * 2;
                    final dx = (details.localPosition.dx - padH).clamp(0.0, w);
                    final idx = ((dx / w) * (chronological.length - 1)).round();
                    setState(
                      () => _selectedIndex = idx.clamp(
                        0,
                        chronological.length - 1,
                      ),
                    );
                  },
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 145),
                    painter: _SplinePainter(
                      scores: scores,
                      accent: p.accent,
                      cardBg: p.cardBg,
                      gridColor: p.cardBorder,
                      selectedIndex: _selectedIndex,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SplinePainter extends CustomPainter {
  _SplinePainter({
    required this.scores,
    required this.accent,
    required this.cardBg,
    required this.gridColor,
    required this.selectedIndex,
  });

  final List<double> scores;
  final Color accent;
  final Color cardBg;
  final Color gridColor;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 14.0;
    const padRight = 14.0;
    const padTop = 18.0;
    const padBottom = 16.0;

    final chartW = max(1.0, size.width - padLeft - padRight);
    final chartH = max(1.0, size.height - padTop - padBottom);

    // Horizontal grid lines
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.75)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = padTop + (chartH * i / 4);
      canvas.drawLine(
        Offset(padLeft, y),
        Offset(size.width - padRight, y),
        gridPaint,
      );
    }

    final minScore = scores.reduce(min);
    final maxScore = scores.reduce(max);
    final span = max(0.001, maxScore - minScore);

    final points = <Offset>[];
    for (var i = 0; i < scores.length; i++) {
      final x = scores.length == 1
          ? padLeft + chartW / 2
          : padLeft + (chartW * i / (scores.length - 1));
      final norm = scores.length == 1
          ? 0.65
          : ((scores[i] - minScore) / span) * 0.72 + 0.14;
      final y = padTop + chartH * (1.0 - norm);
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 0; i < points.length - 1; i++) {
        final p0 = i > 0 ? points[i - 1] : points[i];
        final p1 = points[i];
        final p2 = points[i + 1];
        final p3 = i + 2 < points.length ? points[i + 2] : p2;

        const tension = 0.22;
        final cp1x = p1.dx + (p2.dx - p0.dx) * tension;
        final cp1y = (p1.dy + (p2.dy - p0.dy) * tension).clamp(
          padTop,
          padTop + chartH,
        );
        final cp2x = p2.dx - (p3.dx - p1.dx) * tension;
        final cp2y = (p2.dy - (p3.dy - p1.dy) * tension).clamp(
          padTop,
          padTop + chartH,
        );

        linePath.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, padTop + chartH)
        ..lineTo(points.first.dx, padTop + chartH)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.28),
            accent.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(padLeft, padTop, chartW, chartH));

      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(linePath, strokePaint);
    }

    // Draw point markers
    final dotPaint = Paint()..color = accent;
    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final isLast = i == points.length - 1;
      final isSelected = selectedIndex == i;

      if (isLast || isSelected) {
        canvas.drawCircle(pt, isSelected ? 6.5 : 5.5, Paint()..color = cardBg);
        canvas.drawCircle(
          pt,
          isSelected ? 6.5 : 5.5,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      } else {
        canvas.drawCircle(pt, 3.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplinePainter oldDelegate) {
    return oldDelegate.scores != scores ||
        oldDelegate.accent != accent ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
