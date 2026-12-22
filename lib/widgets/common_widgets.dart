import 'package:material_ui/material_ui.dart';

import '../theme/flowtask_colors.dart';

class EmptyListCard extends StatelessWidget {
  const EmptyListCard({
    required this.message,
    this.icon,
    this.title,
    this.action,
    super.key,
  });

  final String message;
  final IconData? icon;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(icon != null || title != null ? 24 : 16),
    decoration: BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: line.withValues(alpha: .8)),
    ),
    child: icon == null && title == null && action == null
        ? Text(message, style: const TextStyle(color: muted))
        : Column(
            children: [
              if (icon != null) ...[
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: paper,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 22, color: muted),
                ),
                const SizedBox(height: 12),
              ],
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 13, height: 1.4),
              ),
              if (action != null) ...[
                const SizedBox(height: 14),
                action!,
              ],
            ],
          ),
  );
}

class FilterRow extends StatelessWidget {
  const FilterRow({
    required this.options,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TaskFilterChip(
              label: option,
              selected: selected == option,
              onTap: () => onSelect(option),
            ),
          ),
      ],
    ),
  );
}

class TaskFilterChip extends StatelessWidget {
  const TaskFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 160),
    curve: Curves.easeOut,
    decoration: BoxDecoration(
      color: selected ? ink : card,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: selected ? ink : line.withValues(alpha: .85)),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : muted,
            ),
          ),
        ),
      ),
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.title,
    this.trailing,
    this.trailingColor = Colors.transparent,
    this.trailingTextColor = muted,
    super.key,
  });

  final String title;
  final String? trailing;
  final Color trailingColor;
  final Color trailingTextColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (trailing != null)
        Pill(
          text: trailing!,
          background: trailingColor,
          foreground: trailingTextColor,
        ),
    ],
  );
}

class Pill extends StatelessWidget {
  const Pill({
    required this.text,
    required this.background,
    required this.foreground,
    this.fontSize = 11,
    super.key,
  });

  final String text;
  final Color background;
  final Color foreground;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: foreground,
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    required this.completed,
    required this.onTap,
    this.foreground = ink,
    super.key,
  });

  final bool completed;
  final VoidCallback onTap;
  final Color foreground;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: completed ? 'Mark as incomplete' : 'Mark as complete',
    onPressed: onTap,
    visualDensity: VisualDensity.compact,
    constraints: const BoxConstraints.tightFor(width: 42, height: 42),
    icon: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        color: completed ? onLime : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: completed ? onLime : foreground.withValues(alpha: .45),
          width: 1.5,
        ),
      ),
      child: completed
          ? const Icon(Icons.check, size: 15, color: Colors.white)
          : null,
    ),
  );
}

class SoftButton extends StatelessWidget {
  const SoftButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: card,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: ink),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({required this.icon, required this.onTap, super.key});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: card,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, size: 21, color: muted),
      ),
    ),
  );
}

(Color, Color) projectColor(String project) {
  switch (project) {
    case 'App Dev':
      return (butter, onButter);
    case 'Work':
      return (lavender, onLavender);
    case 'Learning':
      return (lavender, onLavender);
    case 'Health':
      return (lime, onLime);
    case 'Personal':
      return (lime, onLime);
    default:
      return (const Color(0xFFF1F1EE), ink);
  }
}
