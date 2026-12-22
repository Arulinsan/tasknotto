import 'package:material_ui/material_ui.dart';

import '../theme/flowtask_colors.dart';
import '../widgets/onboarding_components.dart';

class DailyFocusGoalPage extends StatelessWidget {
  const DailyFocusGoalPage({
    required this.target,
    required this.customTargetController,
    required this.onTargetChanged,
    required this.onBack,
    required this.onSkip,
    required this.onContinue,
    super.key,
  });

  final int target;
  final TextEditingController customTargetController;
  final ValueChanged<int> onTargetChanged;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final isCustom = !const [3, 5, 8, 10].contains(target);
    return OnboardingStepLayout(
      step: 3,
      title: 'Set your daily focus goal.',
      subtitle: 'Choose a realistic target. You can update this anytime later.',
      onBack: onBack,
      onSkip: onSkip,
      onContinue: onContinue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily task target',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          for (final option in const [
            (3, 'Light'),
            (5, 'Balanced'),
            (8, 'Focused'),
            (10, 'Ambitious'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _GoalChoice(
                label: '${option.$1} tasks per day',
                note: option.$2,
                selected: !isCustom && target == option.$1,
                onTap: () => onTargetChanged(option.$1),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _GoalChoice(
              label: 'Custom target',
              note: '1–50 tasks',
              selected: isCustom,
              onTap: () {
                if (!isCustom) onTargetChanged(6);
              },
            ),
          ),
          if (isCustom) ...[
            const SizedBox(height: 4),
            TextField(
              key: const ValueKey('custom-daily-target'),
              controller: customTargetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tasks per day',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: card,
              ),
              onChanged: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null && parsed >= 1 && parsed <= 50) {
                  onTargetChanged(parsed);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalChoice extends StatelessWidget {
  const _GoalChoice({
    required this.label,
    required this.note,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? lime : card,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? ink.withValues(alpha: .2) : line,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(note, style: Theme.of(context).textTheme.bodySmall),
            if (selected) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle, size: 18, color: ink),
            ],
          ],
        ),
      ),
    ),
  );
}
