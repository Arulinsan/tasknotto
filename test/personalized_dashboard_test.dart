import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist/models/todo_task.dart';
import 'package:todolist/screens/today_page.dart';

void main() {
  testWidgets('Today greets the saved user and personalizes the empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayPage(
            tasks: const <TodoTask>[],
            profileName: 'Arul',
            completedToday: 0,
            filter: 'All',
            onFilter: (_) {},
            onToggle: (_) {},
            onOpen: (_) {},
          ),
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data?.endsWith(', Arul') == true,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Nothing planned today, Arul.'), findsOneWidget);
  });
}
