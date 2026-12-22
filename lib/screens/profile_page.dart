import 'package:material_ui/material_ui.dart';

import '../analytics/insight_calculator.dart';
import '../models/todo_task.dart';
import '../models/user_preferences.dart';
import '../screens/insight_page.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.preferences,
    required this.onEditName,
    required this.tasks,
    required this.insightRange,
    required this.dailyTaskTarget,
    required this.onInsightRangeChanged,
    this.onUpdateDailyGoal,
    this.onToggleReminders,
    this.onTestNotification,
    this.onReplayTutorial,
    super.key,
  });

  final UserPreferences preferences;
  final VoidCallback onEditName;
  final List<TodoTask> tasks;
  final InsightDateRange insightRange;
  final int dailyTaskTarget;
  final ValueChanged<InsightDateRange> onInsightRangeChanged;
  final ValueChanged<int>? onUpdateDailyGoal;
  final ValueChanged<bool>? onToggleReminders;
  final VoidCallback? onTestNotification;
  final VoidCallback? onReplayTutorial;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 118),
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Profile',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          if (onReplayTutorial != null)
            PopupMenuButton<String>(
              tooltip: 'Profile options',
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'tutorial') onReplayTutorial!();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'tutorial', child: Text('Tutorial')),
              ],
            ),
        ],
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: line),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: _avatarBackground,
              foregroundColor: _avatarForeground,
              child: preferences.avatar == 'initial'
                  ? Text(
                      preferences.name.isEmpty
                          ? '?'
                          : preferences.name[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Icon(_avatarIcon, size: 36),
            ),
            const SizedBox(height: 14),
            Text(
              preferences.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                Pill(
                  text: '${preferences.dailyTaskTarget} tasks / day',
                  background: lime,
                  foreground: onLime,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onEditName,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit name'),
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      if (onUpdateDailyGoal != null || onToggleReminders != null) ...[
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  'Preferences',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (onUpdateDailyGoal != null)
                _PreferenceTile(
                  icon: Icons.flag_outlined,
                  iconBackground: lime,
                  iconColor: onLime,
                  title: 'Daily goal',
                  subtitle: '${preferences.dailyTaskTarget} tasks per day',
                  onTap: () => _pickDailyGoal(context),
                ),
              if (onToggleReminders != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: butter,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          size: 19,
                          color: onButter,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Task reminders',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w500),
                            ),
                            if (onTestNotification != null)
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: onTestNotification,
                                child: const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Text(
                                    'Send test notification',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: onLavender,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Switch(
                        value: preferences.taskRemindersEnabled,
                        onChanged: onToggleReminders,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 20),
      InsightContent(
        tasks: tasks,
        range: insightRange,
        dailyTaskTarget: dailyTaskTarget,
        onRangeChanged: onInsightRangeChanged,
      ),
    ],
  );

  Future<void> _pickDailyGoal(BuildContext context) async {
    const presets = [3, 5, 8, 10, 15];
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Daily task goal',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            for (final count in presets)
              ListTile(
                title: Text('$count tasks per day'),
                trailing: preferences.dailyTaskTarget == count
                    ? const Icon(Icons.check, color: ink)
                    : null,
                onTap: () => Navigator.pop(sheetContext, count),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (selected != null) onUpdateDailyGoal?.call(selected);
  }

  Color get _avatarBackground => switch (preferences.avatar) {
    'lavender' => lavender,
    'butter' => butter,
    'lime' => ink,
    'photo' => card,
    _ => lime,
  };

  Color get _avatarForeground => switch (preferences.avatar) {
    'lavender' => onLavender,
    'butter' => onButter,
    'lime' => Colors.white,
    'photo' => muted,
    _ => onLime,
  };

  IconData get _avatarIcon => switch (preferences.avatar) {
    'lavender' => Icons.wb_sunny,
    'butter' => Icons.spa,
    'lime' => Icons.bolt,
    'photo' => Icons.person,
    _ => Icons.person,
  };
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: muted),
        ],
      ),
    ),
  );
}

class EditProfileNameDialog extends StatefulWidget {
  const EditProfileNameDialog({required this.initialName, super.key});

  final String initialName;

  @override
  State<EditProfileNameDialog> createState() => _EditProfileNameDialogState();
}

class _EditProfileNameDialogState extends State<EditProfileNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit profile'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        maxLength: 40,
        decoration: const InputDecoration(
          labelText: 'Your name',
          hintText: 'Enter your name',
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your name';
          }
          return null;
        },
        onFieldSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _save,
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
        ),
        child: const Text('Save'),
      ),
    ],
  );
}
