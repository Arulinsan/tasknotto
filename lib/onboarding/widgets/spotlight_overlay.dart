import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/flowtask_colors.dart';

class SpotlightOverlay extends StatefulWidget {
  const SpotlightOverlay({
    required this.targetKey,
    required this.targetIdentity,
    required this.title,
    required this.description,
    required this.progressStep,
    required this.progressTotal,
    required this.isFinalMessage,
    required this.canGoBack,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
    super.key,
  });

  final GlobalKey? targetKey;
  final String targetIdentity;
  final String title;
  final String description;
  final int progressStep;
  final int progressTotal;
  final bool isFinalMessage;
  final bool canGoBack;
  final Future<void> Function() onNext;
  final Future<void> Function() onBack;
  final Future<void> Function() onSkip;

  @override
  State<SpotlightOverlay> createState() => _SpotlightOverlayState();
}

class _SpotlightOverlayState extends State<SpotlightOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  )..value = 1;

  Rect? _previousRect;
  Rect? _targetRect;
  bool _actionInProgress = false;
  String? _actionError;
  int _refreshGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleTargetRefresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleTargetRefresh();
  }

  @override
  void didUpdateWidget(covariant SpotlightOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetKey != widget.targetKey ||
        oldWidget.targetIdentity != widget.targetIdentity ||
        oldWidget.isFinalMessage != widget.isFinalMessage) {
      _scheduleTargetRefresh();
    }
  }

  @override
  void didChangeMetrics() => _scheduleTargetRefresh();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _transition.dispose();
    super.dispose();
  }

  void _scheduleTargetRefresh() {
    final generation = ++_refreshGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshTarget(generation);
    });
  }

  Future<void> _refreshTarget(int generation) async {
    if (generation != _refreshGeneration) return;
    if (widget.isFinalMessage) {
      if (_targetRect != null) {
        setState(() {
          _previousRect = _targetRect;
          _targetRect = null;
        });
        _transition.forward(from: 0);
      }
      return;
    }

    final targetContext = widget.targetKey?.currentContext;
    final overlayObject = context.findRenderObject();
    if (targetContext == null || overlayObject is! RenderBox) {
      _clearTarget();
      return;
    }

    final targetObject = targetContext.findRenderObject();
    if (targetObject is! RenderBox ||
        !targetObject.attached ||
        !targetObject.hasSize ||
        !overlayObject.hasSize) {
      _clearTarget();
      return;
    }

    final initialRect = _targetRectFor(targetObject, overlayObject);
    final screenRect = Offset.zero & overlayObject.size;
    if (!screenRect.contains(initialRect.center)) {
      await Scrollable.ensureVisible(
        targetContext,
        alignment: .5,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
      );
    }
    if (!mounted ||
        !targetContext.mounted ||
        generation != _refreshGeneration) {
      return;
    }

    final refreshedTargetObject = targetContext.findRenderObject();
    if (refreshedTargetObject is! RenderBox ||
        !refreshedTargetObject.attached ||
        !refreshedTargetObject.hasSize ||
        !overlayObject.hasSize) {
      _clearTarget();
      return;
    }

    final visibleRect = _targetRectFor(
      refreshedTargetObject,
      overlayObject,
    ).intersect(Offset.zero & overlayObject.size);
    if (visibleRect.isEmpty) {
      _clearTarget();
      return;
    }

    if (visibleRect != _targetRect) {
      setState(() {
        _previousRect = _targetRect ?? visibleRect;
        _targetRect = visibleRect;
      });
      _transition.forward(from: 0);
    }
  }

  Rect _targetRectFor(RenderBox target, RenderBox overlay) {
    final topLeft = overlay.globalToLocal(target.localToGlobal(Offset.zero));
    final bottomRight = overlay.globalToLocal(
      target.localToGlobal(target.size.bottomRight(Offset.zero)),
    );
    return Rect.fromPoints(topLeft, bottomRight);
  }

  void _clearTarget() {
    if (_targetRect == null) return;
    setState(() {
      _previousRect = _targetRect;
      _targetRect = null;
    });
    _transition.forward(from: 0);
  }

  Future<void> _runAction(Future<void> Function() action) async {
    if (_actionInProgress) return;
    setState(() {
      _actionInProgress = true;
      _actionError = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _actionInProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return AnimatedBuilder(
            animation: _transition,
            builder: (context, _) {
              final targetRect = _animatedRect;
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SpotlightPainter(
                        targetRect: targetRect,
                        opacity: _transition.value,
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: ModalBarrier(
                      color: Colors.transparent,
                      dismissible: false,
                    ),
                  ),
                  if (targetRect == null && !widget.isFinalMessage)
                    _WaitingTooltip(
                      size: size,
                      progressStep: widget.progressStep,
                      progressTotal: widget.progressTotal,
                      canGoBack: widget.canGoBack,
                      onSkip: _actionInProgress
                          ? null
                          : () => _runAction(widget.onSkip),
                      onBack: _actionInProgress
                          ? null
                          : () => _runAction(widget.onBack),
                    )
                  else
                    Positioned.fill(
                      child: CustomSingleChildLayout(
                        delegate: _TooltipPositionDelegate(
                          size: size,
                          targetRect: targetRect,
                          isFinalMessage: widget.isFinalMessage,
                        ),
                        child: _OnboardingTooltip(
                          title: widget.title,
                          description: widget.description,
                          progressStep: widget.progressStep,
                          progressTotal: widget.progressTotal,
                          isFinalMessage: widget.isFinalMessage,
                          canGoBack: widget.canGoBack,
                          isBusy: _actionInProgress,
                          error: _actionError,
                          onNext: () => _runAction(widget.onNext),
                          onBack: () => _runAction(widget.onBack),
                          onSkip: () => _runAction(widget.onSkip),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Rect? get _animatedRect {
    final end = _targetRect;
    if (end == null) return null;
    final start = _previousRect ?? end;
    return Rect.lerp(start, end, Curves.easeInOut.transform(_transition.value));
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({required this.targetRect, required this.opacity});

  final Rect? targetRect;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final hole = targetRect?.inflate(8).intersect(bounds);
    final dim = Path()..addRect(bounds);
    if (hole != null && !hole.isEmpty) {
      final cutout = Path()
        ..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(18)));
      final dimmedArea = Path.combine(PathOperation.difference, dim, cutout);
      canvas.drawPath(
        dimmedArea,
        Paint()..color = Colors.black.withValues(alpha: .76 * opacity),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(hole, const Radius.circular(18)),
        Paint()
          ..color = lime.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    } else {
      canvas.drawPath(
        dim,
        Paint()..color = Colors.black.withValues(alpha: .76 * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.targetRect != targetRect || oldDelegate.opacity != opacity;
}

class _TooltipPositionDelegate extends SingleChildLayoutDelegate {
  const _TooltipPositionDelegate({
    required this.size,
    required this.targetRect,
    required this.isFinalMessage,
  });

  final Size size;
  final Rect? targetRect;
  final bool isFinalMessage;

  static const _margin = 16.0;
  static const _gap = 14.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: math.min(360, size.width - _margin * 2),
      maxHeight: size.height - _margin * 2,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    if (isFinalMessage || targetRect == null) {
      return Offset(
        (size.width - childSize.width) / 2,
        (size.height - childSize.height) / 2,
      );
    }

    final below = size.height - targetRect!.bottom - _gap - _margin;
    final above = targetRect!.top - _gap - _margin;
    final placeBelow = below >= childSize.height || below >= above;
    final preferredTop = placeBelow
        ? targetRect!.bottom + _gap
        : targetRect!.top - childSize.height - _gap;
    final top = preferredTop
        .clamp(
          _margin,
          math.max(_margin, size.height - childSize.height - _margin),
        )
        .toDouble();
    final left = (targetRect!.center.dx - childSize.width / 2)
        .clamp(
          _margin,
          math.max(_margin, size.width - childSize.width - _margin),
        )
        .toDouble();
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(covariant _TooltipPositionDelegate oldDelegate) =>
      oldDelegate.size != size ||
      oldDelegate.targetRect != targetRect ||
      oldDelegate.isFinalMessage != isFinalMessage;
}

class _OnboardingTooltip extends StatelessWidget {
  const _OnboardingTooltip({
    required this.title,
    required this.description,
    required this.progressStep,
    required this.progressTotal,
    required this.isFinalMessage,
    required this.canGoBack,
    required this.isBusy,
    required this.error,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  final String title;
  final String description;
  final int progressStep;
  final int progressTotal;
  final bool isFinalMessage;
  final bool canGoBack;
  final bool isBusy;
  final String? error;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card,
      elevation: 18,
      shadowColor: Colors.black.withValues(alpha: .28),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$progressStep of $progressTotal',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                if (!isFinalMessage)
                  TextButton(
                    onPressed: isBusy ? null : onSkip,
                    child: const Text('Skip'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: const TextStyle(color: danger, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canGoBack)
                  OutlinedButton(
                    onPressed: isBusy ? null : onBack,
                    child: const Text('Back'),
                  ),
                FilledButton(
                  onPressed: isBusy ? null : onNext,
                  child: Text(
                    isBusy
                        ? 'Saving...'
                        : isFinalMessage
                        ? 'Start organizing'
                        : progressStep == progressTotal
                        ? 'Finish'
                        : 'Next',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WaitingTooltip extends StatelessWidget {
  const _WaitingTooltip({
    required this.size,
    required this.progressStep,
    required this.progressTotal,
    required this.canGoBack,
    required this.onSkip,
    required this.onBack,
  });

  final Size size;
  final int progressStep;
  final int progressTotal;
  final bool canGoBack;
  final VoidCallback? onSkip;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 24,
    right: 24,
    top: size.height / 2 - 70,
    child: Material(
      color: card,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Preparing step $progressStep of $progressTotal...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canGoBack)
                  TextButton(onPressed: onBack, child: const Text('Back')),
                TextButton(onPressed: onSkip, child: const Text('Skip')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
