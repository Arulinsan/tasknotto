import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist/data/repositories/user_preferences_repository.dart';
import 'package:todolist/screens/onboarding_flow.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('completing onboarding saves and opens Today', (tester) async {
    final repository = UserPreferencesRepository();
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingFlow(repository: repository),
        ),
        GoRoute(
          path: '/today',
          builder: (context, state) => const Scaffold(body: Text('Today')),
        ),
        GoRoute(
          path: '/welcome',
          builder: (context, state) => const Scaffold(body: Text('Welcome')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('onboarding-name')),
      'Arul',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8 tasks per day'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Allow Tasknotto notifications?'), findsOneWidget);
    await tester.ensureVisible(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome aboard, Arul!'), findsOneWidget);
    expect((await repository.load()).onboardingCompleted, isFalse);

    await tester.tap(find.text('Go to My Dashboard'));
    await tester.pumpAndSettle();

    final preferences = await repository.load();
    expect(find.text('Today'), findsOneWidget);
    expect(preferences.onboardingCompleted, isTrue);
    expect(preferences.name, 'Arul');
    expect(preferences.activities, contains('Study'));
    expect(preferences.dailyTaskTarget, 8);
    expect(preferences.taskRemindersEnabled, isTrue);
  });
}
