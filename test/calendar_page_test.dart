import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todolist/models/todo_task.dart';
import 'package:todolist/screens/calendar_page.dart';
import 'package:todolist/widgets/common_widgets.dart';

void main() {
  testWidgets('swiping the week updates the month and task markers', (
    tester,
  ) async {
    var selectedDate = DateTime(2026, 12, 28);
    final task = TodoTask(
      title: 'New year task',
      project: 'Work',
      dueDate: DateTime(2027, 1, 1),
      time: '09:00',
      duration: 30,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: CalendarPage(
              tasks: [task],
              selectedDate: selectedDate,
              onSelectDate: (date) => setState(() => selectedDate = date),
              onOpen: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('December 2026'), findsOneWidget);
    final marker = find.byWidgetPredicate((widget) {
      if (widget is! Container || widget.decoration is! BoxDecoration) {
        return false;
      }
      final decoration = widget.decoration! as BoxDecoration;
      return decoration.shape == BoxShape.circle &&
          decoration.color == projectColor(task.project).$1;
    });
    expect(marker, findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('calendar-week-strip')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2027, 1, 4));
    expect(find.text('January 2027'), findsOneWidget);
  });
}
