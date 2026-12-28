import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';

class SoftSquareButton extends StatelessWidget {
  const SoftSquareButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
    this.size = 42,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(14);
    final inner = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: p.useLiquidGlass
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    p.glassBg,
                    p.glassHighlight,
                    p.isDark ? 0.12 : 0.35,
                  )!,
                  p.glassBg,
                ],
              )
            : null,
        color: p.useLiquidGlass ? null : p.cardBg,
        border: Border.all(
          color: p.useLiquidGlass && !p.isDark
              ? Colors.white.withValues(alpha: 0.72)
              : p.cardBorder,
          width: 1,
        ),
        boxShadow: p.isOled
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.25 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Icon(icon, size: 20, color: iconColor ?? p.accent),
    );

    final glass = p.useLiquidGlass
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: inner,
            ),
          )
        : inner;

    final btn = LiquidSpringPressable(
      onTap: onTap,
      pressedScale: 0.91,
      child: glass,
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip, child: btn);
    }
    return btn;
  }
}

class SoftBackButton extends StatelessWidget {
  const SoftBackButton({super.key, required this.onTap, this.tooltip});

  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SoftSquareButton(
      icon: isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
      onTap: onTap,
      tooltip: tooltip,
    );
  }
}
