import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/user_preferences_repository.dart';
import '../theme/flowtask_colors.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({required this.repository, super.key});

  final UserPreferencesRepository repository;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _busy = false;
  String? _error;

  Future<void> _startOnboarding() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final preferences = await widget.repository.load();
      await widget.repository.saveDraft(
        preferences.copyWith(onboardingStep: 0),
      );
      if (mounted) context.push('/onboarding');
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not save your setup: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check, size: 18, color: ink),
                          SizedBox(width: 6),
                          Text(
                            'Tasknotto',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Personal daily planner',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
                const Spacer(),
                _TaskPreview(),
                const SizedBox(height: 28),
                Text(
                  'Make every day count.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Your tasks, goals, and productivity. All in one place.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: danger),
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _startOnboarding,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(_busy ? 'Saving...' : 'Get Started'),
                    style: FilledButton.styleFrom(
                      backgroundColor: ink,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _TaskPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F1EE),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      children: [
        _PreviewCard(
          icon: Icons.check_circle,
          title: 'Morning focus block',
          detail: '09:00 · 45m',
          trailing: 'Done',
          color: lime,
        ),
        const SizedBox(height: 12),
        _PreviewCard(
          icon: Icons.bolt,
          title: 'Plan weekly priorities',
          detail: 'Focus',
          trailing: '→',
          color: butter,
        ),
        const SizedBox(height: 12),
        _PreviewCard(
          icon: Icons.calendar_today,
          title: 'Evening review',
          detail: '18:00',
          trailing: '',
          color: lavender,
        ),
      ],
    ),
  );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.trailing,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String trailing;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, size: 21, color: ink),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                detail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (trailing.isNotEmpty)
          Text(
            trailing,
            style: const TextStyle(fontWeight: FontWeight.w600, color: ink),
          ),
      ],
    ),
  );
}
