import 'package:flutter/services.dart';

enum SoundEffectType { tap, correct, wrong, finish }

class NativeFeedbackService {
  static const MethodChannel _audioChannel = MethodChannel(
    'com.mathsprint/audio',
  );
  static const MethodChannel _reminderChannel = MethodChannel(
    'com.mathsprint/reminders',
  );

  Future<void> playSound(SoundEffectType type, {required bool enabled}) async {
    if (!enabled) return;
    try {
      await _audioChannel.invokeMethod<void>('play', {'type': type.name});
    } on MissingPluginException {
      // Safe fallback on web/test environments without native SoundPool
    } catch (_) {}
  }

  void triggerHaptic(SoundEffectType type, {required bool enabled}) {
    if (!enabled) return;
    switch (type) {
      case SoundEffectType.tap:
        HapticFeedback.selectionClick();
      case SoundEffectType.correct:
        HapticFeedback.lightImpact();
      case SoundEffectType.wrong:
        HapticFeedback.mediumImpact();
      case SoundEffectType.finish:
        HapticFeedback.heavyImpact();
    }
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
    bool followUpEnabled = true,
    int followUpHours = 2,
    String? followUpBody,
  }) async {
    try {
      await _reminderChannel.invokeMethod<bool>('scheduleDaily', {
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
        'followUpEnabled': followUpEnabled,
        'followUpHours': followUpHours,
        'followUpBody': followUpBody ?? body,
      });
    } on MissingPluginException {
      // Ignored on non-Android targets/tests
    } catch (_) {}
  }

  Future<void> markPlanCompletedToday() async {
    try {
      await _reminderChannel.invokeMethod<bool>('markPlanCompletedToday');
    } on MissingPluginException {
      // Ignored on non-Android targets/tests
    } catch (_) {}
  }

  Future<void> cancelDailyReminder() async {
    try {
      await _reminderChannel.invokeMethod<bool>('cancelReminder');
    } on MissingPluginException {
      // Ignored on non-Android targets/tests
    } catch (_) {}
  }
}
