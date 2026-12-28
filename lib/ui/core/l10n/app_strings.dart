import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/domain/models/exercise_mode.dart';
import 'package:math_sprint/domain/models/exercise_settings.dart';
import 'package:math_sprint/domain/models/skill_node.dart';

class AppStrings {
  const AppStrings(this.locale);

  final AppLocaleCode locale;

  bool get isArabic => locale == AppLocaleCode.ar;

  String get appTitle => 'Jaafarmath';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get seeAll => isArabic ? 'عرض الكل' : 'See all';
  String get start => isArabic ? 'ابدأ' : 'Start';
  String get done => isArabic ? 'تم' : 'Done';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get back => isArabic ? 'رجوع' : 'Back';

  // Home Hero
  String get dailyWorkout => isArabic ? 'التدريب اليومي' : 'Daily Workout';
  String get dailyWorkoutSubtitle =>
      isArabic ? '12 سؤالاً · ~4 دقائق' : '12 questions · about 4 min';
  String get tablesTitle => isArabic ? 'جداول الضرب' : 'Multiplication Tables';
  String get tablesSubtitle => isArabic
      ? 'تعلّم وتدرّب على الجداول من 1 إلى 50'
      : 'Learn and practice 1–50';

  List<String> get weekdayShortLabels => isArabic
      ? const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  // Categories
  String categoryTitle(ExerciseCategory category) {
    return switch (category) {
      ExerciseCategory.daily => dailyWorkout,
      ExerciseCategory.basics => isArabic ? 'الأساسيات' : 'Basics',
      ExerciseCategory.tables => tablesTitle,
      ExerciseCategory.combined => isArabic ? 'العمليات المركبة' : 'Combined',
      ExerciseCategory.advanced => isArabic ? 'متقدم' : 'Advanced',
      ExerciseCategory.percentages =>
        isArabic ? 'النسب والكسور' : 'Percentages & Fractions',
      ExerciseCategory.gameModes => isArabic ? 'أوضاع اللعب' : 'Game modes',
    };
  }

  // Modes
  String modeTitle(ExerciseModeId id) {
    return switch (id) {
      ExerciseModeId.daily => dailyWorkout,
      ExerciseModeId.dailyPlan => isArabic ? 'خطة 30 يوماً' : '30-Day Plan',
      ExerciseModeId.addition => isArabic ? 'الجمع' : 'Addition',
      ExerciseModeId.subtraction => isArabic ? 'الطرح' : 'Subtraction',
      ExerciseModeId.multiply => isArabic ? 'الضرب' : 'Multiply',
      ExerciseModeId.division => isArabic ? 'القسمة' : 'Division',
      ExerciseModeId.tables => tablesTitle,
      ExerciseModeId.addSub => isArabic ? 'جمع وطرح' : 'Add & Sub',
      ExerciseModeId.multDiv => isArabic ? 'ضرب وقسمة' : 'Mult & Div',
      ExerciseModeId.mixed => isArabic ? 'مختلط' : 'Mixed',
      ExerciseModeId.sqRoot => isArabic ? 'جذر تربيعي' : 'Sq. root',
      ExerciseModeId.exponents => isArabic ? 'الأسس' : 'Exponents',
      ExerciseModeId.cubeRoot => isArabic ? 'جذر تكعيبي' : 'Cube root',
      ExerciseModeId.missingNumber =>
        isArabic ? 'العدد المفقود' : 'Missing No.',
      ExerciseModeId.fracToPercent => isArabic ? 'كسر ← ٪' : 'Frac → %',
      ExerciseModeId.percentToFrac => isArabic ? '٪ ← كسر' : '% → Frac',
      ExerciseModeId.percentOfNum => isArabic ? 'نسبة من عدد' : '% of num',
      ExerciseModeId.custom => isArabic ? 'مخصص' : 'Custom',
      ExerciseModeId.memory => isArabic ? 'الذاكرة' : 'Memory',
      ExerciseModeId.timeAttack => isArabic ? 'سباق الزمن' : 'Time Attack',
      ExerciseModeId.hybridSprint => isArabic ? 'تحدي الهجين' : 'Hybrid Sprint',
    };
  }

  String modeDescription(ExerciseModeId id) {
    return switch (id) {
      ExerciseModeId.daily =>
        isArabic
            ? 'جلسة ذكية من 3 مراحل تتكيف تلقائياً مع نقاط ضعفك وتقييمك.'
            : 'Smart 3-phase session adapting to your weak nodes & Elo.',
      ExerciseModeId.dailyPlan =>
        isArabic
            ? 'خطة يومية محددة لـ 30 يوماً بسرعة مستهدفة للوصول للاحتراف.'
            : 'Structured 30-day roadmap with daily speed & accuracy goals.',
      ExerciseModeId.addition =>
        isArabic
            ? 'تدريب سريع على الجمع الذهني بدقة عالية.'
            : 'Fast mental addition drills.',
      ExerciseModeId.subtraction =>
        isArabic
            ? 'طرح سريع لتقوية الحساب العكسي.'
            : 'Rapid subtraction practice.',
      ExerciseModeId.multiply =>
        isArabic
            ? 'ضرب الأعداد الذهني من الأسهل حتى الخبير.'
            : 'Speed multiplication from basics to 2-digit.',
      ExerciseModeId.division =>
        isArabic
            ? 'قسمة صحيحة دقيقة بدون باقٍ.'
            : 'Exact integer division sprints.',
      ExerciseModeId.tables =>
        isArabic
            ? 'استعراض وتمرين جداول الضرب كاملة من 1 إلى 50.'
            : 'Study and drill multiplication tables 1–50.',
      ExerciseModeId.addSub =>
        isArabic
            ? 'مزيج متواصل من الجمع والطرح وسلاسل الأعداد.'
            : 'Combined addition and subtraction drills.',
      ExerciseModeId.multDiv =>
        isArabic
            ? 'ضرب وقسمة متداخلة لرفع سرعة البديهة.'
            : 'Combined multiplication and division.',
      ExerciseModeId.mixed =>
        isArabic
            ? 'اختبار شامل لجميع العمليات الأربع وأولويتها.'
            : 'All four operations mixed together.',
      ExerciseModeId.sqRoot =>
        isArabic
            ? 'احسب الجذور التربيعية للأعداد المربعة بسرعة.'
            : 'Solve exact square roots at speed.',
      ExerciseModeId.exponents =>
        isArabic
            ? 'تربيع وتكعيب وقوى الأعداد ذهنياً.'
            : 'Mental squares, cubes, and powers.',
      ExerciseModeId.cubeRoot =>
        isArabic
            ? 'جذور تكعيبية دقيقة للمستويات المتقدمة.'
            : 'Exact cube roots for advanced mental speed.',
      ExerciseModeId.missingNumber =>
        isArabic
            ? 'أوجد الرقم المجهول لإكمال المعادلة.'
            : 'Find the missing operand in each equation.',
      ExerciseModeId.fracToPercent =>
        isArabic
            ? 'حوّل الكسور الشائعة إلى نسب مئوية.'
            : 'Convert fractions into percentages.',
      ExerciseModeId.percentToFrac =>
        isArabic
            ? 'حوّل النسبة المئوية إلى كسر بأبسط صورة مثل 1/4.'
            : 'Convert percentages to reduced fractions e.g. 1/4.',
      ExerciseModeId.percentOfNum =>
        isArabic
            ? 'احسب النسبة المئوية من أي عدد مباشرة.'
            : 'Calculate percentages of numbers fast.',
      ExerciseModeId.custom =>
        isArabic
            ? 'صمّم تمرينك الخاص: العمليات، المدى، والزمن.'
            : 'Customize operations, ranges, and timer.',
      ExerciseModeId.memory =>
        isArabic
            ? 'تظهر الخطوات تباعاً وتختفي — احسب الناتج في ذهنك!'
            : 'Steps flash briefly one by one — hold the total in memory!',
      ExerciseModeId.timeAttack =>
        isArabic
            ? 'أجب عن أكبر عدد ممكن من المسائل قبل نفاد الوقت!'
            : 'Solve as many problems as possible before time runs out!',
      ExerciseModeId.hybridSprint =>
        isArabic
            ? 'مسائل مركبة (جذر + ضرب، أس − قسمة) لرفع الحمل الذهني.'
            : 'Multi-step chains like √144 + 8 × 7 to break speed plateaus.',
    };
  }

  // Exercise Detail
  String get progress => isArabic ? 'التقدم' : 'Progress';
  String get last10Runs => isArabic ? 'آخر 10 جولات' : 'Last 10 runs';
  String get bestTimes => isArabic ? 'أفضل الأوقات' : 'Best times';
  String get recent => isArabic ? 'الأخيرة' : 'Recent';
  String get faster => isArabic ? 'أسرع' : 'faster';
  String get slower => isArabic ? 'أبطأ' : 'slower';
  String get sameSpeed => isArabic ? 'متساوٍ' : 'even';
  String get noRunsYet => isArabic
      ? 'ابدأ أول جولة لك لقياس سرعتك ورسم منحنى التقدم!'
      : 'Complete your first run to see your speed curve and best times!';

  // Exercise Settings Sheet
  String get exerciseSettings =>
      isArabic ? 'إعدادات التمرين' : 'Exercise settings';
  String get questions => isArabic ? 'الأسئلة' : 'Questions';
  String get difficulty => isArabic ? 'الصعوبة' : 'Difficulty';
  String get ifYouAnswerWrong =>
      isArabic ? 'عند الإجابة الخاطئة' : 'If you answer wrong';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get moveOn => isArabic ? 'الانتقال للتالي' : 'Move on';
  String get retryHint => isArabic
      ? 'أخطأت؟ حاول نفس السؤال حتى تجيب بشكل صحيح.'
      : 'Wrong? Try the same question again until you get it right.';
  String get moveOnHint => isArabic
      ? 'أخطأت؟ سجّل الخطأ وانتقل فوراً للسؤال التالي.'
      : 'Wrong? Record the mistake and skip to the next question.';

  String questionsBadge(int count) =>
      isArabic ? '$count سؤالاً' : '$count questions';

  String difficultyLabel(DifficultyLevel level) {
    return switch (level) {
      DifficultyLevel.easy => isArabic ? 'سهل' : 'Easy',
      DifficultyLevel.medium => isArabic ? 'متوسط' : 'Medium',
      DifficultyLevel.hard => isArabic ? 'صعب' : 'Hard',
      DifficultyLevel.challenging => isArabic ? 'تحدي' : 'Challenging',
      DifficultyLevel.expert => isArabic ? 'خبير' : 'Expert',
    };
  }

  String wrongBehaviorLabel(WrongAnswerBehavior behavior) {
    return behavior == WrongAnswerBehavior.retry ? retry : moveOn;
  }

  // Settings Screen
  String get gameSection => isArabic ? 'اللعبة' : 'Game';
  String get sounds => isArabic ? 'الأصوات' : 'Sounds';
  String get haptics => isArabic ? 'الاهتزاز اللمسي' : 'Haptics';
  String get autoSubmit =>
      isArabic ? 'إدخال تلقائي فوري' : 'Instant Auto-Submit';
  String get autoSubmitDesc => isArabic
      ? 'ينتقل تلقائياً للسؤال التالي فور كتابة الرقم الصحيح'
      : 'Advances immediately as soon as the right answer is typed';
  String get keypad => isArabic ? 'لوحة المفاتيح' : 'Keypad';
  String get phoneKeypad => isArabic ? 'هاتف (1-2-3)' : 'Phone (1-2-3)';
  String get calculatorKeypad =>
      isArabic ? 'آلة حاسبة (7-8-9)' : 'Calculator (7-8-9)';
  String get reminders => isArabic ? 'التذكيرات الذكية' : 'Smart Reminders';
  String get remindersOff => isArabic ? 'متوقف' : 'Off';
  String get dailyReminderTitle =>
      isArabic ? 'Jaafarmath · خطتك اليومية' : 'Jaafarmath · Daily Plan';
  String get dailyReminderBody => isArabic
      ? 'حان وقت تمرين الحساب الذهني للحفاظ على سلسلتك!'
      : 'Time for your daily mental math session!';
  String get planAwareReminderLabel =>
      isArabic ? 'تذكير حسب يوم الخطة' : 'Use 30-day plan details';
  String get followUpReminderLabel =>
      isArabic ? 'تكرار التذكير عند عدم الالتزام' : 'Follow up if skipped';
  String get followUpReminderDesc => isArabic
      ? 'يعيد تذكيرك تلقائياً إذا لم تكمل تمرين اليوم'
      : 'Sends one gentle follow-up if you miss today’s workout';
  String followUpHoursLabel(int h) => isArabic ? 'بعد $h ساعات' : 'After ${h}h';

  String get appearanceSection => isArabic ? 'المظهر والفخامة' : 'Appearance';
  String get theme => isArabic ? 'استوديو الثيمات' : 'Theme Studio';
  String get themeColorLabel => isArabic ? 'اللون الفاخر' : 'Finish';
  String get lightModeLabel => isArabic ? 'نهاري' : 'Light';
  String get darkModeLabel => isArabic ? 'داكن' : 'Dark';
  String get standardSurfaceLabel => isArabic ? 'عادي' : 'Standard';
  String get oledSurfaceLabel => isArabic ? 'OLED' : 'OLED';
  String get liquidGlassLabel =>
      isArabic ? 'الزجاج السائل (Liquid Glass)' : 'Liquid Glass';
  String get liquidGlassDesc => isArabic
      ? 'شفافية ضبابية وانعكاسات ضوء ناعمة'
      : 'Frosted translucency & specular edge highlights';
  String get previewSoundLabel =>
      isArabic ? 'تجربة صوت الزجاج السائل' : 'Preview Liquid Glass Chime';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get arabicLabel => 'العربية';
  String get englishLabel => 'English';

  String themeColorName(AppThemeColor color) {
    return switch (color) {
      AppThemeColor.oceanicBlue => isArabic ? 'المحيطي' : 'Oceanic',
      AppThemeColor.blackTitanium =>
        isArabic ? 'تيتانيوم أسود' : 'Black Titanium',
      AppThemeColor.naturalTitanium =>
        isArabic ? 'تيتانيوم طبيعي' : 'Natural Titanium',
      AppThemeColor.desertTitanium =>
        isArabic ? 'تيتانيوم صحراوي' : 'Desert Titanium',
      AppThemeColor.emeraldForest => isArabic ? 'زمردي فاخر' : 'Emerald',
      AppThemeColor.royalIndigo => isArabic ? 'نيلي ملكي' : 'Royal Indigo',
      AppThemeColor.sunsetAmber => isArabic ? 'كهرماني دافئ' : 'Sunset Amber',
      AppThemeColor.roseQuartz => isArabic ? 'كوارتز وردي' : 'Rose Quartz',
    };
  }

  String currentThemeSummary(AppSettings s) {
    final mode = s.isDark ? darkModeLabel : lightModeLabel;
    final surf = s.isOled ? ' · OLED' : '';
    return '${themeColorName(s.themeColor)} · $mode$surf';
  }

  String get dataAndProgressSection =>
      isArabic ? 'الإحصائيات والبيانات' : 'Data & Progress';
  String get overallStats =>
      isArabic ? 'الإحصائيات الشاملة' : 'Overall Statistics';
  String get resetStats =>
      isArabic ? 'مسح السجل والإحصائيات' : 'Reset Statistics';
  String get resetStatsConfirm => isArabic
      ? 'هل تريد حذف جميع أوقاتك السابقة وسجلات التدريب؟'
      : 'Are you sure you want to clear all workout history and best times?';
  String get resetAction => isArabic ? 'مسح الكل' : 'Reset';

  // Arena & Results
  String get memorizePrompt =>
      isArabic ? 'تذكّر واحسب...' : 'Memorize & compute...';
  String get enterTotalPrompt =>
      isArabic ? 'أدخل الناتج النهائي' : 'Enter final result';
  String get simplifiedFracHint =>
      isArabic ? 'بأبسط صورة (مثال 1/4)' : 'Reduced fraction (e.g. 1/4)';
  String get newPersonalBest =>
      isArabic ? 'رقم قياسي جديد!' : 'New Personal Best!';
  String get workoutComplete =>
      isArabic ? 'أحسنت! اكتمل التمرين' : 'Workout Complete!';
  String get timeAttackComplete =>
      isArabic ? 'انتهى سباق الزمن!' : 'Time is Up!';
  String get totalTime => isArabic ? 'الوقت الإجمالي' : 'Total Time';
  String get avgPerQuestion => isArabic ? 'متوسط السؤال' : 'Avg / Question';
  String get accuracy => isArabic ? 'الدقة' : 'Accuracy';
  String get solved => isArabic ? 'تم حلها' : 'Solved';
  String get mistakes => isArabic ? 'الأخطاء' : 'Mistakes';
  String get playAgain => isArabic ? 'جولة جديدة' : 'Play Again';
  String get viewProgress => isArabic ? 'عرض التقدم' : 'View Progress';
  String get backHome => isArabic ? 'الرئيسية' : 'Home';
  String get memorySpeed => isArabic ? 'سرعة العرض' : 'Flash Speed';

  // Multiplication Tables
  String get studyMode => isArabic ? 'استعراض وحفظ' : 'Study';
  String get drillMode => isArabic ? 'تحدي السرعة' : 'Speed Drill';
  String get range1to12 => isArabic ? 'جداول 1 – 12' : 'Tables 1–12';
  String get range13to25 => isArabic ? 'جداول 13 – 25' : 'Tables 13–25';
  String get range26to50 => isArabic ? 'جداول 26 – 50' : 'Tables 26–50';
  String get range1to50 => isArabic ? 'كل الجداول 1 – 50' : 'All 1–50';
  String tableNumberLabel(int n) => isArabic ? 'جدول $n' : 'Table $n';
  String get maxFactorLabel => isArabic ? 'حتى ×' : 'Up to ×';

  // Custom Mode
  String get customBuilderTitle =>
      isArabic ? 'بناء تمرين مخصص' : 'Custom Workout';
  String get selectOperations =>
      isArabic ? 'اختر العمليات' : 'Select Operations';
  String get numberRange => isArabic ? 'مدى الأعداد' : 'Number Range';
  String get minLabel => isArabic ? 'الحد الأدنى' : 'Min';
  String get maxLabel => isArabic ? 'الحد الأقصى' : 'Max';
  String get modeType => isArabic ? 'نظام اللعب' : 'Mode';
  String get fixedQuestionsMode =>
      isArabic ? 'عدد أسئلة محدد' : 'Fixed Questions';
  String get timeAttackSecondsLabel =>
      isArabic ? 'المدة بالثواني' : 'Duration (sec)';
  String get startCustom =>
      isArabic ? 'ابدأ التمرين المخصص' : 'Start Custom Workout';

  // Formatting
  String formatDuration(int durationMs) {
    final safeMs = durationMs < 0 ? 0 : durationMs;
    final totalSeconds = safeMs ~/ 1000;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final centis = ((safeMs % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds.$centis';
  }

  String formatShortDate(DateTime date) {
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final monthName = isArabic
        ? arMonths[date.month - 1]
        : enMonths[date.month - 1];
    return isArabic ? '${date.day} $monthName' : '$monthName ${date.day}';
  }

  // ────────── v2.0 Adaptive Engine & 30-Day Mastery Plan ──────────
  String get plan30Title =>
      isArabic ? 'خطة الاحتراف (30 يوماً)' : '30-Day Mastery Plan';
  String get smartAnalyticsTitle =>
      isArabic ? 'التحليل الذكي والمهارات' : 'Smart Analytics & Skills';
  String get bottleneckTitle =>
      isArabic ? 'تحليل عنق الزجاجة' : 'Bottleneck Analyzer';
  String get thinkingTimeLabel => isArabic ? 'وقت التفكير' : 'Thinking';
  String get typingTimeLabel => isArabic ? 'وقت الإدخال' : 'Typing';
  String get interKeyLabel => isArabic ? 'بين الضغطات' : 'Per key';
  String get skillMatrixTitle =>
      isArabic ? 'مصفوفة المهارات الدقيقة' : 'Skill Matrix';
  String get itemMatrixTitle =>
      isArabic ? 'مصفوفة الجذور والأسس الفردية' : 'Power & Root Item Matrix';
  String get masteredBadge => isArabic ? 'متقن (14 يوم)' : 'Mastered (14d)';
  String get weakFocusBadge => isArabic ? 'نقطة تركيز' : 'Needs Focus';
  String get learningBadge => isArabic ? 'قيد التدريب' : 'Learning';
  String get focusDrillCta => isArabic ? 'تدريب مركز' : 'Focus Drill';
  String get retryBadge => isArabic ? 'إعادة للتثبيت' : 'SRS Retry';
  String get targetSpeedLabel => isArabic ? 'السرعة المستهدفة' : 'Target Speed';
  String get targetAccuracyLabel =>
      isArabic ? 'الدقة المستهدفة' : 'Target Accuracy';
  String get passedDayBadge =>
      isArabic ? 'حققت هدف اليوم!' : 'Daily Target Passed!';
  String get completedDayBadge => isArabic
      ? 'اكتمل التدريب (حاول كسر الهدف)'
      : 'Completed (Retry for star)';
  String get strictnessTitle =>
      isArabic ? 'صرامة الزمن المستهدف' : 'Target Speed Strictness';

  String strictnessLabel(LatencyStrictness s) {
    return switch (s) {
      LatencyStrictness.relaxed => isArabic ? 'مرن (1.2×)' : 'Relaxed (1.2×)',
      LatencyStrictness.standard =>
        isArabic ? 'قياسي (1.0×)' : 'Standard (1.0×)',
      LatencyStrictness.strict => isArabic ? 'صارم (0.85×)' : 'Strict (0.85×)',
    };
  }

  String phaseLabel(SessionPhase phase) {
    return switch (phase) {
      SessionPhase.warmUp => isArabic ? 'إحماء 20%' : 'Warm-up 20%',
      SessionPhase.targeted =>
        isArabic ? 'نقاط الضعف 60%' : 'Weakness Zone 60%',
      SessionPhase.overload => isArabic ? 'كسر الحواجز 20%' : 'Overload 20%',
    };
  }

  String skillNodeLabel(SkillNodeId id) {
    return switch (id) {
      SkillNodeId.addSubBasic =>
        isArabic ? 'الجمع والطرح البسيط' : 'Basic Add & Sub',
      SkillNodeId.addSubCarry =>
        isArabic ? 'جمع وطرح خانتين (حمل/استلاف)' : '2-Digit Carry/Borrow',
      SkillNodeId.mulTables => isArabic ? 'جداول الضرب 2–12' : 'Tables 2–12',
      SkillNodeId.mul1x2 =>
        isArabic ? 'ضرب خانة × خانتين' : '1×2 Multiplication',
      SkillNodeId.divExact => isArabic ? 'القسمة الدقيقة' : 'Exact Division',
      SkillNodeId.squares1to15 =>
        isArabic ? 'المربعات (2²–15²)' : 'Squares (2²–15²)',
      SkillNodeId.squares16to30 =>
        isArabic ? 'المربعات (16²–30²)' : 'Squares (16²–30²)',
      SkillNodeId.cubes1to15 =>
        isArabic ? 'المكعبات (2³–15³)' : 'Cubes (2³–15³)',
      SkillNodeId.sqRoots => isArabic ? 'الجذور التربيعية' : 'Square Roots',
      SkillNodeId.cubeRoots => isArabic ? 'الجذور التكعيبية' : 'Cube Roots',
      SkillNodeId.percentages =>
        isArabic ? 'النسب المئوية والكسور' : 'Percentages & Frac',
      SkillNodeId.hybrid =>
        isArabic ? 'المسائل الهجينة المركبة' : 'Hybrid Chains',
    };
  }

  String eloLevelLabel(int elo) {
    if (elo >= 1450) return isArabic ? 'خبير حساب ذهني' : 'Grandmaster';
    if (elo >= 1280) return isArabic ? 'متقدم' : 'Advanced';
    if (elo >= 1120) return isArabic ? 'متوسط متقدم' : 'Upper Intermediate';
    if (elo >= 980) return isArabic ? 'متوسط' : 'Intermediate';
    return isArabic ? 'مبتدئ — قيد التأسيس' : 'Foundation';
  }

  String bottleneckDiagnosis(BottleneckType type) {
    return switch (type) {
      BottleneckType.thinking =>
        isArabic
            ? 'العائق الأكبر: وقت التفكير والاستدعاء الذهني. ركّز على حفظ الجذور والمربعات وجداول 7-8-9.'
            : 'Main bottleneck: mental recall time. Focus on visual recall & heavy digits (7, 8, 9).',
      BottleneckType.typing =>
        isArabic
            ? 'العائق الأكبر: سرعة الأصابع على لوحة المفاتيح. جرّب تبديل تخطيط الكيبورد أو جلسات الإحماء.'
            : 'Main bottleneck: keypad entry speed. Try warm-ups or calculator layout.',
      BottleneckType.balanced =>
        isArabic
            ? 'توازن ممتاز بين سرعة التفكير الذهني وسرعة الكتابة!'
            : 'Great balance between mental recall and keypad speed!',
      BottleneckType.noData =>
        isArabic
            ? 'أكمل أول جلسة تدريب لتحليل سرعة التفكير مقابل سرعة الإدخال.'
            : 'Complete a session to measure thinking vs typing latency.',
    };
  }

  String formatSecondsCompact(num ms) {
    return '${(ms / 1000.0).toStringAsFixed(2)}${isArabic ? 'ث' : 's'}';
  }
}
