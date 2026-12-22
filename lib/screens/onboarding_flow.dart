import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_service.dart';
import '../data/repositories/user_preferences_repository.dart';
import '../models/user_preferences.dart';
import 'activity_preferences_page.dart';
import 'daily_focus_goal_page.dart';
import 'notification_preferences_page.dart';
import 'personal_info_page.dart';
import 'setup_complete_page.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({required this.repository, super.key});

  final UserPreferencesRepository repository;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customTargetController = TextEditingController(
    text: '6',
  );
  UserPreferences _preferences = const UserPreferences();
  Timer? _saveTimer;
  int _step = 0;
  bool _loading = true;
  bool _permissionPromptVisible = false;
  bool _permissionAsked = false;
  String? _nameError;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _nameController.dispose();
    _customTargetController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final preferences = await widget.repository.load();
      if (!mounted) return;
      _nameController.text = preferences.name;
      if (![3, 5, 8, 10].contains(preferences.dailyTaskTarget)) {
        _customTargetController.text = '${preferences.dailyTaskTarget}';
      }
      setState(() {
        _preferences = preferences;
        _step = preferences.onboardingStep.clamp(0, 4);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  void _updatePreferences(UserPreferences next) {
    setState(() => _preferences = next);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 250), () {
      unawaited(_persistDraft());
    });
  }

  Future<void> _persistDraft() async {
    try {
      await widget.repository.saveDraft(
        _preferences.copyWith(onboardingStep: _step),
      );
    } catch (error) {
      if (mounted) _showMessage('Could not save your setup: $error');
    }
  }

  Future<void> _moveTo(int step) async {
    _saveTimer?.cancel();
    if (step > _step && _step == 0 && _nameController.text.trim().isEmpty) {
      setState(() => _nameError = 'Please enter your name to continue.');
      return;
    }
    if (step > _step &&
        _step == 2 &&
        ![3, 5, 8, 10].contains(_preferences.dailyTaskTarget)) {
      final customTarget = int.tryParse(_customTargetController.text);
      if (customTarget == null || customTarget < 1 || customTarget > 50) {
        _showMessage('Enter a custom target from 1 to 50.');
        return;
      }
    }
    setState(() {
      _step = step.clamp(0, 4);
      _preferences = _preferences.copyWith(
        name: _nameController.text.trim(),
        onboardingStarted: true,
        onboardingStep: _step,
      );
    });
    await _persistDraft();
  }

  void _back() {
    if (_step == 0) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/welcome');
      }
      return;
    }
    unawaited(_moveTo(_step - 1));
  }

  void _skip() {
    if (_step == 2) {
      _customTargetController.text = '${_preferences.dailyTaskTarget}';
    }
    unawaited(_moveTo(_step + 1));
  }

  Future<void> _complete() async {
    _saveTimer?.cancel();
    if (_preferences.name.trim().isEmpty) {
      _showMessage('Please enter your name before finishing setup.');
      setState(() => _step = 0);
      return;
    }
    try {
      final completed = _preferences.copyWith(
        name: _preferences.name.trim(),
        onboardingStep: 4,
      );
      await widget.repository.completeOnboarding(completed);
      if (!mounted) return;
      context.go('/today');
    } catch (error) {
      if (mounted) _showMessage('Could not finish setup: $error');
    }
  }

  void _setName(String name) {
    if (_nameError != null) setState(() => _nameError = null);
    _updatePreferences(_preferences.copyWith(name: name));
  }

  void _setAvatar(String avatar) {
    _updatePreferences(_preferences.copyWith(avatar: avatar));
  }

  void _toggleActivity(String activity) {
    final selected = _preferences.activities.toSet();
    if (!selected.add(activity)) selected.remove(activity);
    _updatePreferences(_preferences.copyWith(activities: selected.toList()));
  }

  void _setTarget(int target) {
    _updatePreferences(_preferences.copyWith(dailyTaskTarget: target));
  }

  void _setNotificationPreference({
    required bool enabled,
    required bool Function(UserPreferences) currentValue,
    required UserPreferences Function(UserPreferences, bool) update,
  }) {
    final wasEnabled = currentValue(_preferences);
    _updatePreferences(update(_preferences, enabled));
    if (enabled && !wasEnabled && !_permissionAsked) {
      setState(() => _permissionPromptVisible = true);
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      final granted = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      setState(() {
        _permissionPromptVisible = false;
        _permissionAsked = true;
      });
      _showMessage(
        granted
            ? 'Reminders enabled — notifications are ready.'
            : 'Notifications are not enabled in device settings.',
      );
    } catch (error) {
      if (mounted) {
        _showMessage('Could not request notification permission: $error');
      }
    }
  }

  Future<void> _clearAndRestart() async {
    try {
      await widget.repository.clear();
      await _loadPreferences();
    } catch (error) {
      if (mounted) _showMessage('Could not reset saved setup: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 12),
                  Text('Could not load your setup.\n$_loadError'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: [
                      TextButton(
                        onPressed: _loadPreferences,
                        child: const Text('Try again'),
                      ),
                      TextButton(
                        onPressed: _clearAndRestart,
                        child: const Text('Reset setup'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) _back();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: switch (_step) {
          0 => PersonalInfoPage(
            key: const ValueKey('personal-info'),
            nameController: _nameController,
            avatar: _preferences.avatar,
            nameError: _nameError,
            onNameChanged: _setName,
            onAvatarChanged: _setAvatar,
            onBack: _back,
            onContinue: () => unawaited(_moveTo(1)),
          ),
          1 => ActivityPreferencesPage(
            key: const ValueKey('activity-preferences'),
            selectedActivities: _preferences.activities.toSet(),
            onToggleActivity: _toggleActivity,
            onBack: _back,
            onSkip: _skip,
            onContinue: () => unawaited(_moveTo(2)),
          ),
          2 => DailyFocusGoalPage(
            key: const ValueKey('daily-focus-goal'),
            target: _preferences.dailyTaskTarget,
            customTargetController: _customTargetController,
            onTargetChanged: _setTarget,
            onBack: _back,
            onSkip: _skip,
            onContinue: () => unawaited(_moveTo(3)),
          ),
          3 => NotificationPreferencesPage(
            key: const ValueKey('notification-preferences'),
            taskRemindersEnabled: _preferences.taskRemindersEnabled,
            dailyDigestEnabled: _preferences.dailyDigestEnabled,
            deadlineAlertsEnabled: _preferences.deadlineAlertsEnabled,
            permissionPromptVisible: _permissionPromptVisible,
            permissionMessage: null,
            onTaskRemindersChanged: (enabled) => _setNotificationPreference(
              enabled: enabled,
              currentValue: (prefs) => prefs.taskRemindersEnabled,
              update: (prefs, value) =>
                  prefs.copyWith(taskRemindersEnabled: value),
            ),
            onDailyDigestChanged: (enabled) => _setNotificationPreference(
              enabled: enabled,
              currentValue: (prefs) => prefs.dailyDigestEnabled,
              update: (prefs, value) =>
                  prefs.copyWith(dailyDigestEnabled: value),
            ),
            onDeadlineAlertsChanged: (enabled) => _setNotificationPreference(
              enabled: enabled,
              currentValue: (prefs) => prefs.deadlineAlertsEnabled,
              update: (prefs, value) =>
                  prefs.copyWith(deadlineAlertsEnabled: value),
            ),
            onRequestPermission: () =>
                unawaited(_requestNotificationPermission()),
            onDismissPermission: () => setState(() {
              _permissionPromptVisible = false;
              _permissionAsked = true;
            }),
            onBack: _back,
            onSkip: _skip,
            onContinue: () => unawaited(_moveTo(4)),
          ),
          _ => SetupCompletePage(
            key: const ValueKey('setup-complete'),
            preferences: _preferences,
            onBack: _back,
            onComplete: () => unawaited(_complete()),
          ),
        },
      ),
    );
  }
}
