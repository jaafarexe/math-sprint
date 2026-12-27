enum KeypadLayout { phone, calculator }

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
    this.themeId = AppThemeId.oceanBlue,
    this.locale = AppLocaleCode.ar,
    this.latencyStrictness = LatencyStrictness.standard,
    this.reminderEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.dailyStreak = 0,
    this.completedDailyDates = const [],
    this.masteredTables = const {},
  });

  final bool soundsEnabled;
  final bool hapticsEnabled;
  final bool autoSubmit;
  final KeypadLayout keypadLayout;
  final AppThemeId themeId;
  final AppLocaleCode locale;
  final LatencyStrictness latencyStrictness;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int dailyStreak;
  final List<String> completedDailyDates;
  final Set<int> masteredTables;

  AppSettings copyWith({
    bool? soundsEnabled,
    bool? hapticsEnabled,
    bool? autoSubmit,
    KeypadLayout? keypadLayout,
    AppThemeId? themeId,
    AppLocaleCode? locale,
    LatencyStrictness? latencyStrictness,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? dailyStreak,
    List<String>? completedDailyDates,
    Set<int>? masteredTables,
  }) {
    return AppSettings(
      soundsEnabled: soundsEnabled ?? this.soundsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      autoSubmit: autoSubmit ?? this.autoSubmit,
      keypadLayout: keypadLayout ?? this.keypadLayout,
      themeId: themeId ?? this.themeId,
      locale: locale ?? this.locale,
      latencyStrictness: latencyStrictness ?? this.latencyStrictness,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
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
    'themeId': themeId.name,
    'locale': locale.name,
    'latencyStrictness': latencyStrictness.name,
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'dailyStreak': dailyStreak,
    'completedDailyDates': completedDailyDates,
    'masteredTables': masteredTables.toList(),
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final datesRaw = json['completedDailyDates'] as List<dynamic>? ?? const [];
    final tablesRaw = json['masteredTables'] as List<dynamic>? ?? const [];
    return AppSettings(
      soundsEnabled: json['soundsEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      autoSubmit: json['autoSubmit'] as bool? ?? true,
      keypadLayout: KeypadLayout.values.firstWhere(
        (k) => k.name == json['keypadLayout'],
        orElse: () => KeypadLayout.phone,
      ),
      themeId: AppThemeId.values.firstWhere(
        (t) => t.name == json['themeId'],
        orElse: () => AppThemeId.oceanBlue,
      ),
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
      dailyStreak: (json['dailyStreak'] as num?)?.toInt() ?? 0,
      completedDailyDates: datesRaw.map((e) => e.toString()).toList(),
      masteredTables: tablesRaw.map((e) => (e as num).toInt()).toSet(),
    );
  }
}
