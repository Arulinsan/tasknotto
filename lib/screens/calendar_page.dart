import 'package:material_ui/material_ui.dart';

import '../models/todo_task.dart';
import '../theme/flowtask_colors.dart';
import '../widgets/common_widgets.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    required this.tasks,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onOpen,
    super.key,
  });

  final List<TodoTask> tasks;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<TodoTask> onOpen;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  double _horizontalDragDistance = 0.0;

  @override
  Widget build(BuildContext context) {
    final selectedDate = widget.selectedDate;
    final tasks = widget.tasks;
    final onSelectDate = widget.onSelectDate;
    final onOpen = widget.onOpen;
    final startOfWeek = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );
    final dayTasks =
        tasks.where((task) => sameDay(task.dueDate, selectedDate)).toList()
          ..sort((a, b) => a.time.compareTo(b.time));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 118),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Schedule',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${monthName(selectedDate)} ${selectedDate.year}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Previous week',
                  onPressed: () => onSelectDate(
                    selectedDate.subtract(const Duration(days: 7)),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Next week',
                  onPressed: () =>
                      onSelectDate(selectedDate.add(const Duration(days: 7))),
                  icon: const Icon(Icons.chevron_right),
                ),
                SoftButton(
                  icon: Icons.today_outlined,
                  label: 'Today',
                  onTap: () => onSelectDate(sampleToday),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 22),
        GestureDetector(
          key: const ValueKey('calendar-week-strip'),
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) {
            _horizontalDragDistance += details.delta.dx;
          },
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            final direction = _horizontalDragDistance.abs() > 40
                ? _horizontalDragDistance
                : velocity;
            _horizontalDragDistance = 0;
            if (direction == 0) return;
            onSelectDate(
              selectedDate.add(Duration(days: direction < 0 ? 7 : -7)),
            );
          },
          onHorizontalDragCancel: () => _horizontalDragDistance = 0,
          child: Row(
            children: List.generate(7, (index) {
              final date = startOfWeek.add(Duration(days: index));
              final selected = sameDay(date, selectedDate);
              final isToday = sameDay(date, sampleToday);
              final taskColors = tasks
                  .where((task) => sameDay(task.dueDate, date))
                  .map(
                    (task) =>
                        task.completed ? lime : projectColor(task.project).$1,
                  )
                  .toSet()
                  .take(3)
                  .toList();
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 6 ? 0 : 5),
                  child: Material(
                    color: selected
                        ? ink
                        : isToday
                        ? lime
                        : card,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onSelectDate(date),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            Text(
                              shortWeekday(date),
                              style: TextStyle(
                                fontSize: 10,
                                color: selected
                                    ? Colors.white70
                                    : isToday
                                    ? onLime
                                    : muted,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : isToday
                                    ? onLime
                                    : ink,
                              ),
                            ),
                            const SizedBox(height: 7),
                            SizedBox(
                              height: 5,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (final color in taskColors)
                                    Container(
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                '${weekdayName(selectedDate)}, ${monthName(selectedDate).substring(0, 3)} ${selectedDate.day}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Pill(
              text:
                  '${dayTasks.length} ${dayTasks.length == 1 ? 'block' : 'blocks'}',
              background: const Color(0xFFEAEAE6),
              foreground: muted,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (dayTasks.isEmpty)
          const EmptyListCard(
            icon: Icons.event_available_outlined,
            title: 'Open day',
            message: 'A little breathing room in your schedule.',
          )
        else
          ...dayTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ScheduleTaskCard(task: task, onTap: () => onOpen(task)),
            ),
          ),
      ],
    );
  }
}

class _ScheduleTaskCard extends StatelessWidget {
  const _ScheduleTaskCard({required this.task, required this.onTap});

  final TodoTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = task.completed
        ? (lime, onLime)
        : task.isFocus
        ? (butter, onButter)
        : projectColor(task.project);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              task.time,
              style: const TextStyle(
                fontSize: 12,
                color: muted,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
        Expanded(
          child: Material(
            color: colors.$1,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.$2),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${task.time} · ${task.duration} min · ${task.project}',
                      style: TextStyle(fontSize: 12, color: colors.$2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
