import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';

void main() {
  group('3-axis Apple Theme Engine', () {
    test('All 32 finish × appearance × surface combinations build cleanly', () {
      for (final color in AppThemeColor.values) {
        for (final appearance in ThemeAppearanceMode.values) {
          for (final surface in ThemeContrastSurface.values) {
            final settings = AppSettings(
              themeColor: color,
              appearanceMode: appearance,
              surfaceMode: surface,
            );
            final palette = AppThemes.paletteFromSettings(settings);
            final theme = AppThemes.buildTheme(settings);

            expect(palette.isDark, appearance == ThemeAppearanceMode.dark);
            expect(palette.isOled, surface == ThemeContrastSurface.oled);
            if (palette.isDark && palette.isOled) {
              expect(palette.scaffoldBg, const Color(0xFF000000));
            }
            if (!palette.isDark && palette.isOled) {
              expect(palette.scaffoldBg, const Color(0xFFFFFFFF));
            }
            expect(theme.extension<AppPalette>(), isNotNull);
            expect(theme.splashFactory, NoSplash.splashFactory);
          }
        }
      }
    });

    test('Migrates legacy v1/v2 themeId values seamlessly', () {
      final oled = AppSettings.fromJson({'themeId': 'oledBlack'});
      expect(oled.themeColor, AppThemeColor.blackTitanium);
      expect(oled.appearanceMode, ThemeAppearanceMode.dark);
      expect(oled.surfaceMode, ThemeContrastSurface.oled);

      final midnight = AppSettings.fromJson({'themeId': 'midnightDark'});
      expect(midnight.themeColor, AppThemeColor.oceanicBlue);
      expect(midnight.appearanceMode, ThemeAppearanceMode.dark);
      expect(midnight.surfaceMode, ThemeContrastSurface.standard);

      final emerald = AppSettings.fromJson({'themeId': 'emeraldFocus'});
      expect(emerald.themeColor, AppThemeColor.emeraldForest);
      expect(emerald.isDark, isFalse);
    });

    test('Round-trips v3.0.0 settings and clamps follow-up hours', () {
      const original = AppSettings(
        themeColor: AppThemeColor.desertTitanium,
        appearanceMode: ThemeAppearanceMode.dark,
        surfaceMode: ThemeContrastSurface.oled,
        liquidGlassEnabled: false,
        reminderEnabled: true,
        reminderHour: 20,
        reminderMinute: 30,
        reminderPlanAware: true,
        reminderFollowUpEnabled: true,
        reminderFollowUpHours: 4,
      );

      final restored = AppSettings.fromJson(original.toJson());
      expect(restored.themeColor, AppThemeColor.desertTitanium);
      expect(restored.appearanceMode, ThemeAppearanceMode.dark);
      expect(restored.surfaceMode, ThemeContrastSurface.oled);
      expect(restored.liquidGlassEnabled, isFalse);
      expect(restored.reminderPlanAware, isTrue);
      expect(restored.reminderFollowUpEnabled, isTrue);
      expect(restored.reminderFollowUpHours, 4);

      expect(
        AppSettings.fromJson({'reminderFollowUpHours': 0})
            .reminderFollowUpHours,
        1,
      );
      expect(
        AppSettings.fromJson({'reminderFollowUpHours': 24})
            .reminderFollowUpHours,
        6,
      );
    });
  });
}
