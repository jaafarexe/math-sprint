import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/ui/core/theme/app_theme.dart';

/// Soft static luminous backdrop so Liquid Glass surfaces refract genuine depth
/// without distracting motion (aligned with Apple's calm-motion & OLED guidance).
class LiquidAmbientBackdrop extends StatelessWidget {
  const LiquidAmbientBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(color: p.scaffoldBg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (p.useLiquidGlass) ...[
            Positioned(
              top: -110,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 310,
                  height: 310,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.ambientOrbA,
                        p.ambientOrbA.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 260,
              left: -100,
              child: IgnorePointer(
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.ambientOrbB,
                        p.ambientOrbB.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              right: -40,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.ambientOrbA.withValues(alpha: p.isOled ? 0.06 : 0.12),
                        p.ambientOrbA.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// Real frosted Liquid Glass surface with BackdropFilter blur, translucent sheen,
/// bright top specular edge, and automatic solid-frost degradation when glass is off.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.blurSigma = 18,
    this.padding,
    this.tintColor,
    this.borderColor,
    this.elevated = true,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final Color? borderColor;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(borderRadius);
    final effectiveFill =
        tintColor ?? (p.useLiquidGlass ? p.glassBg : p.cardBg);
    final topRim = p.useLiquidGlass ? p.glassHighlight : p.cardBorder;
    final outerBorder = borderColor ?? p.cardBorder;

    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: p.useLiquidGlass
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(effectiveFill, topRim, p.isDark ? 0.08 : 0.28)!,
                  effectiveFill,
                ],
              )
            : null,
        color: p.useLiquidGlass ? null : effectiveFill,
        border: Border.all(
          color: borderColor ?? (p.useLiquidGlass ? outerBorder : p.cardBorder),
          width: 1,
        ),
        boxShadow: elevated && !p.isOled
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: p.isDark ? 0.28 : 0.055,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                if (!p.isDark && p.useLiquidGlass)
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.65),
                    blurRadius: 1,
                    offset: const Offset(0, -0.5),
                  ),
              ]
            : null,
      ),
      child: child,
    );

    if (!p.useLiquidGlass) {
      return ClipRRect(borderRadius: radius, child: inner);
    }

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: inner,
      ),
    );
  }
}

/// Instant pointer-down spring pressable implementing Apple's Fluid Interfaces
/// rule: respond immediately on touch-down with zero release lag.
class LiquidSpringPressable extends StatefulWidget {
  const LiquidSpringPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
    this.borderRadius = 20,
  });

  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;
  final double borderRadius;

  @override
  State<LiquidSpringPressable> createState() => _LiquidSpringPressableState();
}

class _LiquidSpringPressableState extends State<LiquidSpringPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? widget.pressedScale : 1.0,
          duration: Duration(milliseconds: _pressed ? 65 : 220),
          curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.88 : 1.0,
            duration: const Duration(milliseconds: 65),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
