import 'package:material_ui/material_ui.dart';

import '../models/user_preferences.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/onboarding_components.dart';

class ActivityPreferencesPage extends StatelessWidget {
  const ActivityPreferencesPage({
    required this.selectedActivities,
    required this.onToggleActivity,
    required this.onBack,
    required this.onSkip,
    required this.onContinue,
    super.key,
  });

  final Set<String> selectedActivities;
  final ValueChanged<String> onToggleActivity;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  static const _activityDetails = {
    'Work': (Icons.work_outline, lavender),
    'Study': (Icons.school_outlined, lavender),
    'Personal Projects': (Icons.rocket_launch_outlined, butter),
    'Programming': (Icons.code, butter),
    'Business': (Icons.storefront_outlined, Color(0xFFF1F1EE)),
    'Daily Life': (Icons.home_outlined, lavender),
    'Other': (Icons.more_horiz, Color(0xFFF1F1EE)),
  };

  @override
  Widget build(BuildContext context) => OnboardingStepLayout(
    step: 2,
    title: 'What are you working on?',
    subtitle:
        "Pick your main focus areas. We'll set up matching categories for you.",
    onBack: onBack,
    onSkip: onSkip,
    onContinue: onContinue,
    child: GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.25,
      children: [
        for (final activity in UserPreferences.availableActivities)
          OnboardingSelectionCard(
            label: activity,
            icon: _activityDetails[activity]!.$1,
            color: _activityDetails[activity]!.$2,
            selected: selectedActivities.contains(activity),
            onTap: () => onToggleActivity(activity),
          ),
      ],
    ),
  );
}
