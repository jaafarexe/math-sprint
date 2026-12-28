import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';

class ModeTile extends StatelessWidget {
  const ModeTile({
    super.key,
    required this.meta,
    required this.title,
    required this.onTap,
    this.width,
    this.height = 94,
  });

  final ExerciseModeMeta meta;
  final String title;
  final VoidCallback onTap;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isSolid = meta.isSolidAccentTile;
    final fgColor = isSolid ? p.onAccent : p.accent;
    final labelColor = isSolid ? p.onAccent : p.textPrimary;

    final solidTop = Color.lerp(p.accent, Colors.white, 0.16)!;
    final solidBottom = Color.lerp(p.accent, Colors.black, 0.10)!;

    return LiquidSpringPressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: isSolid
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [solidTop, p.accent, solidBottom],
                )
              : (p.useLiquidGlass
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(
                            p.glassBg,
                            p.glassHighlight,
                            p.isDark ? 0.10 : 0.35,
                          )!,
                          p.glassBg,
                        ],
                      )
                    : null),
          color: (!isSolid && !p.useLiquidGlass) ? p.cardBg : null,
          border: Border.all(
            color: isSolid
                ? Colors.white.withValues(alpha: p.isDark ? 0.22 : 0.30)
                : (p.useLiquidGlass && !p.isDark
                      ? Colors.white.withValues(alpha: 0.78)
                      : p.cardBorder),
            width: 1,
          ),
          boxShadow: p.isOled
              ? null
              : [
                  BoxShadow(
                    color: (isSolid ? p.accent : Colors.black).withValues(
                      alpha: isSolid
                          ? (p.isDark ? 0.32 : 0.26)
                          : (p.isDark ? 0.24 : 0.055),
                    ),
                    blurRadius: isSolid ? 16 : 12,
                    offset: Offset(0, isSolid ? 6 : 4),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: _ModeGraphic(modeId: meta.id, color: fgColor),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeGraphic extends StatelessWidget {
  const _ModeGraphic({required this.modeId, required this.color});

  final ExerciseModeId modeId;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: switch (modeId) {
        ExerciseModeId.addition => Icon(
          Icons.add_rounded,
          color: color,
          size: 32,
        ),
        ExerciseModeId.subtraction => Icon(
          Icons.remove_rounded,
          color: color,
          size: 32,
        ),
        ExerciseModeId.multiply => Icon(
          Icons.close_rounded,
          color: color,
          size: 30,
        ),
        ExerciseModeId.division => CustomPaint(
          size: const Size(26, 26),
          painter: _DivisionSymbolPainter(color),
        ),
        ExerciseModeId.addSub => Text(
          'x+y',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
            fontStyle: FontStyle.italic,
          ),
        ),
        ExerciseModeId.multDiv => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'x',
              style: TextStyle(
                fontSize: 13,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: color,
                fontStyle: FontStyle.italic,
              ),
            ),
            Container(
              width: 16,
              height: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Text(
              'y',
              style: TextStyle(
                fontSize: 13,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: color,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        ExerciseModeId.mixed => CustomPaint(
          size: const Size(28, 28),
          painter: _MixedQuadrantPainter(color),
        ),
        ExerciseModeId.sqRoot => Text(
          '√x',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        ExerciseModeId.exponents => RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            children: const [
              TextSpan(text: 'x'),
              TextSpan(text: '2', style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
        ExerciseModeId.cubeRoot => Text(
          '³√x',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        ExerciseModeId.missingNumber => Text(
          '? =',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        ExerciseModeId.fracToPercent => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '1',
              style: TextStyle(
                fontSize: 12,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Container(
              width: 15,
              height: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              color: color,
            ),
            Text(
              '2',
              style: TextStyle(
                fontSize: 12,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        ExerciseModeId.percentToFrac || ExerciseModeId.percentOfNum => Icon(
          Icons.percent_rounded,
          color: color,
          size: 26,
        ),
        ExerciseModeId.dailyPlan => Text(
          '30D',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        ExerciseModeId.hybridSprint => Text(
          '√+×',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        ExerciseModeId.custom => Icon(
          Icons.tune_rounded,
          color: color,
          size: 28,
        ),
        ExerciseModeId.memory => Icon(
          Icons.psychology_rounded,
          color: color,
          size: 29,
        ),
        ExerciseModeId.timeAttack => Icon(
          Icons.timer_rounded,
          color: color,
          size: 28,
        ),
        _ => Icon(Icons.bolt_rounded, color: color, size: 28),
      },
    );
  }
}

class _DivisionSymbolPainter extends CustomPainter {
  _DivisionSymbolPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 19, height: 3),
        const Radius.circular(1.5),
      ),
      paint,
    );
    canvas.drawCircle(Offset(cx, cy - 7), 2.3, paint);
    canvas.drawCircle(Offset(cx, cy + 7), 2.3, paint);
  }

  @override
  bool shouldRepaint(covariant _DivisionSymbolPainter old) =>
      old.color != color;
}

class _MixedQuadrantPainter extends CustomPainter {
  _MixedQuadrantPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, 2), Offset(cx, size.height - 2), linePaint);
    canvas.drawLine(Offset(2, cy), Offset(size.width - 2, cy), linePaint);

    void drawMini(String txt, Offset center) {
      final tp = TextPainter(
        text: TextSpan(
          text: txt,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }

    drawMini('+', Offset(cx - 7, cy - 7));
    drawMini('×', Offset(cx + 7, cy - 7));
    drawMini('−', Offset(cx - 7, cy + 7));
    drawMini('÷', Offset(cx + 7, cy + 7));
  }

  @override
  bool shouldRepaint(covariant _MixedQuadrantPainter old) => old.color != color;
}
