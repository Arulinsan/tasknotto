import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todolist/data/repositories/activity_repository.dart';
import 'package:todolist/data/repositories/project_repository.dart';
import 'package:todolist/data/repositories/tag_repository.dart';
import 'package:todolist/data/repositories/task_repository.dart';
import 'package:todolist/data/repositories/user_preferences_repository.dart';
import 'package:todolist/models/todo_task.dart';
import 'package:todolist/screens/flowtask_home.dart';
import 'package:todolist/state/task_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('first-run tour follows real controls and can be replayed', (
    tester,
  ) async {
    final preferencesRepository = UserPreferencesRepository();
    final router = GoRouter(
      initialLocation: '/today',
      routes: [
        ShellRoute(
          builder: (context, state, child) => FlowTaskHome(
            location: state.uri.path,
            preferencesRepository: preferencesRepository,
            taskStore: TaskStore(
              taskRepository: _EmptyTaskRepository(),
              projectRepository: _EmptyProjectRepository(),
              tagRepository: _EmptyTagRepository(),
              activityRepository: ActivityRepository(),
            ),
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/today',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/tasks',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/tasks/new',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Add a task'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Projects and priorities'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Project'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Complete a task'), findsOneWidget);
    expect(find.textContaining('When you add a task'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Navigation and settings'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text("You're all set!"), findsOneWidget);

    await tester.tap(find.text('Start organizing'));
    await tester.pumpAndSettle();
    expect(find.text('Start organizing'), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getBool('hasCompletedOnboarding'),
      isTrue,
    );

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tutorial'));
    await tester.pumpAndSettle();
    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool('hasCompletedOnboarding'),
      isFalse,
    );
  });
}

class _EmptyTaskRepository extends TaskRepository {
  @override
  Future<List<TodoTask>> getAll() async => const [];
}

class _EmptyProjectRepository extends ProjectRepository {
  @override
  Future<List<Map<String, Object?>>> getAll() async => const [];
}

class _EmptyTagRepository extends TagRepository {
  @override
  Future<List<String>> getAll() async => const [];
}
