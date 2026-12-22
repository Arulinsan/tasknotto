import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({
    required this.tasks,
    required this.filter,
    required this.groupByProject,
    required this.onFilter,
    required this.onGroup,
    required this.onToggle,
    required this.onOpen,
    this.completionTargetKey,
    super.key,
  });

  final List<TodoTask> tasks;
  final String? filter;
  final bool groupByProject;
  final ValueChanged<String?> onFilter;
  final VoidCallback onGroup;
  final ValueChanged<TodoTask> onToggle;
  final ValueChanged<TodoTask> onOpen;
  final GlobalKey? completionTargetKey;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _upcomingExpanded = false;
  bool _completedExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var visible =
        widget.tasks.where((task) {
          final matchesQuery =
              task.title.toLowerCase().contains(_query.toLowerCase()) ||
              task.project.toLowerCase().contains(_query.toLowerCase()) ||
              task.notes.toLowerCase().contains(_query.toLowerCase()) ||
              task.tags.any(
                (tag) => tag.toLowerCase().contains(_query.toLowerCase()),
              );
          final matchesFilter = switch (widget.filter) {
            'Today' => task.isToday && !task.completed,
            'Upcoming' => !task.isToday && !task.completed,
            'Completed' => task.completed,
            _ => true,
          };
          return matchesQuery && matchesFilter;
        }).toList()..sort((a, b) {
          if (a.completed != b.completed) return a.completed ? 1 : -1;
          return a.dueDate.compareTo(b.dueDate);
        });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 118),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tasks',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            SoftButton(
              icon: Icons.folder_open_outlined,
              label: widget.groupByProject ? 'By date' : 'By project',
              onTap: widget.onGroup,
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search tasks',
            prefixIcon: const Icon(Icons.search, color: muted),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            fillColor: card,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in ['All', 'Today', 'Upcoming', 'Completed'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TaskFilterChip(
                    label: filter,
                    selected: (widget.filter ?? 'All') == filter,
                    onTap: () =>
                        widget.onFilter(filter == 'All' ? null : filter),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (visible.isEmpty)
          KeyedSubtree(
            key: widget.completionTargetKey,
            child: _NoTasks(
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
                widget.onFilter(null);
              },
            ),
          )
        else
          ..._buildTaskSections(
            visible,
            visible.where((task) => !task.completed).firstOrNull ??
                visible.firstOrNull,
          ),
      ],
    );
  }

  List<Widget> _buildTaskSections(
    List<TodoTask> tasks,
    TodoTask? completionTarget,
  ) {
    final sections = <String, List<TodoTask>>{
      'Today': [],
      'Upcoming': [],
      'Completed': [],
    };
    for (final task in tasks) {
      final section = task.completed
          ? 'Completed'
          : task.isToday
          ? 'Today'
          : 'Upcoming';
      sections[section]!.add(task);
    }

    return sections.entries.where((entry) => entry.value.isNotEmpty).expand((
      entry,
    ) {
      final expandForTutorial =
          entry.key == 'Completed' &&
          identical(entry.value.first, completionTarget) &&
          widget.completionTargetKey != null;
      final widgets = <Widget>[
        _sectionHeader(
          entry.key,
          entry.value.length,
          forceExpanded: expandForTutorial,
        ),
      ];
      if (!_isSectionExpanded(entry.key, forceExpanded: expandForTutorial)) {
        return widgets;
      }
      if (widget.groupByProject) {
        final groups = <String, List<TodoTask>>{};
        for (final task in entry.value) {
          groups.putIfAbsent(task.project, () => []).add(task);
        }
        for (final group in groups.entries) {
          widgets.add(
            _ProjectGroupHeading(project: group.key, count: group.value.length),
          );
          widgets.addAll(
            group.value.map(
              (task) => _taskCard(
                task,
                showProject: false,
                completionTarget: completionTarget,
              ),
            ),
          );
        }
      } else {
        widgets.addAll(
          entry.value.map(
            (task) => _taskCard(task, completionTarget: completionTarget),
          ),
        );
      }
      return widgets;
    }).toList();
  }

  Widget _sectionHeader(String title, int count, {bool forceExpanded = false}) {
    final isUpcoming = title == 'Upcoming';
    final isCompleted = title == 'Completed';
    if (!isUpcoming && !isCompleted) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
        child: SectionHeading(title: title, trailing: '$count'),
      );
    }

    final expanded = _isSectionExpanded(title, forceExpanded: forceExpanded);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() {
            if (isUpcoming) {
              _upcomingExpanded = !_upcomingExpanded;
            } else {
              _completedExpanded = !_completedExpanded;
            }
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: SectionHeading(
                    title: title,
                    trailing: '$count',
                    trailingColor: isCompleted ? lime : card,
                    trailingTextColor: isCompleted ? onLime : muted,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  child: const Icon(Icons.expand_more, color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isSectionExpanded(String title, {bool forceExpanded = false}) {
    if (forceExpanded) return true;
    // Auto-expand sections when the user is actively searching or filtering.
    if (_query.trim().isNotEmpty || widget.filter == title) return true;
    return switch (title) {
      'Upcoming' => _upcomingExpanded,
      'Completed' => _completedExpanded,
      _ => true,
    };
  }

  Widget _taskCard(
    TodoTask task, {
    bool showProject = true,
    TodoTask? completionTarget,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: _TaskListCard(
      task: task,
      showProject: showProject,
      completionTargetKey: identical(task, completionTarget)
          ? widget.completionTargetKey
          : null,
      onToggle: () => widget.onToggle(task),
      onOpen: () => widget.onOpen(task),
    ),
  );
}

class _ProjectGroupHeading extends StatelessWidget {
  const _ProjectGroupHeading({required this.project, required this.count});

  final String project;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = projectColor(project);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: colors.$2, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            project,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
          const SizedBox(width: 8),
          Pill(
            text: '$count',
            background: colors.$1,
            foreground: colors.$2,
            fontSize: 10,
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider(height: 1, color: line)),
        ],
      ),
    );
  }
}

class _TaskListCard extends StatelessWidget {
  const _TaskListCard({
    required this.task,
    this.showProject = true,
    this.completionTargetKey,
    required this.onToggle,
    required this.onOpen,
  });

  final TodoTask task;
  final bool showProject;
  final Key? completionTargetKey;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final project = projectColor(task.project);
    final dueDateLabel = _dueDateLabel(task.dueDate);
    return Material(
      color: task.completed ? const Color(0xFFF1F1EE) : card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: task.completed
              ? Colors.transparent
              : line.withValues(alpha: .7),
        ),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 14, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TaskCheckbox(
                key: completionTargetKey,
                completed: task.completed,
                onTap: onToggle,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: task.completed ? muted : ink,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (showProject)
                          Pill(
                            text: task.project,
                            background: project.$1,
                            foreground: project.$2,
                          ),
                        Text(
                          '$dueDateLabel · ${task.time} · ${task.duration}m',
                          style: const TextStyle(
                            fontSize: 12,
                            color: muted,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (task.repeatType != 'none')
                          Pill(
                            text:
                                '${task.repeatType[0].toUpperCase()}${task.repeatType.substring(1)}',
                            background: lavender,
                            foreground: onLavender,
                          ),
                        if (!task.completed)
                          Pill(
                            text: task.priority,
                            background: task.priority == 'High'
                                ? const Color(0xFFFFDAD6)
                                : const Color(0xFFF1F1EE),
                            foreground: task.priority == 'High'
                                ? const Color(0xFF7A0909)
                                : muted,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _dueDateLabel(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final daysFromToday = day.difference(sampleToday).inDays;
  if (daysFromToday == 0) return 'Today';
  if (daysFromToday == 1) return 'Tomorrow';
  final dateLabel =
      '${shortWeekday(date)}, ${monthName(date).substring(0, 3)} ${date.day}';
  if (daysFromToday < 0) return 'Overdue · $dateLabel';
  return date.year == sampleToday.year ? dateLabel : '$dateLabel, ${date.year}';
}

class _NoTasks extends StatelessWidget {
  const _NoTasks({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 34, color: muted),
          const SizedBox(height: 10),
          Text(
            'No matching tasks',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'Try another search or clear your current filter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onClear,
            style: FilledButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: onLime,
            ),
            child: const Text('Show all tasks'),
          ),
        ],
      ),
    );
  }
}
