import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({
    required this.task,
    required this.onBack,
    required this.onToggle,
    required this.onEdit,
    required this.onTaskChanged,
    this.onDelete,
    this.onReschedule,
    this.activityLoader,
    super.key,
  });

  final TodoTask task;
  final VoidCallback onBack;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onTaskChanged;
  final VoidCallback? onDelete;
  final Future<void> Function(DateTime, String)? onReschedule;
  final Future<List<Map<String, Object?>>> Function(TodoTask)? activityLoader;

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  Future<List<Map<String, Object?>>>? _activityFuture;

  TodoTask get task => widget.task;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  @override
  void didUpdateWidget(covariant TaskDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.id != widget.task.id ||
        oldWidget.task.updatedAt != widget.task.updatedAt ||
        oldWidget.task.completed != widget.task.completed) {
      _loadActivities();
    }
  }

  void _loadActivities() {
    _activityFuture = widget.activityLoader?.call(widget.task);
  }

  @override
  Widget build(BuildContext context) {
    final project = projectColor(task.project);
    final heroColors = task.completed
        ? (lime, onLime)
        : task.priority.toLowerCase() == 'high'
        ? (butter, onButter)
        : (lavender, onLavender);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RoundIconButton(icon: Icons.arrow_back, onTap: widget.onBack),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.onDelete != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RoundIconButton(
                        icon: Icons.delete_outline,
                        onTap: () => _confirmDelete(context),
                      ),
                    ),
                  SoftButton(
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                    onTap: widget.onEdit,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: heroColors.$1,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Pill(
                          text: task.completed ? 'Completed' : 'In progress',
                          background: card,
                          foreground: task.completed ? onLime : ink,
                        ),
                        Pill(
                          text: '${task.priority} priority',
                          background: ink,
                          foreground: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: heroColors.$2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Due date',
                      value:
                          '${monthName(task.dueDate).substring(0, 3)} ${task.dueDate.day}, ${task.time}',
                    ),
                    _DetailRow(
                      icon: Icons.folder_outlined,
                      label: 'Project',
                      value: task.project,
                      valueColor: project.$2,
                      valueBackground: project.$1,
                    ),
                    _DetailRow(
                      icon: Icons.timer_outlined,
                      label: 'Estimated duration',
                      value: '${task.duration} min',
                    ),
                    _DetailRow(
                      icon: Icons.notifications_none,
                      label: 'Reminder',
                      value: task.reminderMinutes == null
                          ? 'None'
                          : task.reminderMinutes == 60
                          ? '1 hour before'
                          : '${task.reminderMinutes} min before',
                    ),
                    _DetailRow(
                      icon: Icons.repeat,
                      label: 'Repeat',
                      value: task.repeatType == 'none'
                          ? 'None'
                          : '${task.repeatType[0].toUpperCase()}${task.repeatType.substring(1)}',
                      last: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Notes', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.notes.isEmpty ? 'No notes added yet.' : task.notes,
                  style: const TextStyle(color: muted, height: 1.5),
                ),
              ),
              const SizedBox(height: 20),
              Text('Activity', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              if (task.tags.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: task.tags
                      .map(
                        (tag) => Pill(
                          text: tag,
                          background: const Color(0xFFF1F1EE),
                          foreground: muted,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
              ],
              if (widget.activityLoader == null)
                Text(
                  task.completed
                      ? 'Task marked as completed'
                      : 'Created in ${task.project}',
                  style: const TextStyle(fontSize: 13, color: muted),
                )
              else
                FutureBuilder<List<Map<String, Object?>>>(
                  future: _activityFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }
                    final rows = snapshot.data ?? [];
                    if (rows.isEmpty) {
                      return const Text(
                        'No activity yet.',
                        style: TextStyle(fontSize: 13, color: muted),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: rows
                          .map(
                            (row) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 6),
                                    child: CircleAvatar(
                                      radius: 3,
                                      backgroundColor: muted,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      row['description'] as String? ?? '',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showReschedule(context),
                  icon: const Icon(Icons.schedule),
                  label: const Text('Reschedule'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ink,
                    backgroundColor: card,
                    side: BorderSide(color: line.withValues(alpha: .9)),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: widget.onToggle,
                  icon: Icon(task.completed ? Icons.replay : Icons.check),
                  label: Text(task.completed ? 'Reopen' : 'Complete'),
                  style: FilledButton.styleFrom(
                    backgroundColor: task.completed ? lime : ink,
                    foregroundColor: task.completed ? onLime : Colors.white,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showReschedule(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: task.dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (!context.mounted || date == null) return;
    final (hour, minute) = parseTaskTime(task.time);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (!context.mounted || time == null || widget.onReschedule == null) return;
    final formatted =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await widget.onReschedule!(date, formatted);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This task and its activities will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) widget.onDelete?.call();
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBackground,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Color? valueBackground;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: line, width: .6)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: muted),
            ),
          ),
          if (valueBackground != null)
            Pill(
              text: value,
              background: valueBackground!,
              foreground: valueColor ?? ink,
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? ink,
                fontWeight: FontWeight.w500,
                fontFamily: 'monospace',
              ),
            ),
        ],
      ),
    );
  }
}
