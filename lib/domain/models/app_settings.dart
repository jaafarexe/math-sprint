enum KeypadLayout { phone, calculator }

/// Apple-inspired luxury color finishes (each works in Light or Dark,
/// and Standard or OLED surface modes).
enum AppThemeColor {
  oceanicBlue,
  blackTitanium,
  naturalTitanium,
  desertTitanium,
  emeraldForest,
  royalIndigo,
  sunsetAmber,
  roseQuartz,
}

enum ThemeAppearanceMode { light, dark }

enum ThemeContrastSurface { standard, oled }

/// Legacy enum kept only for migrating v1/v2 saved preferences cleanly.
enum AppThemeId {
  oceanBlue,
  midnightDark,
  oledBlack,
  emeraldFocus,
  royalIndigo,
  warmSunset,
}

enum AppLocaleCode { ar, en }

enum LatencyStrictness {
  relaxed(1.2),
  standard(1.0),
  strict(0.85);

  const LatencyStrictness(this.multiplier);
  final double multiplier;
}

class AppSettings {
  const AppSettings({
    this.soundsEnabled = true,
    this.hapticsEnabled = true,
    this.autoSubmit = true,
    this.keypadLayout = KeypadLayout.phone,
    this.themeColor = AppThemeColor.oceanicBlue,
    this.appearanceMode = ThemeAppearanceMode.light,
    this.surfaceMode = ThemeContrastSurface.standard,
    this.liquidGlassEnabled = true,
    this.locale = AppLocaleCode.ar,
    this.latencyStrictness = LatencyStrictness.standard,
    this.reminderEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.reminderPlanAware = true,
    this.reminderFollowUpEnabled = true,
    this.reminderFollowUpHours = 2,
    this.dailyStreak = 0,
    this.completedDailyDates = const [],
    this.masteredTables = const {},
  });

  final bool soundsEnabled;
  final bool hapticsEnabled;
  final bool autoSubmit;
  final KeypadLayout keypadLayout;
  final AppThemeColor themeColor;
  final ThemeAppearanceMode appearanceMode;
  final ThemeContrastSurface surfaceMode;
  final bool liquidGlassEnabled;
  final AppLocaleCode locale;
  final LatencyStrictness latencyStrictness;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool reminderPlanAware;
  final bool reminderFollowUpEnabled;
  final int reminderFollowUpHours;
  final int dailyStreak;
  final List<String> completedDailyDates;
  final Set<int> masteredTables;

  bool get isDark => appearanceMode == ThemeAppearanceMode.dark;
  bool get isOled => surfaceMode == ThemeContrastSurface.oled;

  AppSettings copyWith({
    bool? soundsEnabled,
    bool? hapticsEnabled,
    bool? autoSubmit,
    KeypadLayout? keypadLayout,
    AppThemeColor? themeColor,
    ThemeAppearanceMode? appearanceMode,
    ThemeContrastSurface? surfaceMode,
    bool? liquidGlassEnabled,
    AppLocaleCode? locale,
    LatencyStrictness? latencyStrictness,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? reminderPlanAware,
    bool? reminderFollowUpEnabled,
    int? reminderFollowUpHours,
    int? dailyStreak,
    List<String>? completedDailyDates,
    Set<int>? masteredTables,
  }) {
    return AppSettings(
      soundsEnabled: soundsEnabled ?? this.soundsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      autoSubmit: autoSubmit ?? this.autoSubmit,
      keypadLayout: keypadLayout ?? this.keypadLayout,
      themeColor: themeColor ?? this.themeColor,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      surfaceMode: surfaceMode ?? this.surfaceMode,
      liquidGlassEnabled: liquidGlassEnabled ?? this.liquidGlassEnabled,
      locale: locale ?? this.locale,
      latencyStrictness: latencyStrictness ?? this.latencyStrictness,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderPlanAware: reminderPlanAware ?? this.reminderPlanAware,
      reminderFollowUpEnabled:
          reminderFollowUpEnabled ?? this.reminderFollowUpEnabled,
      reminderFollowUpHours:
          reminderFollowUpHours ?? this.reminderFollowUpHours,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      completedDailyDates: completedDailyDates ?? this.completedDailyDates,
      masteredTables: masteredTables ?? this.masteredTables,
    );
  }

  Map<String, dynamic> toJson() => {
    'soundsEnabled': soundsEnabled,
    'hapticsEnabled': hapticsEnabled,
    'autoSubmit': autoSubmit,
    'keypadLayout': keypadLayout.name,
    'themeColor': themeColor.name,
    'appearanceMode': appearanceMode.name,
    'surfaceMode': surfaceMode.name,
    'liquidGlassEnabled': liquidGlassEnabled,
    'locale': locale.name,
    'latencyStrictness': latencyStrictness.name,
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'reminderPlanAware': reminderPlanAware,
    'reminderFollowUpEnabled': reminderFollowUpEnabled,
    'reminderFollowUpHours': reminderFollowUpHours,
    'dailyStreak': dailyStreak,
    'completedDailyDates': completedDailyDates,
    'masteredTables': masteredTables.toList(),
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final datesRaw = json['completedDailyDates'] as List<dynamic>? ?? const [];
    final tablesRaw = json['masteredTables'] as List<dynamic>? ?? const [];

    // Migrate legacy single themeId seamlessly if new 3-axis keys are absent.
    var color = AppThemeColor.oceanicBlue;
    var appearance = ThemeAppearanceMode.light;
    var surface = ThemeContrastSurface.standard;

    if (json['themeColor'] != null) {
      color = AppThemeColor.values.firstWhere(
        (c) => c.name == json['themeColor'],
        orElse: () => AppThemeColor.oceanicBlue,
      );
      appearance = ThemeAppearanceMode.values.firstWhere(
        (a) => a.name == json['appearanceMode'],
        orElse: () => ThemeAppearanceMode.light,
      );
      surface = ThemeContrastSurface.values.firstWhere(
        (s) => s.name == json['surfaceMode'],
        orElse: () => ThemeContrastSurface.standard,
      );
    } else if (json['themeId'] != null) {
      final legacy = AppThemeId.values.firstWhere(
        (t) => t.name == json['themeId'],
        orElse: () => AppThemeId.oceanBlue,
      );
      switch (legacy) {
        case AppThemeId.oceanBlue:
          color = AppThemeColor.oceanicBlue;
        case AppThemeId.midnightDark:
          color = AppThemeColor.oceanicBlue;
          appearance = ThemeAppearanceMode.dark;
        case AppThemeId.oledBlack:
          color = AppThemeColor.blackTitanium;
          appearance = ThemeAppearanceMode.dark;
          surface = ThemeContrastSurface.oled;
        case AppThemeId.emeraldFocus:
          color = AppThemeColor.emeraldForest;
        case AppThemeId.royalIndigo:
          color = AppThemeColor.royalIndigo;
        case AppThemeId.warmSunset:
          color = AppThemeColor.sunsetAmber;
      }
    }

    return AppSettings(
      soundsEnabled: json['soundsEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      autoSubmit: json['autoSubmit'] as bool? ?? true,
      keypadLayout: KeypadLayout.values.firstWhere(
        (k) => k.name == json['keypadLayout'],
        orElse: () => KeypadLayout.phone,
      ),
      themeColor: color,
      appearanceMode: appearance,
      surfaceMode: surface,
      liquidGlassEnabled: json['liquidGlassEnabled'] as bool? ?? true,
      locale: AppLocaleCode.values.firstWhere(
        (l) => l.name == json['locale'],
        orElse: () => AppLocaleCode.ar,
      ),
      latencyStrictness: LatencyStrictness.values.firstWhere(
        (s) => s.name == json['latencyStrictness'],
        orElse: () => LatencyStrictness.standard,
      ),
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 19,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      reminderPlanAware: json['reminderPlanAware'] as bool? ?? true,
      reminderFollowUpEnabled: json['reminderFollowUpEnabled'] as bool? ?? true,
      reminderFollowUpHours:
          ((json['reminderFollowUpHours'] as num?)?.toInt() ?? 2).clamp(1, 6),
      dailyStreak: (json['dailyStreak'] as num?)?.toInt() ?? 0,
      completedDailyDates: datesRaw.map((e) => e.toString()).toList(),
      masteredTables: tablesRaw.map((e) => (e as num).toInt()).toSet(),
    );
  }
}
