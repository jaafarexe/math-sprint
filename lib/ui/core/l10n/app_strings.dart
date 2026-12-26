import '../../../domain/models/app_settings.dart';
import '../../../domain/models/exercise_mode.dart';
import '../../../domain/models/exercise_settings.dart';

class AppStrings {
  const AppStrings(this.locale);

  final AppLocaleCode locale;

  bool get isArabic => locale == AppLocaleCode.ar;

  String get appTitle => isArabic ? 'سباق الحساب' : 'Math Sprint';
  String get proUnlockedBadge => isArabic ? 'PRO مفتوح' : 'PRO Unlocked';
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
    };
  }

  String modeDescription(ExerciseModeId id) {
    return switch (id) {
      ExerciseModeId.daily =>
        isArabic
            ? 'تحدٍّ يومي متدرج يجمع أهم العمليات لرفع سرعتك الذهنية.'
            : 'A progressive daily mix across all operations.',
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
  String get reminders => isArabic ? 'التذكيرات' : 'Reminders';
  String get remindersOff => isArabic ? 'متوقف' : 'Off';
  String get dailyReminderTitle =>
      isArabic ? 'تذكير التدريب اليومي' : 'Daily Practice Reminder';
  String get dailyReminderBody => isArabic
      ? 'حان وقت تمرين الحساب الذهني للحفاظ على سلسلتك!'
      : 'Time for your daily mental math sprint!';

  String get appearanceSection => isArabic ? 'المظهر' : 'Appearance';
  String get theme => isArabic ? 'الثيم' : 'Theme';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get arabicLabel => 'العربية';
  String get englishLabel => 'English';

  String themeName(AppThemeId id) {
    return switch (id) {
      AppThemeId.oceanBlue => isArabic ? 'أزرق محيطي' : 'Ocean Blue',
      AppThemeId.midnightDark => isArabic ? 'ليلي داكن' : 'Midnight Dark',
      AppThemeId.oledBlack => isArabic ? 'أسود OLED' : 'Pure OLED',
      AppThemeId.emeraldFocus => isArabic ? 'زمردي هادئ' : 'Emerald Focus',
      AppThemeId.royalIndigo => isArabic ? 'نيلي ملكي' : 'Royal Indigo',
      AppThemeId.warmSunset => isArabic ? 'غروب دافئ' : 'Warm Sunset',
    };
  }

  String get proAndDataSection =>
      isArabic ? 'المزايا الكاملة والبيانات' : 'Pro Features & Data';
  String get allProActive =>
      isArabic ? 'جميع مزايا PRO مفعّلة' : 'All PRO features unlocked';
  String get allProActiveDesc => isArabic
      ? 'بدون إعلانات · جميع الثيمات · جداول 1–50 · وضع الذاكرة والمخصص'
      : 'Ad-free · All themes · Tables 1–50 · Memory & Custom modes';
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
}
