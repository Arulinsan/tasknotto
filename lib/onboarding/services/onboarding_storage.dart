import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorage {
  static const _completionKey = 'hasCompletedOnboarding';

  Future<bool> hasCompletedOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_completionKey) ?? false;
  }

  Future<void> markCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_completionKey, true);
    if (!saved) {
      throw StateError('Could not save onboarding completion.');
    }
  }

  Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_completionKey, false);
    if (!saved) {
      throw StateError('Could not reset onboarding completion.');
    }
  }
}
