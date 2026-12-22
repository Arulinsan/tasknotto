import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist/data/repositories/user_preferences_repository.dart';
import 'package:todolist/models/user_preferences.dart';
import 'package:todolist/screens/onboarding_flow.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('requires a name and persists it before advancing', (
    tester,
  ) async {
    final repository = UserPreferencesRepository();
    await tester.pumpWidget(
      MaterialApp(home: OnboardingFlow(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name to continue.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('onboarding-name')),
      '  Arul  ',
    );
    await tester.pump();
    expect(find.text('Hello, Arul!'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('What are you working on?'), findsOneWidget);
    final preferences = await repository.load();
    expect(preferences.name, 'Arul');
    expect(preferences.onboardingStep, 1);
    expect(preferences.onboardingCompleted, isFalse);
  });

  testWidgets('supports choosing activities and navigating back', (
    tester,
  ) async {
    final repository = UserPreferencesRepository();
    await repository.saveDraft(
      const UserPreferences(name: 'Arul', onboardingStep: 0),
    );
    await tester.pumpWidget(
      MaterialApp(home: OnboardingFlow(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Set your daily focus goal.'), findsOneWidget);
    final preferences = await repository.load();
    expect(preferences.activities, contains('Study'));

    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('What are you working on?'), findsOneWidget);
  });
}
