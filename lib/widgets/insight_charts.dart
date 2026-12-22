import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/flowtask_colors.dart';

class ProductivityTrendChart extends StatelessWidget {
  const ProductivityTrendChart({
    required this.currentWeek,
    required this.previousWeek,
    required this.currentTotal,
    required this.previousTotal,
    super.key,
  });

  final List<int> currentWeek;
  final List<int> previousWeek;
  final int currentTotal;
  final int previousTotal;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          const _ChartLegend(color: ink, label: 'This week'),
          const SizedBox(width: 14),
          const _ChartLegend(color: muted, label: 'Last week', dashed: true),
          const Spacer(),
          Text(
            '$currentTotal vs $previousTotal tasks',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 128,
        width: double.infinity,
        child: CustomPaint(
          painter: _TrendPainter(
            currentWeek: currentWeek,
            previousWeek: previousWeek,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Row(
        children: [
          for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
            Expanded(
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: muted, fontSize: 10),
              ),
            ),
        ],
      ),
    ],
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.currentWeek, required this.previousWeek});

  final List<int> currentWeek;
  final List<int> previousWeek;

  @override
  void paint(Canvas canvas, Size size) {
    const horizontalInset = 10.0;
    const verticalInset = 12.0;
    final chartWidth = math.max(0, size.width - horizontalInset * 2);
    final chartHeight = math.max(0, size.height - verticalInset * 2);
    final maxValue = <int>[...currentWeek, ...previousWeek, 1].reduce(math.max);
    final gridPaint = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var index = 0; index < 3; index++) {
      final y = verticalInset + chartHeight * index / 2;
      canvas.drawLine(
        Offset(horizontalInset, y),
        Offset(size.width - horizontalInset, y),
        gridPaint,
      );
    }

    List<Offset> pointsFor(List<int> counts) => List<Offset>.generate(7, (
      index,
    ) {
      final x = horizontalInset + chartWidth * index / 6;
      final y =
          verticalInset + chartHeight - chartHeight * counts[index] / maxValue;
      return Offset(x, y);
    });

    Path pathFor(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    final previousPath = pathFor(pointsFor(previousWeek));
    final previousPaint = Paint()
      ..color = muted.withValues(alpha: .75)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final metric in previousPath.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + 5, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), previousPaint);
        distance = next + 4;
      }
    }

    final currentPoints = pointsFor(currentWeek);
    final currentPaint = Paint()
      ..color = ink
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(pathFor(currentPoints), currentPaint);
    final pointPaint = Paint()..color = ink;
    for (final point in currentPoints) {
      canvas.drawCircle(point, 2.8, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.currentWeek != currentWeek ||
      oldDelegate.previousWeek != previousWeek;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 16,
        height: 8,
        child: CustomPaint(
          painter: _LegendLinePainter(color: color, dashed: dashed),
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _LegendLinePainter extends CustomPainter {
  const _LegendLinePainter({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    if (!dashed) {
      canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
      return;
    }
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + 2.5, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LegendLinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashed != dashed;
}

class DailyProductivityChart extends StatelessWidget {
  const DailyProductivityChart({
    required this.counts,
    required this.average,
    required this.bestDayIndex,
    required this.bestDayCount,
    super.key,
  });

  final List<int> counts;
  final double average;
  final int bestDayIndex;
  final int bestDayCount;

  @override
  Widget build(BuildContext context) {
    final maxValue = counts.fold<int>(
      0,
      (maximum, count) => count > maximum ? count : maximum,
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Avg ${average.toStringAsFixed(1)} tasks / day',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (bestDayIndex >= 0)
              _BestDayBadge(
                label: 'Best Day: ${_weekdays[bestDayIndex]} ($bestDayCount)',
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 132,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(7, (index) {
              final count = counts[index];
              final height = maxValue == 0 ? 0.06 : count / maxValue;
              final isBest = index == bestDayIndex && bestDayCount > 0;
              final color = isBest
                  ? ink
                  : const [
                      Color(0xFFEAEAE6),
                      lavender,
                      lavender,
                      lavender,
                      Color(0xFFEAEAE6),
                      butter,
                      lime,
                    ][index];
              return Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: height,
                          child: Container(
                            width: 18,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _weekdays[index][0],
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isBest ? ink : muted,
                        fontWeight: isBest ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _BestDayBadge extends StatelessWidget {
  const _BestDayBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: lavender,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: onLavender, fontWeight: FontWeight.w600),
    ),
  );
}

class TaskStatusProgressBar extends StatelessWidget {
  const TaskStatusProgressBar({
    required this.completed,
    required this.inProgress,
    required this.pending,
    required this.overdue,
    super.key,
  });

  final int completed;
  final int inProgress;
  final int pending;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final segments = [
      (completed, lime),
      (inProgress, lavender),
      (pending, butter),
      (overdue, danger),
    ].where((segment) => segment.$1 > 0).toList();
    if (segments.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(height: 12, color: line),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (final segment in segments)
              Expanded(
                flex: segment.$1,
                child: ColoredBox(color: segment.$2),
              ),
          ],
        ),
      ),
    );
  }
}
