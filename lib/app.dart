import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'data/repositories/user_preferences_repository.dart';
import 'screens/flowtask_home.dart';
import 'screens/onboarding_flow.dart';
import 'screens/splash_page.dart';
import 'screens/welcome_page.dart';
import 'theme/flowtask_colors.dart';

class FlowTaskApp extends StatefulWidget {
  const FlowTaskApp({this.preferencesRepository, super.key});

  final UserPreferencesRepository? preferencesRepository;

  @override
  State<FlowTaskApp> createState() => _FlowTaskAppState();
}

class _FlowTaskAppState extends State<FlowTaskApp> {
  late final UserPreferencesRepository _preferencesRepository =
      widget.preferencesRepository ?? UserPreferencesRepository();
  late final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
            SplashPage(repository: _preferencesRepository),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) =>
            WelcomePage(repository: _preferencesRepository),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            OnboardingFlow(repository: _preferencesRepository),
      ),
      ShellRoute(
        builder: (context, state, child) => FlowTaskHome(
          location: state.uri.path,
          preferencesRepository: _preferencesRepository,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/today',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/progress',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tasks/new',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tasks/:taskId/edit',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tasks/:taskId',
            builder: (context, state) => const SizedBox.shrink(),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tasknotto',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ink,
          primary: ink,
          surface: paper,
          error: danger,
        ),
        dividerTheme: const DividerThemeData(color: line, thickness: 1),
        dialogTheme: DialogThemeData(
          backgroundColor: card,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: card,
          surfaceTintColor: Colors.transparent,
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: ink,
          contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
          actionTextColor: lime,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: const BorderSide(color: line),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: card,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: ink, width: 1.4),
          ),
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
          headlineSmall: TextStyle(
            fontSize: 24,
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
          bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: ink),
          bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: ink),
          bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: muted,
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}
