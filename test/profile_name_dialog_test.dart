import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist/analytics/insight_calculator.dart';
import 'package:todolist/models/user_preferences.dart';
import 'package:todolist/screens/profile_page.dart';

void main() {
  testWidgets('Profile shows Insight analytics below profile details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            preferences: const UserPreferences(name: 'Arul'),
            onEditName: () {},
            tasks: const [],
            insightRange: InsightDateRange.last7Days,
            dailyTaskTarget: 5,
            onInsightRangeChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Arul'), findsOneWidget);
    expect(find.text('Insight'), findsOneWidget);
    expect(find.text('Productivity score'), findsOneWidget);
    expect(find.text('Completed tasks'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Project distribution'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Project distribution'), findsOneWidget);
  });

  testWidgets('name controller stays alive until edit dialog is removed', (
    tester,
  ) async {
    String? savedName;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                savedName = await showDialog<String>(
                  context: context,
                  builder: (_) =>
                      const EditProfileNameDialog(initialName: 'Arul'),
                );
              },
              child: const Text('Open profile editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open profile editor'));
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Arul Updated');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedName, 'Arul Updated');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile exposes the app tutorial in the top menu', (
    tester,
  ) async {
    var replayed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            preferences: const UserPreferences(name: 'Arul'),
            onEditName: () {},
            tasks: const [],
            insightRange: InsightDateRange.last7Days,
            dailyTaskTarget: 5,
            onInsightRangeChanged: (_) {},
            onReplayTutorial: () => replayed = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Profile options'));
    await tester.pumpAndSettle();
    expect(find.text('Tutorial'), findsOneWidget);

    await tester.tap(find.text('Tutorial'));
    await tester.pump();

    expect(replayed, isTrue);
  });
}
