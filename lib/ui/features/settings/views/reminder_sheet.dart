import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late bool _enabled;
  late bool _planAware;
  late bool _followUpEnabled;
  late int _followUpHours;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final s = widget.viewModel.appSettings;
    _enabled = s.reminderEnabled;
    _planAware = s.reminderPlanAware;
    _followUpEnabled = s.reminderFollowUpEnabled;
    _followUpHours = s.reminderFollowUpHours;
    _time = TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.viewModel.strings;
    final day = widget.viewModel.currentPlanDaySpec;
    final timeStr =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

    final body = Container(
      decoration: BoxDecoration(
        color: p.useLiquidGlass
            ? (p.isDark
                  ? const Color(0xFF0E1117)
                        .withValues(alpha: p.isOled ? 0.90 : 0.80)
                  : Colors.white.withValues(alpha: 0.86))
            : p.cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(
            color: p.useLiquidGlass ? p.glassHighlight : p.cardBorder,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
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
              const SizedBox(height: 18),
              Text(
                s.reminders,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              _TileBox(
                child: Row(
                  children: [
                    Icon(Icons.notifications_active_rounded, color: p.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.dailyReminderTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Switch(
                      value: _enabled,
                      activeThumbColor: p.onAccent,
                      activeTrackColor: p.accent,
                      onChanged: (v) => setState(() => _enabled = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _time,
                  );
                  if (picked != null) {
                    setState(() {
                      _time = picked;
                      _enabled = true;
                    });
                  }
                },
                borderRadius: BorderRadius.circular(18),
                child: _TileBox(
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: p.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.isArabic ? 'وقت التذكير الأساسي' : 'Primary time',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          timeStr,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _TileBox(
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_rounded, color: p.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.planAwareReminderLabel,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                          Text(
                            s.isArabic
                                ? 'مثال: اليوم ${day.dayNumber}/30 · ${day.title(true)}'
                                : 'e.g. Day ${day.dayNumber}/30 · ${day.title(false)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.8,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _planAware,
                      activeThumbColor: p.onAccent,
                      activeTrackColor: p.accent,
                      onChanged: (v) => setState(() => _planAware = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _TileBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.repeat_rounded, color: p.accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.followUpReminderLabel,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                              Text(
                                s.followUpReminderDesc,
                                style: TextStyle(
                                  fontSize: 11.8,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _followUpEnabled,
                          activeThumbColor: p.onAccent,
                          activeTrackColor: p.accent,
                          onChanged: (v) =>
                              setState(() => _followUpEnabled = v),
                        ),
                      ],
                    ),
                    if (_followUpEnabled) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final h in const [1, 2, 3, 4])
                            ChoiceChip(
                              label: Text(s.followUpHoursLabel(h)),
                              selected: _followUpHours == h,
                              selectedColor: p.accent,
                              backgroundColor: p.cardBg,
                              labelStyle: TextStyle(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w700,
                                color: _followUpHours == h
                                    ? p.onAccent
                                    : p.textPrimary,
                              ),
                              side: BorderSide(color: p.cardBorder),
                              onSelected: (_) =>
                                  setState(() => _followUpHours = h),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                onPressed: () async {
                  await widget.viewModel.setReminder(
                    enabled: _enabled,
                    hour: _time.hour,
                    minute: _time.minute,
                    planAware: _planAware,
                    followUpEnabled: _followUpEnabled,
                    followUpHours: _followUpHours,
                  );
                  if (context.mounted) Navigator.of(context).pop();
                },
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: body,
            ),
          )
        : body;
  }
}

class _TileBox extends StatelessWidget {
  const _TileBox({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder),
      ),
      child: child,
    );
  }
}
