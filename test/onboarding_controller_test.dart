import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist/onboarding/controllers/onboarding_controller.dart';
import 'package:todolist/onboarding/models/onboarding_step.dart';
import 'package:todolist/onboarding/services/onboarding_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'first launch starts the tour and completion prevents auto-start',
    () async {
      final storage = OnboardingStorage();
      final controller = OnboardingController(storage: storage);

      await controller.startIfNeeded();

      expect(controller.isVisible, isTrue);
      expect(controller.currentIndex, 0);
      expect(controller.currentStep.target, OnboardingTarget.dashboard);

      controller.next();
      expect(controller.currentIndex, 1);
      controller.back();
      expect(controller.currentIndex, 0);

      await controller.skip();
      expect(controller.isVisible, isFalse);
      expect(await storage.hasCompletedOnboarding(), isTrue);

      final returningController = OnboardingController(storage: storage);
      await returningController.startIfNeeded();
      expect(returningController.isVisible, isFalse);
    },
  );

  test('final step can be replayed and completed', () async {
    final storage = OnboardingStorage();
    final controller = OnboardingController(storage: storage);
    await controller.startIfNeeded();

    for (var index = 0; index < OnboardingStep.steps.length; index++) {
      controller.next();
    }

    expect(controller.isFinalMessage, isTrue);
    expect(controller.progressStep, OnboardingStep.steps.length);
    await controller.complete();
    expect(await storage.hasCompletedOnboarding(), isTrue);

    await controller.replay();
    expect(controller.isVisible, isTrue);
    expect(controller.currentIndex, 0);
    expect(await storage.hasCompletedOnboarding(), isFalse);
  });
}
