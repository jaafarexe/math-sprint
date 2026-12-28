import 'package:material_ui/material_ui.dart';

import 'package:math_sprint/data/repositories/workout_repository.dart';
import 'package:math_sprint/data/services/local_storage_service.dart';
import 'package:math_sprint/data/services/native_feedback_service.dart';
import 'package:math_sprint/domain/models/app_settings.dart';
import 'package:math_sprint/ui/core/theme/app_theme.dart';
import 'package:math_sprint/ui/features/home/view_models/home_view_model.dart';
import 'package:math_sprint/ui/features/home/views/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = WorkoutRepository(storage: LocalStorageService());
  final feedback = NativeFeedbackService();
  final homeViewModel = HomeViewModel(
    repository: repository,
    feedbackService: feedback,
  )..initialize();

  runApp(MathSprintApp(homeViewModel: homeViewModel));
}

class MathSprintApp extends StatelessWidget {
  const MathSprintApp({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: homeViewModel,
      builder: (context, _) {
        final settings = homeViewModel.appSettings;
        final locale = settings.locale == AppLocaleCode.ar
            ? const Locale('ar')
            : const Locale('en');

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: homeViewModel.strings.appTitle,
          locale: locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemes.buildTheme(settings),
          home: HomeScreen(viewModel: homeViewModel),
        );
      },
    );
  }
}
