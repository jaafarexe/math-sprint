import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/core/widgets/glass_icon_button.dart';
import 'package:math_sprint/ui/core/widgets/liquid_glass.dart';
import 'package:math_sprint/ui/features/analytics/views/adaptive_analytics_screen.dart';
import 'package:math_sprint/ui/features/exercise/views/overall_stats_screen.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';
import 'package:math_sprint/ui/features/settings/views/reminder_sheet.dart';
import 'package:math_sprint/ui/features/settings/views/theme_studio_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final p = context.palette;
        final s = viewModel.strings;
        final settings = viewModel.appSettings;

        final reminderText = settings.reminderEnabled
            ? '${settings.reminderHour.toString().padLeft(2, '0')}:${settings.reminderMinute.toString().padLeft(2, '0')}${settings.reminderFollowUpEnabled ? ' ↻' : ''}'
            : s.remindersOff;

        final (swatchTop, swatchBottom) = AppThemes.swatchColors(
          settings.themeColor,
        );

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: LiquidAmbientBackdrop(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                        child: Row(
                          children: [
                            SoftBackButton(
                              onTap: () => Navigator.of(context).pop(),
                              tooltip: s.back,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                s.settings,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                          children: [
                            // Appearance Studio First — showcases Apple Luxury Themes & Liquid Glass
                            _SectionTitle(title: s.appearanceSection),
                            const SizedBox(height: 10),
                            _SettingsCard(
                              children: [
                                _NavRow(
                                  icon: Icons.palette_rounded,
                                  title: s.theme,
                                  subtitle: s.currentThemeSummary(settings),
                                  trailingWidget: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [swatchTop, swatchBottom],
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  onTap: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) =>
                                        ThemeStudioSheet(viewModel: viewModel),
                                  ),
                                ),
                                _CardDivider(color: p.cardBorder),
                                _SwitchRow(
                                  icon: Icons.blur_on_rounded,
                                  title: s.liquidGlassLabel,
                                  subtitle: s.liquidGlassDesc,
                                  value: settings.liquidGlassEnabled,
                                  onChanged: viewModel.setLiquidGlassEnabled,
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.language_rounded,
                                  title: s.language,
                                  trailingText:
                                      settings.locale == AppLocaleCode.ar
                                      ? s.arabicLabel
                                      : s.englishLabel,
                                  onTap: () => _pickLanguage(context),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),
                            _SectionTitle(title: s.gameSection),
                            const SizedBox(height: 10),
                            _SettingsCard(
                              children: [
                                _SwitchRow(
                                  icon: Icons.volume_up_rounded,
                                  title: s.sounds,
                                  value: settings.soundsEnabled,
                                  onChanged: viewModel.setSoundsEnabled,
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.graphic_eq_rounded,
                                  title: s.previewSoundLabel,
                                  onTap: viewModel.previewLiquidSound,
                                ),
                                _CardDivider(color: p.cardBorder),
                                _SwitchRow(
                                  icon: Icons.vibration_rounded,
                                  title: s.haptics,
                                  value: settings.hapticsEnabled,
                                  onChanged: viewModel.setHapticsEnabled,
                                ),
                                _CardDivider(color: p.cardBorder),
                                _SwitchRow(
                                  icon: Icons.bolt_rounded,
                                  title: s.autoSubmit,
                                  subtitle: s.autoSubmitDesc,
                                  value: settings.autoSubmit,
                                  onChanged: viewModel.setAutoSubmit,
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.dialpad_rounded,
                                  title: s.keypad,
                                  trailingText:
                                      settings.keypadLayout ==
                                          KeypadLayout.phone
                                      ? s.phoneKeypad
                                      : s.calculatorKeypad,
                                  onTap: () => _pickKeypad(context),
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.speed_rounded,
                                  title: s.strictnessTitle,
                                  trailingText: s.strictnessLabel(
                                    settings.latencyStrictness,
                                  ),
                                  onTap: () => _pickStrictness(context),
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.notifications_active_outlined,
                                  title: s.reminders,
                                  trailingText: reminderText,
                                  onTap: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) =>
                                        ReminderSheet(viewModel: viewModel),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),
                            _SectionTitle(title: s.dataAndProgressSection),
                            const SizedBox(height: 10),
                            _SettingsCard(
                              children: [
                                _NavRow(
                                  icon: Icons.psychology_rounded,
                                  title: s.smartAnalyticsTitle,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => AdaptiveAnalyticsScreen(
                                        homeViewModel: viewModel,
                                      ),
                                    ),
                                  ),
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.insights_rounded,
                                  title: s.overallStats,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => OverallStatsScreen(
                                        viewModel: viewModel,
                                      ),
                                    ),
                                  ),
                                ),
                                _CardDivider(color: p.cardBorder),
                                _NavRow(
                                  icon: Icons.delete_outline_rounded,
                                  title: s.resetStats,
                                  iconColor: p.slowerRed,
                                  titleColor: p.slowerRed,
                                  onTap: () => _confirmReset(context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickKeypad(BuildContext context) async {
    final p = context.palette;
    final s = viewModel.strings;
    final current = viewModel.appSettings.keypadLayout;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.keypad,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              for (final layout in KeypadLayout.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: current == layout ? p.accent : p.cardBorder,
                        width: current == layout ? 1.8 : 1,
                      ),
                    ),
                    tileColor: current == layout ? p.accentSoft : p.cardBg,
                    leading: Icon(Icons.dialpad_rounded, color: p.accent),
                    title: Text(
                      layout == KeypadLayout.phone
                          ? s.phoneKeypad
                          : s.calculatorKeypad,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                    trailing: current == layout
                        ? Icon(Icons.check_circle_rounded, color: p.accent)
                        : null,
                    onTap: () {
                      viewModel.setKeypadLayout(layout);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickStrictness(BuildContext context) async {
    final p = context.palette;
    final s = viewModel.strings;
    final current = viewModel.appSettings.latencyStrictness;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.strictnessTitle,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              for (final level in LatencyStrictness.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: current == level ? p.accent : p.cardBorder,
                        width: current == level ? 1.8 : 1,
                      ),
                    ),
                    tileColor: current == level ? p.accentSoft : p.cardBg,
                    leading: Icon(Icons.speed_rounded, color: p.accent),
                    title: Text(
                      s.strictnessLabel(level),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                    trailing: current == level
                        ? Icon(Icons.check_circle_rounded, color: p.accent)
                        : null,
                    onTap: () {
                      viewModel.setLatencyStrictness(level);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final p = context.palette;
    final s = viewModel.strings;
    final current = viewModel.appSettings.locale;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.language,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              for (final loc in AppLocaleCode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: current == loc ? p.accent : p.cardBorder,
                        width: current == loc ? 1.8 : 1,
                      ),
                    ),
                    tileColor: current == loc ? p.accentSoft : p.cardBg,
                    leading: Icon(Icons.language_rounded, color: p.accent),
                    title: Text(
                      loc == AppLocaleCode.ar ? s.arabicLabel : s.englishLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                    trailing: current == loc
                        ? Icon(Icons.check_circle_rounded, color: p.accent)
                        : null,
                    onTap: () {
                      viewModel.setLocale(loc);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final p = context.palette;
    final s = viewModel.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.cardBg,
        title: Text(s.resetStats, style: TextStyle(color: p.textPrimary)),
        content: Text(
          s.resetStatsConfirm,
          style: TextStyle(color: p.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.slowerRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.resetAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await viewModel.clearAllStats();
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: p.textSecondary,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      borderRadius: 22,
      blurSigma: 20,
      child: Column(children: children),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, this.color});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color ?? p.accent),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _IconBadge(icon: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.2,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 11.8, color: p.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: p.onAccent,
            activeTrackColor: p.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailingText,
    this.trailingWidget,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final String? trailingText;
  final Widget? trailingWidget;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            _IconBadge(icon: icon, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.2,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? p.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingWidget != null) ...[
              trailingWidget!,
              const SizedBox(width: 8),
            ] else if (trailingText != null) ...[
              Flexible(
                child: Text(
                  trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.8,
                    fontWeight: FontWeight.w600,
                    color: p.accent,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              color: p.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, indent: 68, color: color);
  }
}
