import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

/// Luxury Apple-inspired Theme Studio supporting live customization across:
///   8 Finishes (Black Titanium, Natural Titanium, Desert Titanium, Oceanic, etc.)
///   × Light / Dark
///   × Standard / OLED
///   × Liquid Glass toggle
class ThemeStudioSheet extends StatelessWidget {
  const ThemeStudioSheet({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final settings = viewModel.appSettings;
        final p = context.palette;
        final s = viewModel.strings;
        final ar = s.isArabic;

        final sheetBody = Container(
          decoration: BoxDecoration(
            color: p.useLiquidGlass
                ? (p.isDark
                      ? const Color(0xFF0E1117)
                            .withValues(alpha: p.isOled ? 0.90 : 0.80)
                      : Colors.white.withValues(alpha: 0.84))
                : p.cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(
                color: p.useLiquidGlass ? p.glassHighlight : p.cardBorder,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: p.textSecondary.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.theme,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.currentThemeSummary(settings),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p.accent,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Live Mini Preview Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(p.heroBg, Colors.white, 0.08)!,
                          p.heroBg,
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: p.gold,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jaafarmath',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                ar
                                    ? 'معاينة فورية للفخامة'
                                    : 'Live finish preview',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  fontSize: 12.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.start,
                            style: TextStyle(
                              color: p.onAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Appearance Mode: Light / Dark
                  Row(
                    children: [
                      Expanded(
                        child: _GlassOptionToggle(
                          icon: Icons.light_mode_rounded,
                          label: s.lightModeLabel,
                          selected: !settings.isDark,
                          onTap: () => viewModel.setAppearanceMode(
                            ThemeAppearanceMode.light,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GlassOptionToggle(
                          icon: Icons.dark_mode_rounded,
                          label: s.darkModeLabel,
                          selected: settings.isDark,
                          onTap: () => viewModel.setAppearanceMode(
                            ThemeAppearanceMode.dark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Surface Contrast: Standard / OLED
                  Row(
                    children: [
                      Expanded(
                        child: _GlassOptionToggle(
                          icon: Icons.layers_rounded,
                          label: s.standardSurfaceLabel,
                          selected: !settings.isOled,
                          onTap: () => viewModel.setSurfaceMode(
                            ThemeContrastSurface.standard,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GlassOptionToggle(
                          icon: Icons.brightness_2_rounded,
                          label: s.oledSurfaceLabel,
                          selected: settings.isOled,
                          onTap: () => viewModel.setSurfaceMode(
                            ThemeContrastSurface.oled,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Liquid Glass Switch
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.035),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.blur_on_rounded, color: p.accent, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.liquidGlassLabel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                              Text(
                                s.liquidGlassDesc,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: settings.liquidGlassEnabled,
                          activeThumbColor: p.onAccent,
                          activeTrackColor: p.accent,
                          onChanged: viewModel.setLiquidGlassEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 8 Luxury Color Finishes Grid
                  Text(
                    s.themeColorLabel,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.55,
                        ),
                    itemCount: AppThemeColor.values.length,
                    itemBuilder: (_, idx) {
                      final color = AppThemeColor.values[idx];
                      final (top, bottom) = AppThemes.swatchColors(color);
                      final selected = settings.themeColor == color;

                      return LiquidSpringPressable(
                        onTap: () => viewModel.setThemeColor(color),
                        pressedScale: 0.95,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: selected ? p.accentSoft : p.cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected ? p.accent : p.cardBorder,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [top, bottom],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 1.4,
                                  ),
                                ),
                                child: selected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    s.themeColorName(color),
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: p.onAccent,
                      minimumSize: const Size.fromHeight(52),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      s.done,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return p.useLiquidGlass
            ? ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: sheetBody,
                ),
              )
            : sheetBody;
      },
    );
  }
}

class _GlassOptionToggle extends StatelessWidget {
  const _GlassOptionToggle({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LiquidSpringPressable(
      onTap: onTap,
      pressedScale: 0.95,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: selected
              ? p.accent
              : (p.isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.04)),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? p.accent : p.cardBorder,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? p.onAccent : p.textSecondary,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.8,
                fontWeight: FontWeight.w700,
                color: selected ? p.onAccent : p.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
