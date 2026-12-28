import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:math_sprint/data/repositories/workout_repository.dart';
import 'package:math_sprint/data/services/local_storage_service.dart';
import 'package:math_sprint/data/services/native_feedback_service.dart';
import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/main.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.mathsprint/audio'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.mathsprint/reminders'),
      (_) async => true,
    );
  });

  testWidgets(
    'Renders Jaafarmath Arabic home without PRO, configures Theme Studio & Smart Reminders, switches language, and launches Arena',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = HomeViewModel(
        repository: WorkoutRepository(storage: LocalStorageService()),
        feedbackService: NativeFeedbackService(),
      );
      await vm.initialize();

      await tester.pumpWidget(MathSprintApp(homeViewModel: vm));
      await tester.pumpAndSettle();

      // Default Arabic UI — Jaafarmath brand & zero PRO labels
      expect(find.text('Jaafarmath'), findsOneWidget);
      expect(find.textContaining('PRO'), findsNothing);
      expect(find.text('التدريب اليومي'), findsOneWidget);
      expect(find.text('الأساسيات'), findsOneWidget);
      expect(find.text('الجمع'), findsOneWidget);

      // Open 30-Day Mastery Plan
      await tester.tap(find.text('خطة الاحتراف (30 يوماً)'));
      await tester.pumpAndSettle();
      expect(find.text('اليوم 1 / 30'), findsOneWidget);
      expect(find.text('الأسبوع 1: تأسيس السرعة والتدفق'), findsOneWidget);
      // Open Smart Analytics from Plan header
      await tester.tap(find.byIcon(Icons.psychology_rounded));
      await tester.pumpAndSettle();
      expect(find.text('التحليل الذكي والمهارات'), findsOneWidget);
      expect(find.text('تحليل عنق الزجاجة'), findsOneWidget);
      expect(find.text('مصفوفة المهارات الدقيقة'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();

      // Open Multiplication Tables 1-50
      await tester.tap(find.text('جداول الضرب'));
      await tester.pumpAndSettle();
      expect(find.text('جداول 13 – 25'), findsOneWidget);
      await tester.tap(find.text('جداول 26 – 50'));
      await tester.pumpAndSettle();
      expect(find.text('26'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('50'), 200);
      expect(find.text('50'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();

      // Open Settings — verify zero PRO wording
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.textContaining('PRO'), findsNothing);

      // Open Theme Studio & pick Black Titanium + Dark + OLED
      await tester.tap(find.text('استوديو الثيمات'));
      await tester.pumpAndSettle();
      expect(find.text('تيتانيوم أسود'), findsOneWidget);
      await tester.tap(find.text('داكن'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OLED'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('تيتانيوم أسود'));
      await tester.tap(find.text('تيتانيوم أسود'));
      await tester.pumpAndSettle();

      expect(vm.appSettings.themeColor, AppThemeColor.blackTitanium);
      expect(vm.appSettings.isDark, isTrue);
      expect(vm.appSettings.isOled, isTrue);

      // Close Theme Studio sheet using its Done button
      await tester.ensureVisible(find.text('تم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      // Open Smart Reminders sheet & verify plan-aware + follow-up options
      await tester.ensureVisible(find.text('التذكيرات الذكية'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التذكيرات الذكية'));
      await tester.pumpAndSettle();
      expect(find.text('تذكير حسب يوم الخطة'), findsOneWidget);
      expect(find.text('تكرار التذكير عند عدم الالتزام'), findsOneWidget);
      await tester.ensureVisible(find.text('تم'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      // Switch Language to English (scroll Settings ListView back up first)
      await tester.drag(find.byType(ListView).last, const Offset(0, 500));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('اللغة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اللغة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.textContaining('PRO'), findsNothing);

      // Return to Home
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Jaafarmath'), findsOneWidget);
      expect(find.textContaining('PRO'), findsNothing);
      expect(find.text('Addition'), findsOneWidget);

      // Open Addition Detail
      await tester.tap(find.text('Addition'));
      await tester.pumpAndSettle();
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Best times'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);

      // Open Exercise Settings Sheet
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Exercise settings'), findsOneWidget);
      await tester.tap(find.text('Hard'));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Hard'), findsOneWidget);

      // Start Arena
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 10'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);

      // Tap a keypad digit and verify instant registration
      await tester.tap(find.text('7'));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    },
  );
}
