import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_settings.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.scaffoldBg,
    required this.cardBg,
    required this.cardBorder,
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
  });

  final bool isDark;
  final Color scaffoldBg;
  final Color cardBg;
  final Color cardBorder;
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

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? scaffoldBg,
    Color? cardBg,
    Color? cardBorder,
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
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      cardBorder: cardBorder ?? this.cardBorder,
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
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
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
    );
  }
}

class AppThemes {
  const AppThemes._();

  static AppPalette paletteFor(AppThemeId id) {
    return switch (id) {
      AppThemeId.oceanBlue => const AppPalette(
        isDark: false,
        scaffoldBg: Color(0xFFF3F6F9),
        cardBg: Color(0xFFFFFFFF),
        cardBorder: Color(0xFFE6EEF5),
        heroBg: Color(0xFF0C4261),
        heroSubtleBg: Color(0xFF205472),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFF177CA8),
        accentSoft: Color(0xFFE7F3F8),
        onAccent: Color(0xFFFFFFFF),
        textPrimary: Color(0xFF14232E),
        textSecondary: Color(0xFF607280),
        fasterGreen: Color(0xFF159A68),
        slowerRed: Color(0xFFDC4C4C),
        gold: Color(0xFFE2B53B),
        silver: Color(0xFF9AA4AF),
        bronze: Color(0xFFB86D43),
        keypadBg: Color(0xFFEAF0F5),
        keypadKeyBg: Color(0xFFFFFFFF),
      ),
      AppThemeId.midnightDark => const AppPalette(
        isDark: true,
        scaffoldBg: Color(0xFF0D1520),
        cardBg: Color(0xFF162231),
        cardBorder: Color(0xFF243549),
        heroBg: Color(0xFF10314B),
        heroSubtleBg: Color(0xFF1D4566),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFF29A4D8),
        accentSoft: Color(0xFF1C3549),
        onAccent: Color(0xFFFFFFFF),
        textPrimary: Color(0xFFF1F5F9),
        textSecondary: Color(0xFF94A3B8),
        fasterGreen: Color(0xFF22C58B),
        slowerRed: Color(0xFFF26666),
        gold: Color(0xFFF0C246),
        silver: Color(0xFFABB5C2),
        bronze: Color(0xFFC97B4F),
        keypadBg: Color(0xFF111B28),
        keypadKeyBg: Color(0xFF1D2C3F),
      ),
      AppThemeId.oledBlack => const AppPalette(
        isDark: true,
        scaffoldBg: Color(0xFF000000),
        cardBg: Color(0xFF111418),
        cardBorder: Color(0xFF22272E),
        heroBg: Color(0xFF0C2B40),
        heroSubtleBg: Color(0xFF1A3D57),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFF38BDF8),
        accentSoft: Color(0xFF142A3A),
        onAccent: Color(0xFF041421),
        textPrimary: Color(0xFFFFFFFF),
        textSecondary: Color(0xFF9CA3AF),
        fasterGreen: Color(0xFF34D399),
        slowerRed: Color(0xFFF87171),
        gold: Color(0xFFFBBF24),
        silver: Color(0xFF9CA3AF),
        bronze: Color(0xFFD97745),
        keypadBg: Color(0xFF090B0E),
        keypadKeyBg: Color(0xFF1A1F26),
      ),
      AppThemeId.emeraldFocus => const AppPalette(
        isDark: false,
        scaffoldBg: Color(0xFFF2F7F5),
        cardBg: Color(0xFFFFFFFF),
        cardBorder: Color(0xFFE0EDE7),
        heroBg: Color(0xFF0C4A39),
        heroSubtleBg: Color(0xFF1D5E4C),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFF158062),
        accentSoft: Color(0xFFE3F3ED),
        onAccent: Color(0xFFFFFFFF),
        textPrimary: Color(0xFF112620),
        textSecondary: Color(0xFF567067),
        fasterGreen: Color(0xFF15803D),
        slowerRed: Color(0xFFDC4C4C),
        gold: Color(0xFFE2B53B),
        silver: Color(0xFF9AA4AF),
        bronze: Color(0xFFB86D43),
        keypadBg: Color(0xFFE6EFEA),
        keypadKeyBg: Color(0xFFFFFFFF),
      ),
      AppThemeId.royalIndigo => const AppPalette(
        isDark: false,
        scaffoldBg: Color(0xFFF4F5FA),
        cardBg: Color(0xFFFFFFFF),
        cardBorder: Color(0xFFE4E7F4),
        heroBg: Color(0xFF1E2659),
        heroSubtleBg: Color(0xFF303974),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFF4252B5),
        accentSoft: Color(0xFFEAECEF),
        onAccent: Color(0xFFFFFFFF),
        textPrimary: Color(0xFF171B36),
        textSecondary: Color(0xFF606785),
        fasterGreen: Color(0xFF159A68),
        slowerRed: Color(0xFFDC4C4C),
        gold: Color(0xFFE2B53B),
        silver: Color(0xFF9AA4AF),
        bronze: Color(0xFFB86D43),
        keypadBg: Color(0xFFE9EBF5),
        keypadKeyBg: Color(0xFFFFFFFF),
      ),
      AppThemeId.warmSunset => const AppPalette(
        isDark: false,
        scaffoldBg: Color(0xFFFAF5F2),
        cardBg: Color(0xFFFFFFFF),
        cardBorder: Color(0xFFF2E4DC),
        heroBg: Color(0xFF6E2B19),
        heroSubtleBg: Color(0xFF873D29),
        onHero: Color(0xFFFFFFFF),
        accent: Color(0xFFD45B32),
        accentSoft: Color(0xFFFBEDE8),
        onAccent: Color(0xFFFFFFFF),
        textPrimary: Color(0xFF2B1812),
        textSecondary: Color(0xFF7D6056),
        fasterGreen: Color(0xFF159A68),
        slowerRed: Color(0xFFDC4C4C),
        gold: Color(0xFFE2B53B),
        silver: Color(0xFF9AA4AF),
        bronze: Color(0xFFB86D43),
        keypadBg: Color(0xFFF3E9E4),
        keypadKeyBg: Color(0xFFFFFFFF),
      ),
    };
  }

  static ThemeData buildTheme(AppThemeId id) {
    final p = paletteFor(id);
    final base = p.isDark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: p.scaffoldBg,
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
        backgroundColor: p.scaffoldBg,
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
      AppThemes.paletteFor(AppThemeId.oceanBlue);
}
