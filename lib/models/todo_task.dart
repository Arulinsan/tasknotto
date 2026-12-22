class TodoTask {
  TodoTask({
    this.id,
    required this.title,
    required this.project,
    required this.dueDate,
    required this.time,
    required this.duration,
    this.priority = 'Medium',
    this.completed = false,
    this.notes = '',
    this.projectId,
    this.status = 'todo',
    this.reminderMinutes,
    this.repeatType = 'none',
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.tags = const [],
  });

  int? id;
  String title;
  String project;
  DateTime dueDate;
  String time;
  int duration;
  String priority;
  bool completed;
  String notes;
  int? projectId;
  String status;
  int? reminderMinutes;
  String repeatType;
  DateTime? completedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<String> tags;

  bool get isToday => sameDay(dueDate, DateTime.now());
  bool get isFocus => isFocusAt(DateTime.now());

  bool isFocusAt(DateTime now) {
    if (completed) return false;
    if (priority.toLowerCase() == 'high') return true;
    if (!sameDay(dueDate, now)) return false;
    return !dueDateTime.isAfter(now.add(const Duration(hours: 1)));
  }

  /// Combines [dueDate] with [time] (HH:mm) into a local [DateTime].
  DateTime get dueDateTime {
    final (hour, minute) = parseTaskTime(time);
    return DateTime(dueDate.year, dueDate.month, dueDate.day, hour, minute);
  }

  bool isOverdueAt(DateTime now) => !completed && dueDateTime.isBefore(now);

  TodoTask copyWith({
    int? id,
    String? title,
    String? project,
    DateTime? dueDate,
    String? time,
    int? duration,
    String? priority,
    bool? completed,
    String? notes,
    int? projectId,
    String? status,
    int? reminderMinutes,
    String? repeatType,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
  }) {
    return TodoTask(
      id: id ?? this.id,
      title: title ?? this.title,
      project: project ?? this.project,
      dueDate: dueDate ?? this.dueDate,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      notes: notes ?? this.notes,
      projectId: projectId ?? this.projectId,
      status: status ?? this.status,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      repeatType: repeatType ?? this.repeatType,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }

  Map<String, Object?> toDatabaseMap({required int projectId}) => {
    'title': title,
    'description': notes,
    'project_id': projectId,
    'priority': priority.toLowerCase(),
    'status': status,
    'due_date': dateKey(dueDate),
    'start_time': time,
    'duration_minutes': duration,
    'reminder_minutes': reminderMinutes,
    'repeat_type': repeatType,
    'completed_at': completedAt?.toUtc().toIso8601String(),
  };
}

DateTime get sampleToday {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

bool sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

DateTime? nextRepeatDate(DateTime date, String repeatType) =>
    switch (repeatType) {
      'daily' => date.add(const Duration(days: 1)),
      'weekly' => date.add(const Duration(days: 7)),
      'monthly' => _nextMonth(date),
      _ => null,
    };

DateTime _nextMonth(DateTime date) {
  final firstOfNextMonth = DateTime(date.year, date.month + 1);
  final lastDay = DateTime(
    firstOfNextMonth.year,
    firstOfNextMonth.month + 1,
    0,
  ).day;
  return DateTime(
    firstOfNextMonth.year,
    firstOfNextMonth.month,
    date.day.clamp(1, lastDay),
  );
}

String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime dateFromKey(String value) {
  final parts = value.split('-');
  if (parts.length != 3) return DateTime.now();
  return DateTime(
    int.tryParse(parts[0]) ?? 1970,
    int.tryParse(parts[1]) ?? 1,
    int.tryParse(parts[2]) ?? 1,
  );
}

String monthName(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return months[date.month - 1];
}

String weekdayName(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return weekdays[date.weekday - 1];
}

String shortWeekday(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return weekdays[date.weekday - 1];
}

/// Parses an `HH:mm` string into clamped `(hour, minute)` values.
(int, int) parseTaskTime(
  String value, {
  int fallbackHour = 9,
  int fallbackMinute = 0,
}) {
  final parts = value.split(':');
  final hour = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? fallbackHour;
  final minute = parts.length > 1
      ? int.tryParse(parts[1]) ?? fallbackMinute
      : fallbackMinute;
  return (hour.clamp(0, 23), minute.clamp(0, 59));
}
