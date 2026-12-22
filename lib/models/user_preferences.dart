class UserPreferences {
  const UserPreferences({
    this.name = '',
    this.avatar = 'initial',
    this.activities = const ['Work', 'Personal Projects'],
    this.dailyTaskTarget = 5,
    this.taskRemindersEnabled = false,
    this.dailyDigestEnabled = false,
    this.deadlineAlertsEnabled = false,
    this.onboardingCompleted = false,
    this.onboardingStarted = false,
    this.onboardingStep = 0,
  });

  static const defaultActivities = ['Work', 'Personal Projects'];
  static const availableActivities = [
    'Work',
    'Study',
    'Personal Projects',
    'Programming',
    'Business',
    'Daily Life',
    'Other',
  ];
  static const availableAvatars = [
    'initial',
    'lavender',
    'butter',
    'lime',
    'photo',
  ];
  final String name;
  final String avatar;
  final List<String> activities;
  final int dailyTaskTarget;
  final bool taskRemindersEnabled;
  final bool dailyDigestEnabled;
  final bool deadlineAlertsEnabled;
  final bool onboardingCompleted;
  final bool onboardingStarted;
  final int onboardingStep;

  UserPreferences copyWith({
    String? name,
    String? avatar,
    List<String>? activities,
    int? dailyTaskTarget,
    bool? taskRemindersEnabled,
    bool? dailyDigestEnabled,
    bool? deadlineAlertsEnabled,
    bool? onboardingCompleted,
    bool? onboardingStarted,
    int? onboardingStep,
  }) {
    return UserPreferences(
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      activities: activities ?? this.activities,
      dailyTaskTarget: dailyTaskTarget ?? this.dailyTaskTarget,
      taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
      dailyDigestEnabled: dailyDigestEnabled ?? this.dailyDigestEnabled,
      deadlineAlertsEnabled:
          deadlineAlertsEnabled ?? this.deadlineAlertsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      onboardingStarted: onboardingStarted ?? this.onboardingStarted,
      onboardingStep: onboardingStep ?? this.onboardingStep,
    );
  }

  Map<String, Object> toJson() => {
    'name': name.trim(),
    'avatar': avatar,
    'activities': activities,
    'dailyTaskTarget': dailyTaskTarget,
    'taskRemindersEnabled': taskRemindersEnabled,
    'dailyDigestEnabled': dailyDigestEnabled,
    'deadlineAlertsEnabled': deadlineAlertsEnabled,
    'onboardingCompleted': onboardingCompleted,
    'onboardingStarted': onboardingStarted,
    'onboardingStep': onboardingStep,
  };

  factory UserPreferences.fromJson(Map<Object?, Object?> json) {
    final storedActivities = json['activities'];
    final activities = storedActivities is List
        ? storedActivities
              .whereType<String>()
              .where(availableActivities.contains)
              .toSet()
              .toList()
        : defaultActivities;
    final storedAvatar = json['avatar'];
    final storedTarget = json['dailyTaskTarget'];
    final storedStep = json['onboardingStep'];

    return UserPreferences(
      name: json['name'] is String ? (json['name']! as String).trim() : '',
      avatar: storedAvatar is String && availableAvatars.contains(storedAvatar)
          ? storedAvatar
          : 'initial',
      activities: activities,
      dailyTaskTarget: storedTarget is int && storedTarget >= 1
          ? storedTarget.clamp(1, 50)
          : 5,
      taskRemindersEnabled: json['taskRemindersEnabled'] is bool
          ? json['taskRemindersEnabled']! as bool
          : false,
      dailyDigestEnabled: json['dailyDigestEnabled'] is bool
          ? json['dailyDigestEnabled']! as bool
          : false,
      deadlineAlertsEnabled: json['deadlineAlertsEnabled'] is bool
          ? json['deadlineAlertsEnabled']! as bool
          : false,
      onboardingCompleted: json['onboardingCompleted'] is bool
          ? json['onboardingCompleted']! as bool
          : false,
      onboardingStarted: json['onboardingStarted'] is bool
          ? json['onboardingStarted']! as bool
          : false,
      onboardingStep: storedStep is int ? storedStep.clamp(0, 4) : 0,
    );
  }
}
