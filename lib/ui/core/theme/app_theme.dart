import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/app_settings.dart';

class _ColorSeedSpec {
  const _ColorSeedSpec({
    required this.accentLight,
    required this.accentDark,
    required this.heroLight,
    required this.heroDark,
    required this.lightTint,
    required this.darkTint,
    required this.orbA,
    required this.orbB,
    required this.swatchTop,
    required this.swatchBottom,
  });

  final Color accentLight;
  final Color accentDark;
  final Color heroLight;
  final Color heroDark;
  final Color lightTint;
  final Color darkTint;
  final Color orbA;
  final Color orbB;
  final Color swatchTop;
  final Color swatchBottom;
}

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.isOled,
    required this.useLiquidGlass,
    required this.scaffoldBg,
    required this.cardBg,
    required this.cardBorder,
    required this.glassBg,
    required this.glassHighlight,
    required this.heroBg,
    required this.heroSubtleBg,
    required this.onHero,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.fasterGreen,
    required this.slowerRed,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.keypadBg,
    required this.keypadKeyBg,
    required this.ambientOrbA,
    required this.ambientOrbB,
  });

  final bool isDark;
  final bool isOled;
  final bool useLiquidGlass;
  final Color scaffoldBg;
  final Color cardBg;
  final Color cardBorder;
  final Color glassBg;
  final Color glassHighlight;
  final Color heroBg;
  final Color heroSubtleBg;
  final Color onHero;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color fasterGreen;
  final Color slowerRed;
  final Color gold;
  final Color silver;
  final Color bronze;
  final Color keypadBg;
  final Color keypadKeyBg;
  final Color ambientOrbA;
  final Color ambientOrbB;

  @override
  AppPalette copyWith({
    bool? isDark,
    bool? isOled,
    bool? useLiquidGlass,
    Color? scaffoldBg,
    Color? cardBg,
    Color? cardBorder,
    Color? glassBg,
    Color? glassHighlight,
    Color? heroBg,
    Color? heroSubtleBg,
    Color? onHero,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? fasterGreen,
    Color? slowerRed,
    Color? gold,
    Color? silver,
    Color? bronze,
    Color? keypadBg,
    Color? keypadKeyBg,
    Color? ambientOrbA,
    Color? ambientOrbB,
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      isOled: isOled ?? this.isOled,
      useLiquidGlass: useLiquidGlass ?? this.useLiquidGlass,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      cardBorder: cardBorder ?? this.cardBorder,
      glassBg: glassBg ?? this.glassBg,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      heroBg: heroBg ?? this.heroBg,
      heroSubtleBg: heroSubtleBg ?? this.heroSubtleBg,
      onHero: onHero ?? this.onHero,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      fasterGreen: fasterGreen ?? this.fasterGreen,
      slowerRed: slowerRed ?? this.slowerRed,
      gold: gold ?? this.gold,
      silver: silver ?? this.silver,
      bronze: bronze ?? this.bronze,
      keypadBg: keypadBg ?? this.keypadBg,
      keypadKeyBg: keypadKeyBg ?? this.keypadKeyBg,
      ambientOrbA: ambientOrbA ?? this.ambientOrbA,
      ambientOrbB: ambientOrbB ?? this.ambientOrbB,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      isOled: t < 0.5 ? isOled : other.isOled,
      useLiquidGlass: t < 0.5 ? useLiquidGlass : other.useLiquidGlass,
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      glassBg: Color.lerp(glassBg, other.glassBg, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
      heroBg: Color.lerp(heroBg, other.heroBg, t)!,
      heroSubtleBg: Color.lerp(heroSubtleBg, other.heroSubtleBg, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      fasterGreen: Color.lerp(fasterGreen, other.fasterGreen, t)!,
      slowerRed: Color.lerp(slowerRed, other.slowerRed, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      silver: Color.lerp(silver, other.silver, t)!,
      bronze: Color.lerp(bronze, other.bronze, t)!,
      keypadBg: Color.lerp(keypadBg, other.keypadBg, t)!,
      keypadKeyBg: Color.lerp(keypadKeyBg, other.keypadKeyBg, t)!,
      ambientOrbA: Color.lerp(ambientOrbA, other.ambientOrbA, t)!,
      ambientOrbB: Color.lerp(ambientOrbB, other.ambientOrbB, t)!,
    );
  }
}

class AppThemes {
  const AppThemes._();

  static const Map<AppThemeColor, _ColorSeedSpec> _specs = {
    // ── Oceanic Sapphire (Refined Apple Pacific Blue) ──
    AppThemeColor.oceanicBlue: _ColorSeedSpec(
      accentLight: Color(0xFF0A6FA3),
      accentDark: Color(0xFF3AB8F0),
      heroLight: Color(0xFF0A3653),
      heroDark: Color(0xFF0D2D44),
      lightTint: Color(0xFFEEF4F9),
      darkTint: Color(0xFF0A131C),
      orbA: Color(0xFF38BDF8),
      orbB: Color(0xFF0A6FA3),
      swatchTop: Color(0xFF0A3653),
      swatchBottom: Color(0xFF2FA8E0),
    ),
    // ── Black Titanium (iPhone Pro Graphite & Silver) ──
    AppThemeColor.blackTitanium: _ColorSeedSpec(
      accentLight: Color(0xFF262A30),
      accentDark: Color(0xFFC5CCD4),
      heroLight: Color(0xFF1A1D21),
      heroDark: Color(0xFF1D2025),
      lightTint: Color(0xFFF2F3F5),
      darkTint: Color(0xFF0C0D10),
      orbA: Color(0xFF8E96A0),
      orbB: Color(0xFF3C424B),
      swatchTop: Color(0xFF16181B),
      swatchBottom: Color(0xFF5D646E),
    ),
    // ── Natural Titanium (Brushed Warm Stone & Platinum) ──
    AppThemeColor.naturalTitanium: _ColorSeedSpec(
      accentLight: Color(0xFF6B655B),
      accentDark: Color(0xFFD0C7B9),
      heroLight: Color(0xFF3B3731),
      heroDark: Color(0xFF2C2924),
      lightTint: Color(0xFFF5F3EF),
      darkTint: Color(0xFF12110E),
      orbA: Color(0xFFC2B7A5),
      orbB: Color(0xFF7D766B),
      swatchTop: Color(0xFF5C564D),
      swatchBottom: Color(0xFFC2B8A8),
    ),
    // ── Desert Titanium (Warm Champagne Bronze-Gold) ──
    AppThemeColor.desertTitanium: _ColorSeedSpec(
      accentLight: Color(0xFFA07443),
      accentDark: Color(0xFFE0BA8C),
      heroLight: Color(0xFF4F3820),
      heroDark: Color(0xFF362516),
      lightTint: Color(0xFFF9F4EE),
      darkTint: Color(0xFF14100B),
      orbA: Color(0xFFD4A36A),
      orbB: Color(0xFF916136),
      swatchTop: Color(0xFF7A5531),
      swatchBottom: Color(0xFFDDB585),
    ),
    // ── Alpine Emerald (Apple Watch Ultra Forest Jade) ──
    AppThemeColor.emeraldForest: _ColorSeedSpec(
      accentLight: Color(0xFF0F7A5D),
      accentDark: Color(0xFF34D399),
      heroLight: Color(0xFF0A3D30),
      heroDark: Color(0xFF0B2E25),
      lightTint: Color(0xFFEEF6F3),
      darkTint: Color(0xFF081410),
      orbA: Color(0xFF34D399),
      orbB: Color(0xFF0F7A5D),
      swatchTop: Color(0xFF0A3D30),
      swatchBottom: Color(0xFF26B88C),
    ),
    // ── Royal Indigo (Deep Midnight Sapphire-Iris) ──
    AppThemeColor.royalIndigo: _ColorSeedSpec(
      accentLight: Color(0xFF4550C4),
      accentDark: Color(0xFF8C97FF),
      heroLight: Color(0xFF1D2258),
      heroDark: Color(0xFF181C42),
      lightTint: Color(0xFFF1F2FA),
      darkTint: Color(0xFF0B0C1A),
      orbA: Color(0xFF818CF8),
      orbB: Color(0xFF4338CA),
      swatchTop: Color(0xFF1D2258),
      swatchBottom: Color(0xFF6B78EB),
    ),
    // ── Sunset Amber (Luxury Copper-Terracotta) ──
    AppThemeColor.sunsetAmber: _ColorSeedSpec(
      accentLight: Color(0xFFC4552D),
      accentDark: Color(0xFFFF8C61),
      heroLight: Color(0xFF5A2313),
      heroDark: Color(0xFF3A1A10),
      lightTint: Color(0xFFFAF2EE),
      darkTint: Color(0xFF150C09),
      orbA: Color(0xFFFB923C),
      orbB: Color(0xFFC2410C),
      swatchTop: Color(0xFF702815),
      swatchBottom: Color(0xFFEA7447),
    ),
    // ── Rose Quartz (Muted Silk Rose & Graphite) ──
    AppThemeColor.roseQuartz: _ColorSeedSpec(
      accentLight: Color(0xFFA84E6F),
      accentDark: Color(0xFFF49AB8),
      heroLight: Color(0xFF4F2134),
      heroDark: Color(0xFF341824),
      lightTint: Color(0xFFFAF2F5),
      darkTint: Color(0xFF150A0F),
      orbA: Color(0xFFF472B6),
      orbB: Color(0xFF9D174D),
      swatchTop: Color(0xFF6B2844),
      swatchBottom: Color(0xFFE07BA0),
    ),
  };

  static (Color, Color) swatchColors(AppThemeColor color) {
    final s = _specs[color]!;
    return (s.swatchTop, s.swatchBottom);
  }

  static AppPalette paletteFromSettings(AppSettings settings) {
    return paletteFor(
      color: settings.themeColor,
      appearance: settings.appearanceMode,
      surface: settings.surfaceMode,
      useLiquidGlass: settings.liquidGlassEnabled,
    );
  }

  static AppPalette paletteFor({
    required AppThemeColor color,
    required ThemeAppearanceMode appearance,
    required ThemeContrastSurface surface,
    bool useLiquidGlass = true,
  }) {
    final spec = _specs[color]!;
    final isDark = appearance == ThemeAppearanceMode.dark;
    final isOled = surface == ThemeContrastSurface.oled;

    final accent = isDark ? spec.accentDark : spec.accentLight;
    final onAccent = isDark
        ? (accent.computeLuminance() > 0.45
              ? const Color(0xFF0A0D12)
              : Colors.white)
        : Colors.white;

    final scaffoldBg = isDark
        ? (isOled ? const Color(0xFF000000) : spec.darkTint)
        : (isOled ? const Color(0xFFFFFFFF) : spec.lightTint);

    final cardBg = isDark
        ? (isOled
              ? const Color(0xFF0E1014)
              : Color.lerp(spec.darkTint, Colors.white, 0.065)!)
        : Colors.white;

    final glassBg = isDark
        ? (isOled
              ? const Color(0xFF101318).withValues(alpha: 0.72)
              : Colors.white.withValues(alpha: 0.085))
        : (isOled
              ? Colors.white.withValues(alpha: 0.90)
              : Colors.white.withValues(alpha: 0.72));

    final cardBorder = isDark
        ? (isOled
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.11))
        : (isOled
              ? Colors.black.withValues(alpha: 0.10)
              : Colors.black.withValues(alpha: 0.06));

    final glassHighlight = isDark
        ? Colors.white.withValues(alpha: isOled ? 0.24 : 0.20)
        : Colors.white.withValues(alpha: 0.92);

    final heroBg = isDark
        ? (isOled
              ? Color.lerp(const Color(0xFF0B0E14), spec.heroDark, 0.65)!
              : spec.heroDark)
        : spec.heroLight;

    final heroSubtleBg = Colors.white.withValues(alpha: isDark ? 0.12 : 0.14);

    final accentSoft = isDark
        ? accent.withValues(alpha: 0.18)
        : accent.withValues(alpha: 0.10);

    final textPrimary = isDark
        ? (isOled ? Colors.white : const Color(0xFFF3F6F9))
        : const Color(0xFF101820);

    final textSecondary = isDark
        ? (isOled ? const Color(0xFFA0A8B3) : const Color(0xFF98A6B5))
        : const Color(0xFF5D6B78);

    final keypadBg = isDark
        ? (isOled
              ? const Color(0xFF08090B).withValues(alpha: 0.88)
              : Color.lerp(
                  spec.darkTint,
                  Colors.black,
                  0.28,
                )!.withValues(alpha: 0.82))
        : (isOled
              ? const Color(0xFFF5F6F8).withValues(alpha: 0.90)
              : Colors.white.withValues(alpha: 0.62));

    final keypadKeyBg = isDark
        ? (isOled
              ? const Color(0xFF181B21).withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.11))
        : Colors.white.withValues(alpha: 0.88);

    final orbOpacityA = isDark
        ? (isOled ? 0.14 : 0.24)
        : (isOled ? 0.08 : 0.20);
    final orbOpacityB = isDark
        ? (isOled ? 0.10 : 0.18)
        : (isOled ? 0.05 : 0.15);

    return AppPalette(
      isDark: isDark,
      isOled: isOled,
      useLiquidGlass: useLiquidGlass,
      scaffoldBg: scaffoldBg,
      cardBg: cardBg,
      cardBorder: cardBorder,
      glassBg: glassBg,
      glassHighlight: glassHighlight,
      heroBg: heroBg,
      heroSubtleBg: heroSubtleBg,
      onHero: Colors.white,
      accent: accent,
      accentSoft: accentSoft,
      onAccent: onAccent,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      fasterGreen: isDark ? const Color(0xFF34D399) : const Color(0xFF128C60),
      slowerRed: isDark ? const Color(0xFFF87171) : const Color(0xFFD63B3B),
      gold: isDark ? const Color(0xFFF4C542) : const Color(0xFFE0AE2C),
      silver: isDark ? const Color(0xFFB4BDC7) : const Color(0xFF9AA4AF),
      bronze: isDark ? const Color(0xFFD48458) : const Color(0xFFB86D43),
      keypadBg: keypadBg,
      keypadKeyBg: keypadKeyBg,
      ambientOrbA: spec.orbA.withValues(alpha: orbOpacityA),
      ambientOrbB: spec.orbB.withValues(alpha: orbOpacityB),
    );
  }

  static ThemeData buildTheme(AppSettings settings) {
    final p = paletteFromSettings(settings);
    final base = p.isDark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: p.scaffoldBg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      colorScheme:
          (p.isDark ? const ColorScheme.dark() : const ColorScheme.light())
              .copyWith(
                primary: p.accent,
                onPrimary: p.onAccent,
                surface: p.cardBg,
                onSurface: p.textPrimary,
                secondary: p.heroBg,
                onSecondary: p.onHero,
                error: p.slowerRed,
              ),
      cardColor: p.cardBg,
      dividerColor: p.cardBorder,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ??
      AppThemes.paletteFor(
        color: AppThemeColor.oceanicBlue,
        appearance: ThemeAppearanceMode.light,
        surface: ThemeContrastSurface.standard,
      );
}
