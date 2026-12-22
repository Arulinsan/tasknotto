import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todolist/models/todo_task.dart';
import 'package:todolist/screens/tasks_page.dart';
import 'package:todolist/widgets/common_widgets.dart';

void main() {
  testWidgets('project grouping uses a compact single project heading', (
    tester,
  ) async {
    final task = TodoTask(
      title: 'Grouped task',
      project: 'Work',
      dueDate: sampleToday,
      time: '09:00',
      duration: 30,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TasksPage(
            tasks: [task],
            filter: null,
            groupByProject: true,
            onFilter: (_) {},
            onGroup: () {},
            onToggle: (_) {},
            onOpen: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Grouped task'), findsOneWidget);
  });

  testWidgets('All sections are shown and category chip filters to one', (
    tester,
  ) async {
    final today = sampleToday;
    final tasks = [
      TodoTask(
        title: 'Today task',
        project: 'Work',
        dueDate: today,
        time: '09:00',
        duration: 30,
      ),
      TodoTask(
        title: 'Upcoming task',
        project: 'Work',
        dueDate: today.add(const Duration(days: 1)),
        time: '09:00',
        duration: 30,
        repeatType: 'daily',
      ),
      TodoTask(
        title: 'Completed task',
        project: 'Work',
        dueDate: today,
        time: '09:00',
        duration: 30,
        completed: true,
      ),
    ];
    String? filter;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: TasksPage(
              tasks: tasks,
              filter: filter,
              groupByProject: false,
              onFilter: (value) => setState(() => filter = value),
              onGroup: () {},
              onToggle: (_) {},
              onOpen: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Today task'), findsOneWidget);
    expect(find.text('Upcoming task'), findsNothing);
    expect(find.text('Completed task'), findsNothing);

    await tester.tap(find.text('Upcoming').last);
    await tester.pumpAndSettle();
    expect(find.text('Upcoming task'), findsOneWidget);
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    await tester.tap(find.text('Upcoming').last);
    await tester.pumpAndSettle();
    expect(find.text('Upcoming task'), findsNothing);

    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.text('Completed task'), findsOneWidget);
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.text('Completed task'), findsNothing);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is TaskFilterChip && widget.label == 'Today',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today task'), findsOneWidget);
    expect(find.text('Upcoming task'), findsNothing);
    expect(find.text('Completed task'), findsNothing);
  });
}
