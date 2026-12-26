import 'package:material_ui/material_ui.dart';

import 'data/repositories/workout_repository.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/native_feedback_service.dart';
import 'domain/models/app_settings.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/home_screen.dart';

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
          theme: AppThemes.buildTheme(settings.themeId),
          home: HomeScreen(viewModel: homeViewModel),
        );
      },
    );
  }
}
