import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({
    required this.tasks,
    required this.profileName,
    required this.completedToday,
    required this.filter,
    required this.onFilter,
    required this.onToggle,
    required this.onOpen,
    this.progressTargetKey,
    super.key,
  });

  final List<TodoTask> tasks;
  final String profileName;
  final int completedToday;
  final String filter;
  final ValueChanged<String> onFilter;
  final ValueChanged<TodoTask> onToggle;
  final ValueChanged<TodoTask> onOpen;
  final GlobalKey? progressTargetKey;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    final name = widget.profileName.trim();
    final headline = name.isEmpty ? greeting : '$greeting, $name';
    final todays = widget.tasks.where((task) => task.isToday).toList();
    final open = todays.where((task) => !task.completed).toList();
    final completed = todays.where((task) => task.completed).toList();
    final focus = open.where((task) => task.isFocus).toList();
    final upcoming = open.where((task) => !task.isFocus).toList();
    final total = todays.length;
    final percent = total == 0
        ? 0
        : (widget.completedToday / total * 100).round();
    final showFocus = widget.filter != 'Upcoming' && focus.isNotEmpty;
    final showUpcoming = widget.filter != 'Focus';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 118),
      children: [
        Text(
          '${weekdayName(sampleToday)}, ${monthName(sampleToday)} ${sampleToday.day}',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 4),
        Text(headline, style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 22),
        KeyedSubtree(
          key: widget.progressTargetKey,
          child: _DailyProgress(
            completed: widget.completedToday,
            total: total,
            percent: percent,
          ),
        ),
        const SizedBox(height: 22),
        FilterRow(
          options: const ['All', 'Focus', 'Upcoming'],
          selected: widget.filter,
          onSelect: widget.onFilter,
        ),
        if (widget.filter == 'Focus' && focus.isEmpty) ...[
          const SizedBox(height: 24),
          const EmptyListCard(
            icon: Icons.bolt_outlined,
            title: 'Clear focus queue',
            message: 'No high-priority or due-soon tasks right now.',
          ),
        ],
        if (showFocus) ...[
          const SizedBox(height: 24),
          SectionHeading(
            title: 'Focus',
            trailing: '${focus.length} priority',
            trailingColor: butter,
            trailingTextColor: onButter,
          ),
          const SizedBox(height: 10),
          ...focus.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FocusTaskCard(
                task: task,
                onToggle: () => widget.onToggle(task),
                onOpen: () => widget.onOpen(task),
              ),
            ),
          ),
        ],
        if (showUpcoming) ...[
          const SizedBox(height: 16),
          const SectionHeading(title: 'Today'),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            EmptyListCard(
              icon: todays.isNotEmpty && open.isEmpty
                  ? Icons.celebration_outlined
                  : Icons.wb_sunny_outlined,
              title: todays.isNotEmpty && open.isEmpty
                  ? 'All done for today!'
                  : null,
              message: todays.isEmpty
                  ? 'Nothing planned today, ${name.isEmpty ? 'there' : name}. Tap + to add your first task.'
                  : open.isEmpty
                  ? 'Every task on your list is complete. Enjoy your day.'
                  : 'Nothing else planned for today.',
            )
          else
            ...upcoming.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _UpcomingTaskCard(
                  task: task,
                  onToggle: () => widget.onToggle(task),
                  onOpen: () => widget.onOpen(task),
                ),
              ),
            ),
        ],
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _showCompleted = !_showCompleted),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Completed (${completed.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Icon(
                    _showCompleted ? Icons.expand_less : Icons.expand_more,
                    color: muted,
                  ),
                ],
              ),
            ),
          ),
          if (_showCompleted)
            ...completed.map(
              (task) => _CompletedTaskRow(
                task: task,
                onTap: () => widget.onToggle(task),
              ),
            ),
        ],
      ],
    );
  }
}

class _DailyProgress extends StatelessWidget {
  const _DailyProgress({
    required this.completed,
    required this.total,
    required this.percent,
  });

  final int completed;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: line.withValues(alpha: .75)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x071E1F24),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline, size: 18, color: muted),
              const SizedBox(width: 8),
              Text(
                '$completed of $total tasks completed',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              Pill(text: '$percent%', background: lime, foreground: onLime),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: const Color(0xFFEAEAE6),
                color: ratio >= 1 ? onLime : ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusTaskCard extends StatelessWidget {
  const _FocusTaskCard({
    required this.task,
    required this.onToggle,
    required this.onOpen,
  });

  final TodoTask task;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: butter,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Pill(
                          text: task.project,
                          background: card,
                          foreground: ink,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: onButter, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TaskCheckbox(
                    completed: task.completed,
                    foreground: onButter,
                    onTap: onToggle,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: onButter.withValues(alpha: .8),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${task.time} · ${task.duration}m',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: onButter,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward, size: 17, color: onButter),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingTaskCard extends StatelessWidget {
  const _UpcomingTaskCard({
    required this.task,
    required this.onToggle,
    required this.onOpen,
  });

  final TodoTask task;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tagColor = projectColor(task.project);
    return Material(
      color: card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: line.withValues(alpha: .7)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
          child: Row(
            children: [
              TaskCheckbox(completed: task.completed, onTap: onToggle),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${task.time} · ${task.duration}m',
                      style: const TextStyle(
                        fontSize: 12,
                        color: muted,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Pill(
                text: task.project,
                background: tagColor.$1,
                foreground: tagColor.$2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletedTaskRow extends StatelessWidget {
  const _CompletedTaskRow({required this.task, required this.onTap});

  final TodoTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: onLime, size: 17),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                task.title,
                style: const TextStyle(
                  color: muted,
                  decoration: TextDecoration.lineThrough,
                  fontSize: 14,
                ),
              ),
            ),
            Text(
              task.time,
              style: const TextStyle(
                fontSize: 12,
                color: muted,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
