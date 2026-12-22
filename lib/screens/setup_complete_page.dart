import 'package:material_ui/material_ui.dart';

import '../models/user_preferences.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/onboarding_components.dart';

class SetupCompletePage extends StatelessWidget {
  const SetupCompletePage({
    required this.preferences,
    required this.onBack,
    required this.onComplete,
    super.key,
  });

  final UserPreferences preferences;
  final VoidCallback onBack;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) => OnboardingStepLayout(
    step: 5,
    title: 'Your workspace is ready!',
    subtitle: "Everything is set. Let's make today productive.",
    onBack: onBack,
    onContinue: onComplete,
    continueLabel: 'Go to My Dashboard',
    child: Column(
      children: [
        const CircleAvatar(
          radius: 40,
          backgroundColor: lime,
          foregroundColor: onLime,
          child: Icon(Icons.check_circle, size: 42),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: lavender,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            'Welcome aboard, ${preferences.name}!',
            style: const TextStyle(
              color: onLavender,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected activities',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              if (preferences.activities.isEmpty)
                Text(
                  'No activity categories selected',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var index = 0;
                      index < preferences.activities.length;
                      index++
                    )
                      Chip(
                        label: Text(preferences.activities[index]),
                        backgroundColor: [lime, butter, lavender][index % 3],
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 14),
              _SummaryValue(
                label: 'Daily target',
                value: '${preferences.dailyTaskTarget} tasks / day',
              ),
              const SizedBox(height: 14),
              _SummaryValue(
                label: 'Notifications',
                value: _notificationSummary,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  String get _notificationSummary {
    final enabled = [
      if (preferences.taskRemindersEnabled) 'Task reminders',
      if (preferences.dailyDigestEnabled) 'Daily digest',
      if (preferences.deadlineAlertsEnabled) 'Deadline alerts',
    ];
    return enabled.isEmpty ? 'Off' : enabled.join(', ');
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
      ),
      const SizedBox(height: 4),
      Text(value, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}
