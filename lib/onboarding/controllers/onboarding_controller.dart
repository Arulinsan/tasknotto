import 'package:flutter/foundation.dart';

import '../models/onboarding_step.dart';
import '../services/onboarding_storage.dart';

class OnboardingController extends ChangeNotifier {
  OnboardingController({required this.storage});

  final OnboardingStorage storage;
  int _currentIndex = 0;
  bool _isVisible = false;
  bool _isFinalMessage = false;
  bool _hasCheckedStorage = false;

  int get currentIndex => _currentIndex;
  int get progressStep => _currentIndex + 1;
  bool get isVisible => _isVisible;
  bool get isFinalMessage => _isFinalMessage;
  bool get canGoBack => _isFinalMessage || _currentIndex > 0;
  OnboardingStep get currentStep => OnboardingStep.steps[_currentIndex];

  Future<void> startIfNeeded() async {
    if (_hasCheckedStorage || _isVisible) return;
    try {
      final completed = await storage.hasCompletedOnboarding();
      _hasCheckedStorage = true;
      if (!completed) _start();
    } catch (_) {
      _hasCheckedStorage = false;
      rethrow;
    }
  }

  void _start() {
    _currentIndex = 0;
    _isFinalMessage = false;
    _isVisible = true;
    notifyListeners();
  }

  Future<void> replay() async {
    await storage.reset();
    _hasCheckedStorage = true;
    _start();
  }

  void next() {
    if (!_isVisible) return;
    if (_isFinalMessage) {
      return;
    }
    if (_currentIndex == OnboardingStep.steps.length - 1) {
      _isFinalMessage = true;
    } else {
      _currentIndex++;
    }
    notifyListeners();
  }

  void back() {
    if (!_isVisible || !canGoBack) return;
    if (_isFinalMessage) {
      _isFinalMessage = false;
    } else {
      _currentIndex--;
    }
    notifyListeners();
  }

  Future<void> skip() => complete();

  Future<void> complete() async {
    if (!_isVisible) return;
    await storage.markCompleted();
    _isVisible = false;
    _isFinalMessage = false;
    notifyListeners();
  }
}
