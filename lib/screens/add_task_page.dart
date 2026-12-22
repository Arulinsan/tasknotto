import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({
    required this.onCancel,
    required this.onSave,
    this.projects = const [],
    this.availableTags = const [],
    this.initialTask,
    this.categoriesAndPriorityTargetKey,
    this.autofocusTitle = true,
    super.key,
  });

  final VoidCallback onCancel;
  final Future<void> Function(TodoTask) onSave;
  final TodoTask? initialTask;
  final List<String> projects;
  final List<String> availableTags;
  final GlobalKey? categoriesAndPriorityTargetKey;
  final bool autofocusTitle;

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  String _when = 'Today';
  String _priority = 'Medium';
  String _project = 'App Dev';
  DateTime _dueDate = sampleToday;
  bool _moreOptions = false;
  String? _validationMessage;
  bool _saving = false;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  int _duration = 30;
  int? _reminderMinutes = 15;
  String _repeatType = 'none';
  final Set<String> _selectedTags = {};

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    if (task != null) {
      _titleController.text = task.title;
      _notesController.text = task.notes;
      _priority = task.priority;
      _project = task.project;
      _dueDate = task.dueDate;
      _when = sameDay(task.dueDate, sampleToday)
          ? 'Today'
          : sameDay(task.dueDate, sampleToday.add(const Duration(days: 1)))
          ? 'Tomorrow'
          : 'Pick date';
      _moreOptions =
          task.notes.isNotEmpty ||
          task.tags.isNotEmpty ||
          task.repeatType != 'none';
      final (hour, minute) = parseTaskTime(task.time);
      _time = TimeOfDay(hour: hour, minute: minute);
      _duration = task.duration;
      _reminderMinutes = task.reminderMinutes;
      _repeatType = task.repeatType;
      _selectedTags.addAll(task.tags);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 8),
          child: Row(
            children: [
              RoundIconButton(icon: Icons.close, onTap: widget.onCancel),
              const Spacer(),
              Text(
                widget.initialTask == null ? 'New task' : 'Edit task',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const Spacer(),
              const SizedBox(width: 44),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: TextField(
                  controller: _titleController,
                  autofocus: widget.autofocusTitle,
                  maxLines: 2,
                  minLines: 1,

                  style: TextStyle(
                    color: Colors.grey.shade900,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'What would you like to get done?',

                    hintStyle: TextStyle(
                      color: muted,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),

                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (_validationMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    _validationMessage!,
                    style: const TextStyle(color: danger, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 22),
              const _FieldLabel('When'),
              const SizedBox(height: 9),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ChoiceChip(
                    label: 'Today',
                    icon: Icons.wb_sunny_outlined,
                    selected: _when == 'Today',
                    onTap: () => _chooseWhen('Today'),
                  ),
                  _ChoiceChip(
                    label: 'Tomorrow',
                    icon: Icons.event_outlined,
                    selected: _when == 'Tomorrow',
                    onTap: () => _chooseWhen('Tomorrow'),
                  ),
                  _ChoiceChip(
                    label: _when == 'Pick date'
                        ? '${shortWeekday(_dueDate)}, ${monthName(_dueDate).substring(0, 3)} ${_dueDate.day}'
                        : 'Pick date',
                    icon: Icons.schedule,
                    selected: _when == 'Pick date',
                    onTap: _pickDate,
                  ),
                  _ChoiceChip(
                    label: _time.format(context),
                    icon: Icons.access_time,
                    selected: true,
                    onTap: _pickTime,
                  ),
                ],
              ),
              SizedBox(
                key: widget.categoriesAndPriorityTargetKey,
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Priority'),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        for (final priority in ['Low', 'Medium', 'High'])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: priority == 'High' ? 0 : 8,
                              ),
                              child: _ChoiceChip(
                                label: priority,
                                selected: _priority == priority,
                                background: priority == 'Medium'
                                    ? butter
                                    : card,
                                foreground: priority == 'Medium'
                                    ? onButter
                                    : muted,
                                onTap: () =>
                                    setState(() => _priority = priority),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const _FieldLabel('Project'),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final project
                            in widget.projects.isEmpty
                                ? const [
                                    'App Dev',
                                    'Work',
                                    'Learning',
                                    'Personal',
                                  ]
                                : widget.projects)
                          _ChoiceChip(
                            label: project,
                            selected: _project == project,
                            background: projectColor(project).$1,
                            foreground: projectColor(project).$2,
                            onTap: () => setState(() => _project = project),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Material(
                color: const Color(0xFFF1F1EE),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _moreOptions = !_moreOptions),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.tune, size: 19),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text(
                            'More options',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Icon(
                          _moreOptions ? Icons.expand_less : Icons.expand_more,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_moreOptions) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _OptionCard(
                        title: 'Reminder',
                        value: _reminderLabel(),
                        onTap: _pickReminder,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _OptionCard(
                        title: 'Repeat',
                        value: _repeatLabel(),
                        onTap: _pickRepeat,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _OptionCard(
                        title: 'Duration',
                        value: '$_duration min',
                        onTap: _pickDuration,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _OptionCard(
                        title: 'Tags',
                        value: _selectedTags.isEmpty
                            ? '+ Add tag'
                            : '${_selectedTags.length} selected',
                        onTap: _pickTags,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Add context, links, or quick notes...',
                    filled: true,
                    fillColor: card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(widget.initialTask == null ? Icons.add : Icons.check),
              label: Text(
                widget.initialTask == null ? 'Add task' : 'Save changes',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _chooseWhen(String value) {
    setState(() {
      _when = value;
      _dueDate = value == 'Tomorrow'
          ? sampleToday.add(const Duration(days: 1))
          : sampleToday;
    });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (date != null && mounted) {
      setState(() {
        _dueDate = date;
        _when = 'Pick date';
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null && mounted) setState(() => _time = time);
  }

  String _reminderLabel() {
    if (_reminderMinutes == null) return 'None';
    if (_reminderMinutes == 60) return '1 hour before';
    return '$_reminderMinutes min before';
  }

  Future<void> _pickReminder() async {
    // Use a sentinel value so dismissing the sheet (null) preserves the current reminder.
    const noneReminder = -1;
    const choices = <int>[noneReminder, 5, 15, 30, 60];
    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: choices
              .map(
                (value) => ListTile(
                  title: Text(
                    value == noneReminder
                        ? 'None'
                        : value == 60
                        ? '1 hour before'
                        : '$value minutes before',
                  ),
                  trailing:
                      (value == noneReminder
                          ? _reminderMinutes == null
                          : _reminderMinutes == value)
                      ? const Icon(Icons.check, color: ink)
                      : null,
                  onTap: () => Navigator.pop(context, value),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => _reminderMinutes = result == noneReminder ? null : result);
    }
  }

  String _repeatLabel() => switch (_repeatType) {
    'daily' => 'Daily',
    'weekly' => 'Weekly',
    'monthly' => 'Monthly',
    _ => 'Does not repeat',
  };

  Future<void> _pickRepeat() async {
    const choices = ['none', 'daily', 'weekly', 'monthly'];
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: choices
              .map(
                (value) => ListTile(
                  title: Text(
                    value == 'none'
                        ? 'Does not repeat'
                        : '${value[0].toUpperCase()}${value.substring(1)}',
                  ),
                  onTap: () => Navigator.pop(context, value),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (result != null && mounted) setState(() => _repeatType = result);
  }

  Future<void> _pickDuration() async {
    const choices = [15, 30, 45, 60, 90, 120];
    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: choices
              .map(
                (value) => ListTile(
                  title: Text('$value minutes'),
                  onTap: () => Navigator.pop(context, value),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (result != null && mounted) setState(() => _duration = result);
  }

  Future<void> _pickTags() async {
    final selected = Set<String>.from(_selectedTags);
    final result = await showDialog<Set<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Select tags'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.availableTags
                      .map(
                        (tag) => FilterChip(
                          label: Text(tag),
                          selected: selected.contains(tag),
                          onSelected: (value) => setDialogState(() {
                            if (value) {
                              selected.add(tag);
                            } else {
                              selected.remove(tag);
                            }
                          }),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tagController,
                  decoration: const InputDecoration(
                    hintText: 'Create a tag',
                    isDense: true,
                  ),
                  onSubmitted: (value) {
                    final tag = value.trim();
                    if (tag.isNotEmpty) {
                      setDialogState(() {
                        selected.add(tag);
                        _tagController.clear();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final tag = _tagController.text.trim();
                if (tag.isNotEmpty) selected.add(tag);
                Navigator.pop(context, selected);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _selectedTags
          ..clear()
          ..addAll(result);
      });
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _validationMessage = 'Add a title to save your task.');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        TodoTask(
          title: title,
          project: _project,
          dueDate: _dueDate,
          time:
              '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
          duration: _duration,
          priority: _priority,
          notes: _notesController.text.trim(),
          reminderMinutes: _reminderMinutes,
          repeatType: _repeatType,
          tags: _selectedTags.toList(),
          completed: widget.initialTask?.completed ?? false,
          status: widget.initialTask?.status ?? 'todo',
          completedAt: widget.initialTask?.completedAt,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.title, required this.value, this.onTap});

  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: card,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 11, color: muted)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    ),
  );
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.background,
    this.foreground,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final color = selected ? (background ?? ink) : (background ?? card);
    final textColor = selected
        ? (foreground ?? (background == null ? Colors.white : onLavender))
        : (foreground ?? muted);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? ink.withValues(alpha: .45) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check, size: 15, color: textColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: muted,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
  );
}
