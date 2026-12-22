import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist/data/repositories/user_preferences_repository.dart';
import 'package:todolist/models/user_preferences.dart';

void main() {
  const storageKey = 'flowtask_user_preferences';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('missing preferences use onboarding defaults', () async {
    final preferences = await UserPreferencesRepository().load();

    expect(preferences.name, isEmpty);
    expect(preferences.dailyTaskTarget, 5);
    expect(preferences.activities, UserPreferences.defaultActivities);
    expect(preferences.onboardingCompleted, isFalse);
  });

  test('saves and reloads profile and onboarding preferences', () async {
    final repository = UserPreferencesRepository();
    const preferences = UserPreferences(
      name: 'Arul',
      avatar: 'lavender',
      activities: ['Work', 'Study'],
      dailyTaskTarget: 8,
      taskRemindersEnabled: true,
      dailyDigestEnabled: true,
      deadlineAlertsEnabled: false,
    );

    await repository.saveDraft(preferences);
    final draft = await UserPreferencesRepository().load();
    expect(draft.name, 'Arul');
    expect(draft.activities, ['Work', 'Study']);
    expect(draft.dailyTaskTarget, 8);
    expect(draft.taskRemindersEnabled, isTrue);
    expect(draft.dailyDigestEnabled, isTrue);
    expect(draft.onboardingCompleted, isFalse);

    await repository.completeOnboarding(draft);
    final completed = await UserPreferencesRepository().load();
    expect(completed.onboardingCompleted, isTrue);
    expect(completed.onboardingStep, 4);
  });

  test('invalid stored fields safely fall back to valid defaults', () async {
    final storage = await SharedPreferences.getInstance();
    await storage.setString(
      storageKey,
      jsonEncode({
        'name': '  ',
        'avatar': 'unsupported',
        'activities': ['Work', 'unknown', 12],
        'dailyTaskTarget': 200,
        'taskRemindersEnabled': 'yes',
        'onboardingStep': 99,
      }),
    );

    final preferences = await UserPreferencesRepository().load();

    expect(preferences.name, isEmpty);
    expect(preferences.avatar, 'initial');
    expect(preferences.activities, ['Work']);
    expect(preferences.dailyTaskTarget, 50);
    expect(preferences.taskRemindersEnabled, isFalse);
    expect(preferences.onboardingStep, 4);
  });

  test('legacy profile name is retained for onboarding', () async {
    SharedPreferences.setMockInitialValues({'profile_name': 'Arul'});

    final preferences = await UserPreferencesRepository().load();

    expect(preferences.name, 'Arul');
    expect(preferences.onboardingCompleted, isFalse);
  });

  test('malformed preferences report a recoverable format error', () async {
    final storage = await SharedPreferences.getInstance();
    await storage.setString(storageKey, '{');

    await expectLater(
      UserPreferencesRepository().load(),
      throwsA(isA<FormatException>()),
    );
  });
}
