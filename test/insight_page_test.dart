import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist/analytics/insight_calculator.dart';
import 'package:todolist/screens/insight_page.dart';

void main() {
  testWidgets('shows all Insight sections with safe empty-data values', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InsightPage(
            tasks: const [],
            range: InsightDateRange.last7Days,
            dailyTaskTarget: 5,
            onRangeChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Insight'), findsOneWidget);
    expect(find.text('Productivity score'), findsOneWidget);
    expect(find.text('Completed tasks'), findsOneWidget);
    expect(find.text('Productivity trend'), findsOneWidget);
    expect(find.text('Task completion'), findsOneWidget);
    expect(find.text('0 total'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Productivity by day'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Productivity by day'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Project distribution'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Project distribution'), findsOneWidget);
    expect(find.text('No completed tasks in this date range.'), findsOneWidget);
  });

  testWidgets('date-range filter updates the selected period', (tester) async {
    var range = InsightDateRange.last7Days;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: InsightPage(
              tasks: const [],
              range: range,
              dailyTaskTarget: 5,
              onRangeChanged: (value) => setState(() => range = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('insight-date-range')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last 30 days').last);
    await tester.pumpAndSettle();

    expect(range, InsightDateRange.last30Days);
  });
}
