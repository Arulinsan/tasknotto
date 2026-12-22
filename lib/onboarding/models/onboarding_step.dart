enum OnboardingTarget {
  dashboard,
  addTask,
  categoriesAndPriority,
  taskCompletion,
  profileNavigation,
}

class OnboardingStep {
  const OnboardingStep({
    required this.title,
    required this.description,
    required this.route,
    required this.target,
  });

  final String title;
  final String description;
  final String route;
  final OnboardingTarget target;

  static const steps = [
    OnboardingStep(
      title: 'Your dashboard',
      description: 'Welcome to your TodoList! This is your dashboard, where you can monitor your tasks and daily activities.',
      route: '/today',
      target: OnboardingTarget.dashboard,
    ),
    OnboardingStep(
      title: 'Add a task',
      description: 'Create a new task here. Add a title, description, deadline, and other important details.',
      route: '/today',
      target: OnboardingTarget.addTask,
    ),
    OnboardingStep(
      title: 'Projects and priorities',
      description: 'Organize your tasks using projects and priorities to make your daily activities easier to manage.',
      route: '/tasks/new',
      target: OnboardingTarget.categoriesAndPriority,
    ),
    OnboardingStep(
      title: 'Complete a task',
      description:
          'Mark your tasks as completed and keep track of your productivity.',
      route: '/tasks',
      target: OnboardingTarget.taskCompletion,
    ),
    OnboardingStep(
      title: 'Navigation and settings',
      description: 'Explore other sections of the application and customize your experience through settings.',
      route: '/tasks',
      target: OnboardingTarget.profileNavigation,
    ),
  ];
}
