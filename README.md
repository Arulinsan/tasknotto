# FlowTask

A calm, personal to-do app built with Flutter and inspired by the FlowTask design system.

The app includes Today, Tasks, Calendar, Progress, Insight, and Profile tabs, plus task
creation, editing, completion, filtering, search, and rescheduling. GoRouter handles tab and task navigation;
the Tasks view groups items into Today, Upcoming, and Completed sections. Repeating tasks
can be scheduled daily, weekly, or monthly. Upcoming tasks can be collapsed, while the
calendar supports week-by-week swiping and uses project colors to mark scheduled dates.
First-time users see a splash screen and guided onboarding; their profile and preferences
are saved locally so returning users open Today directly.

Insight uses task completion timestamps, due dates, durations, and project names from the
local task store. Its score is 70% completion rate plus 30% daily-goal progress; focus time
adds durations for tasks completed in the selected range. Weekly charts compare Monday
through Sunday with the previous week. Period totals combine tasks completed during the
period with open tasks due during it; each task is counted once. The current task workflow
supports `todo` and `completed` statuses; Insight also recognizes `in_progress` if present
in stored data.

Run the app with:

```sh
flutter run
```
