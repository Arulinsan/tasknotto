import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/user_preferences_repository.dart';
import '../theme/flowtask_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({required this.repository, super.key});

  final UserPreferencesRepository repository;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _introController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();
  late final AnimationController _floatController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  String? _error;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _introController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    setState(() {
      _error = null;
      _navigated = false;
    });
    try {
      final preferencesFuture = widget.repository.load();
      await Future.wait<void>([
        preferencesFuture.then<void>((_) {}),
        Future<void>.delayed(const Duration(milliseconds: 650)),
      ]);
      final preferences = await preferencesFuture;
      if (!mounted || _navigated) return;
      _navigated = true;
      context.go(
        preferences.onboardingCompleted
            ? '/today'
            : preferences.onboardingStarted
            ? '/onboarding'
            : '/welcome',
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _resetAndRetry() async {
    try {
      await widget.repository.clear();
      if (mounted) await _initialize();
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not reset setup: $error');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 42),
            child: Column(
              children: [
                const Spacer(),
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _introController,
                    curve: Curves.easeOut,
                  ),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: .92, end: 1).animate(
                      CurvedAnimation(
                        parent: _introController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                          0,
                          -4 *
                              Curves.easeInOut.transform(
                                _floatController.value,
                              ),
                        ),
                        child: child,
                      ),
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A1E1F24),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 48,
                          color: lime,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FadeTransition(
                  opacity: _introController,
                  child: Column(
                    children: [
                      Text(
                        'Tasknotto',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Organize your day. Focus on what matters.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (_error == null)
                  const SizedBox(
                    width: 144,
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  )
                else ...[
                  Text(
                    'Could not load your setup.\n$_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: danger),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _initialize,
                        child: const Text('Try again'),
                      ),
                      TextButton(
                        onPressed: _resetAndRetry,
                        child: const Text('Reset setup'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
