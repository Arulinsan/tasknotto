import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../analytics/insight_calculator.dart';
import '../core/notifications/notification_service.dart';
import '../data/repositories/user_preferences_repository.dart';
import '../models/todo_task.dart';
import '../models/user_preferences.dart';
import '../onboarding/controllers/onboarding_controller.dart';
import '../onboarding/models/onboarding_step.dart';
import '../onboarding/services/onboarding_storage.dart';
import '../onboarding/widgets/spotlight_overlay.dart';
import '../state/task_store.dart';
import '../screens/add_task_page.dart';
import '../screens/calendar_page.dart';
import '../screens/progress_page.dart';
import '../screens/task_detail_page.dart';
import '../screens/tasks_page.dart';
import '../screens/today_page.dart';
import '../screens/profile_page.dart';
import '../theme/flowtask_colors.dart';

class FlowTaskHome extends StatefulWidget {
  const FlowTaskHome({
    required this.location,
    required this.preferencesRepository,
    required this.child,
    this.taskStore,
    super.key,
  });

  final String location;
  final Widget child;
  final UserPreferencesRepository preferencesRepository;
  final TaskStore? taskStore;

  @override
  State<FlowTaskHome> createState() => _FlowTaskHomeState();
}

class _FlowTaskHomeState extends State<FlowTaskHome> {
  late final TaskStore _store = widget.taskStore ?? TaskStore();
  final OnboardingController _onboarding = OnboardingController(
    storage: OnboardingStorage(),
  );
  final GlobalKey _dashboardTargetKey = GlobalKey();
  final GlobalKey _addTaskTargetKey = GlobalKey();
  final GlobalKey _categoriesAndPriorityTargetKey = GlobalKey();
  final GlobalKey _taskCompletionTargetKey = GlobalKey();
  final GlobalKey _profileNavigationTargetKey = GlobalKey();
  String? _taskFilter;
  String _todayFilter = 'All';
  bool _groupByProject = false;
  DateTime _selectedDate = sampleToday;
  InsightDateRange _insightRange = InsightDateRange.last7Days;
  UserPreferences _preferences = const UserPreferences();
  bool _preferencesLoaded = false;
  String? _preferencesError;
  bool _initialOnboardingCheckScheduled = false;

  List<TodoTask> get _tasks => _store.tasks;
  String get _route {
    if (widget.location == '/tasks/new') return 'new';
    if (widget.location.endsWith('/edit')) return 'edit';
    if (widget.location.startsWith('/tasks/')) return 'detail';
    return switch (widget.location) {
      '/tasks' => 'tasks',
      '/calendar' => 'calendar',
      '/progress' => 'progress',
      '/profile' => 'profile',
      _ => 'today',
    };
  }

  int? get _taskId {
    if (_route != 'detail' && _route != 'edit') return null;
    final pathSegments = widget.location.split('/');
    return pathSegments.length > 2 ? int.tryParse(pathSegments[2]) : null;
  }

  int get _completedToday =>
      _tasks.where((task) => task.isToday && task.completed).length;

  @override
  void initState() {
    super.initState();
    _store.addListener(_storeChanged);
    _onboarding.addListener(_onboardingChanged);
    _store.initialize();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await widget.preferencesRepository.load();
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _preferencesLoaded = true;
        _preferencesError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _preferencesError = error.toString();
        _preferencesLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _store.removeListener(_storeChanged);
    _onboarding.removeListener(_onboardingChanged);
    _onboarding.dispose();
    _store.dispose();
    super.dispose();
  }

  void _storeChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _onboardingChanged() {
    if (!mounted) return;
    setState(() {});
    if (!_onboarding.isVisible || _onboarding.isFinalMessage) return;
    final destination = _onboarding.currentStep.route;
    if (widget.location == destination) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.location != destination) context.go(destination);
    });
  }

  void _scheduleInitialOnboardingCheck() {
    if (_initialOnboardingCheckScheduled) return;
    _initialOnboardingCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await _onboarding.startIfNeeded();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start app tutorial: $error')),
        );
      }
    });
  }

  Future<void> _replayTutorial() async {
    try {
      _taskFilter = null;
      _todayFilter = 'All';
      await _onboarding.replay();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not restart app tutorial: $error')),
      );
    }
  }

  Future<void> _skipTutorial() async {
    try {
      await _onboarding.skip();
      if (mounted) context.go('/today');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save tutorial progress: $error')),
      );
    }
  }

  Future<void> _advanceTutorial() async {
    if (_onboarding.isFinalMessage) {
      await _onboarding.complete();
      if (mounted) context.go('/today');
    } else {
      _onboarding.next();
    }
  }

  Future<void> _showNameDialog() async {
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (_) => EditProfileNameDialog(initialName: _preferences.name),
    );
    if (name == null || name.isEmpty) return;
    final updated = _preferences.copyWith(name: name);
    try {
      await widget.preferencesRepository.saveProfile(updated);
      if (!mounted) return;
      setState(() => _preferences = updated);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile: $error')),
      );
    }
  }

  void _openTask(TodoTask task) {
    if (task.id != null) context.push('/tasks/${task.id}');
  }

  void _showAddTask() {
    context.push('/tasks/new');
  }

  void _openTab(int index) {
    const paths = ['/today', '/tasks', '/calendar', '/progress', '/profile'];
    context.go(paths[index]);
  }

  Future<void> _savePreference(UserPreferences updated, String message) async {
    try {
      await widget.preferencesRepository.saveProfile(updated);
      if (!mounted) return;
      setState(() => _preferences = updated);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update preferences: $error')),
      );
    }
  }

  Future<void> _toggleReminders(bool enabled) async {
    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notification permission is disabled in device settings.',
            ),
          ),
        );
      }
    }
    await _savePreference(
      _preferences.copyWith(taskRemindersEnabled: enabled),
      enabled ? 'Task reminders enabled' : 'Task reminders turned off',
    );
    await _store.resyncReminders(enabled: enabled);
  }

  Future<void> _sendTestNotification() async {
    try {
      final granted = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please allow notifications in device settings to receive alerts.',
            ),
          ),
        );
        return;
      }
      await NotificationService.instance.showTestNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Test notification sent')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send notification: $error')),
      );
    }
  }

  Future<void> _saveTask(TodoTask task) async {
    final taskId = _taskId;
    final isEdit = _route == 'edit';
    try {
      if (!isEdit) {
        await _store.create(task);
      } else {
        if (taskId == null) throw StateError('Cannot edit task without an id');
        await _store.update(task.copyWith(id: taskId));
      }
      if (!mounted) return;
      if (GoRouter.of(context).canPop()) {
        context.pop();
      } else {
        context.go(isEdit ? '/tasks/$taskId' : '/today');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEdit ? 'Task updated' : 'Task saved')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save task: $error')));
    }
  }

  void _backToTabs() {
    if (GoRouter.of(context).canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  Future<void> _toggleTask(TodoTask task) async {
    try {
      final updated = await _store.toggle(task);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(updated.completed ? 'Task completed' : 'Task reopened'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              _store.toggle(updated).catchError((Object error) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not undo action: $error')),
                  );
                }
                return updated;
              });
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update task: $error')));
    }
  }

  Future<void> _deleteTask(TodoTask task) async {
    try {
      await _store.delete(task);
      if (!mounted) return;
      context.go('/tasks');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Deleted "${task.title}"')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete task: $error')));
    }
  }

  Future<void> _rescheduleTask(
    TodoTask task,
    DateTime date,
    String time,
  ) async {
    try {
      await _store.reschedule(task, date, time);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Task rescheduled')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reschedule task: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final isOverlay = route == 'new' || route == 'detail' || route == 'edit';
    final taskId = _taskId;
    final selectedTask = taskId == null
        ? null
        : _store.tasks.where((task) => task.id == taskId).firstOrNull;
    final router = GoRouter.of(context);
    if (_store.loading || !_preferencesLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_store.error != null && _store.tasks.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 36, color: danger),
                const SizedBox(height: 12),
                Text(
                  'Could not load your tasks',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  _store.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _store.initialize,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_preferencesError != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Could not load your profile: $_preferencesError'),
              TextButton(
                onPressed: _loadPreferences,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    if ((route == 'detail' || route == 'edit') && selectedTask == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: _backToTabs,
            child: const Text('Task not found. Return to tasks'),
          ),
        ),
      );
    }
    if (!isOverlay && !_onboarding.isVisible) {
      _scheduleInitialOnboardingCheck();
    }
    final selectedTab = switch (route) {
      'tasks' => 1,
      'calendar' => 2,
      'progress' => 3,
      'profile' => 4,
      _ => 0,
    };
    final tutorialVisible = _onboarding.isVisible;
    return Stack(
      fit: StackFit.expand,
      children: [
        PopScope(
          canPop: tutorialVisible
              ? false
              : isOverlay
              ? router.canPop()
              : route == 'today',
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (tutorialVisible) {
              _skipTutorial();
            } else if (isOverlay) {
              context.go('/tasks');
            } else {
              context.go('/today');
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                Offstage(offstage: true, child: widget.child),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: constraints.maxWidth > 520
                            ? 520
                            : constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: switch (route) {
                          'new' || 'edit' => AddTaskPage(
                            initialTask: route == 'edit' ? selectedTask : null,
                            projects: _store.projects,
                            availableTags: _store.tags,
                            categoriesAndPriorityTargetKey:
                                _categoriesAndPriorityTargetKey,
                            autofocusTitle:
                                !_onboarding.isVisible ||
                                _onboarding.currentStep.target !=
                                    OnboardingTarget.categoriesAndPriority,
                            onCancel: _backToTabs,
                            onSave: _saveTask,
                          ),
                          'detail' => TaskDetailPage(
                            task: selectedTask!,
                            onBack: _backToTabs,
                            onToggle: () => _toggleTask(selectedTask),
                            onEdit: () =>
                                context.push('/tasks/${selectedTask.id}/edit'),
                            onTaskChanged: () => setState(() {}),
                            onDelete: () => _deleteTask(selectedTask),
                            onReschedule: (date, time) =>
                                _rescheduleTask(selectedTask, date, time),
                            activityLoader: _store.activities,
                          ),
                          _ => _buildTabPage(route),
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: isOverlay
                ? null
                : FloatingActionButton(
                    key: _addTaskTargetKey,
                    tooltip: 'Add task',
                    onPressed: _showAddTask,
                    backgroundColor: ink,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: const CircleBorder(),
                    child: const Icon(Icons.add, size: 26),
                  ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            bottomNavigationBar: isOverlay
                ? null
                : _buildNavigation(selectedTab),
          ),
        ),
        if (tutorialVisible)
          SpotlightOverlay(
            targetKey: _tutorialTargetKey,
            targetIdentity: widget.location,
            title: _tutorialTitle,
            description: _tutorialDescription,
            progressStep: _onboarding.progressStep,
            progressTotal: OnboardingStep.steps.length,
            isFinalMessage: _onboarding.isFinalMessage,
            canGoBack: _onboarding.canGoBack,
            onNext: _advanceTutorial,
            onBack: () async => _onboarding.back(),
            onSkip: _skipTutorial,
          ),
      ],
    );
  }

  GlobalKey? get _tutorialTargetKey {
    if (_onboarding.isFinalMessage) return null;
    return switch (_onboarding.currentStep.target) {
      OnboardingTarget.dashboard => _dashboardTargetKey,
      OnboardingTarget.addTask => _addTaskTargetKey,
      OnboardingTarget.categoriesAndPriority => _categoriesAndPriorityTargetKey,
      OnboardingTarget.taskCompletion => _taskCompletionTargetKey,
      OnboardingTarget.profileNavigation => _profileNavigationTargetKey,
    };
  }

  String get _tutorialTitle => _onboarding.isFinalMessage
      ? "You're all set!"
      : _onboarding.currentStep.title;

  String get _tutorialDescription {
    if (_onboarding.isFinalMessage) {
      return "You're all set! Start organizing your day and getting things done.";
    }
    if (_onboarding.currentStep.target == OnboardingTarget.taskCompletion &&
        _tasks.isEmpty) {
      return 'When you add a task, tap its checkbox to mark it complete and keep track of your productivity.';
    }
    if (_onboarding.currentStep.target == OnboardingTarget.taskCompletion &&
        !_tasks.any((task) => !task.completed)) {
      return 'Tap a task checkbox to reopen a completed task. For unfinished tasks, the same control marks them complete and tracks your productivity.';
    }
    return _onboarding.currentStep.description;
  }

  Widget _buildTabPage(String route) {
    switch (route) {
      case 'tasks':
        return TasksPage(
          tasks: _tasks,
          filter: _taskFilter,
          groupByProject: _groupByProject,
          onFilter: (filter) => setState(() => _taskFilter = filter),
          onGroup: () => setState(() => _groupByProject = !_groupByProject),
          onToggle: _toggleTask,
          onOpen: _openTask,
          completionTargetKey: _taskCompletionTargetKey,
        );
      case 'calendar':
        return CalendarPage(
          tasks: _tasks,
          selectedDate: _selectedDate,
          onSelectDate: (date) => setState(() => _selectedDate = date),
          onOpen: _openTask,
        );
      case 'progress':
        return ProgressPage(tasks: _tasks);
      case 'profile':
        return ProfilePage(
          preferences: _preferences,
          onEditName: _showNameDialog,
          tasks: _tasks,
          insightRange: _insightRange,
          dailyTaskTarget: _preferences.dailyTaskTarget,
          onInsightRangeChanged: (range) =>
              setState(() => _insightRange = range),
          onUpdateDailyGoal: (target) => _savePreference(
            _preferences.copyWith(dailyTaskTarget: target),
            'Daily goal updated to $target tasks',
          ),
          onToggleReminders: _toggleReminders,
          onTestNotification: _sendTestNotification,
          onReplayTutorial: _replayTutorial,
        );
      default:
        return TodayPage(
          tasks: _tasks,
          profileName: _preferences.name,
          completedToday: _completedToday,
          filter: _todayFilter,
          onFilter: (filter) => setState(() => _todayFilter = filter),
          onToggle: _toggleTask,
          onOpen: _openTask,
          progressTargetKey: _dashboardTargetKey,
        );
    }
  }

  Widget _buildNavigation(int selectedTab) {
    const tabs = [
      (label: 'Today', icon: Icons.wb_sunny_outlined),
      (label: 'Tasks', icon: Icons.check_circle_outline),
      (label: 'Calendar', icon: Icons.calendar_month_outlined),
      (label: 'Progress', icon: Icons.stacked_bar_chart_outlined),
      (label: 'Profile', icon: Icons.person_outline),
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Align(
        alignment: Alignment.center,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A1E1F24),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: List.generate(tabs.length, (index) {
                final selected = selectedTab == index;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      color: selected ? lime : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                      child: InkWell(
                        key: index == 4 ? _profileNavigationTargetKey : null,
                        borderRadius: BorderRadius.circular(26),
                        onTap: () => _openTab(index),
                        child: SizedBox(
                          height: 54,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                tabs[index].icon,
                                size: 20,
                                color: selected ? onLime : muted,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tabs[index].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected ? onLime : muted,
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
        ),
      ),
    );
  }
}
