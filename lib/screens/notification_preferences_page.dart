import 'package:material_ui/material_ui.dart';

import '../theme/flowtask_colors.dart';
import '../widgets/onboarding_components.dart';

class NotificationPreferencesPage extends StatelessWidget {
  const NotificationPreferencesPage({
    required this.taskRemindersEnabled,
    required this.dailyDigestEnabled,
    required this.deadlineAlertsEnabled,
    required this.permissionPromptVisible,
    required this.permissionMessage,
    required this.onTaskRemindersChanged,
    required this.onDailyDigestChanged,
    required this.onDeadlineAlertsChanged,
    required this.onRequestPermission,
    required this.onDismissPermission,
    required this.onBack,
    required this.onSkip,
    required this.onContinue,
    super.key,
  });

  final bool taskRemindersEnabled;
  final bool dailyDigestEnabled;
  final bool deadlineAlertsEnabled;
  final bool permissionPromptVisible;
  final String? permissionMessage;
  final ValueChanged<bool> onTaskRemindersChanged;
  final ValueChanged<bool> onDailyDigestChanged;
  final ValueChanged<bool> onDeadlineAlertsChanged;
  final VoidCallback onRequestPermission;
  final VoidCallback onDismissPermission;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => OnboardingStepLayout(
    step: 4,
    title: 'Stay on top of your tasks.',
    subtitle: 'Choose how you want Tasknotto to remind you.',
    onBack: onBack,
    onSkip: onSkip,
    onContinue: onContinue,
    child: Column(
      children: [
        OnboardingNotificationCard(
          title: 'Enable task reminders',
          subtitle: 'Gentle nudges before scheduled blocks',
          icon: Icons.notifications_active_outlined,
          color: lime,
          value: taskRemindersEnabled,
          onChanged: onTaskRemindersChanged,
        ),
        const SizedBox(height: 12),
        OnboardingNotificationCard(
          title: 'Daily productivity reminder',
          subtitle: 'Morning summary to plan your focus',
          icon: Icons.wb_twilight,
          color: butter,
          value: dailyDigestEnabled,
          onChanged: onDailyDigestChanged,
        ),
        const SizedBox(height: 12),
        OnboardingNotificationCard(
          title: 'Upcoming deadline notifications',
          subtitle: 'Alerts when a due time approaches',
          icon: Icons.event_available,
          color: lavender,
          value: deadlineAlertsEnabled,
          onChanged: onDeadlineAlertsChanged,
        ),
        if (permissionPromptVisible) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Allow Tasknotto notifications?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  permissionMessage ?? 'Your device will ask for permission so reminders arrive on time.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: onDismissPermission,
                      child: const Text('Not now'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: onRequestPermission,
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Allow'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
