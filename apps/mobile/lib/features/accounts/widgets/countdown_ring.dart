import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// A circular countdown arc drawn with [CustomPainter].
///
/// Receives pre-computed data — owns no animation state of its own.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.secondsRemaining,
    required this.period,
  });

  final int secondsRemaining;
  final int period;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpiring = secondsRemaining <= 5;

    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _RingPainter(
          fraction: secondsRemaining / period,
          activeColor: isExpiring ? AppColors.codeExpiring : AppColors.codeActive,
          trackColor: isDark ? AppColors.ringTrackDark : AppColors.ringTrack,
        ),
        child: Center(
          child: Text(
            '$secondsRemaining',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isExpiring ? AppColors.codeExpiring : AppColors.codeActive,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.activeColor,
    required this.trackColor,
  });

  final double fraction;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - _strokeWidth) / 2;
    const startAngle = -math.pi / 2; // 12 o'clock

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..color = trackColor;

    canvas.drawCircle(center, radius, trackPaint);

    if (fraction > 0) {
      final fillPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = activeColor;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        fraction * 2 * math.pi,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.activeColor != activeColor ||
      old.trackColor != trackColor;

  static const double _strokeWidth = 3.5;
}
