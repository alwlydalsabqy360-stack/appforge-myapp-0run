import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CalorieRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const CalorieRingPainter({
    required this.progress,
    this.trackColor = AppColors.mintChip,
    this.progressColor = AppColors.primaryGreen,
    this.strokeWidth = 14,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * clamped,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}

class WeeklyChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final double targetValue;
  final Color barColor;

  const WeeklyChartPainter({
    required this.values,
    required this.labels,
    required this.targetValue,
    this.barColor = AppColors.primaryGreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final maxVal = math.max(
      targetValue * 1.15,
      values.fold<double>(100, (a, b) => math.max(a, b)),
    );

    const bottomPad = 26.0;
    const topPad = 14.0;
    final chartHeight = size.height - bottomPad - topPad;
    final slotWidth = size.width / values.length;
    final barWidth = math.min(24.0, slotWidth * 0.48);

    // خط الهدف اليومي
    final targetY = topPad + chartHeight * (1 - (targetValue / maxVal).clamp(0, 1));
    final dashedPaint = Paint()
      ..color = AppColors.softMint.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, targetY), Offset(x + 4, targetY), dashedPaint);
    }

    for (int i = 0; i < values.length; i++) {
      final ratio = (values[i] / maxVal).clamp(0.0, 1.0);
      final barHeight = chartHeight * ratio;
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final top = topPad + chartHeight - barHeight;

      final bgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, topPad, barWidth, chartHeight),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        bgRect,
        Paint()..color = AppColors.mintSurface,
      );

      final barRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, math.max(barHeight, 4)),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        barRect,
        Paint()
          ..color = values[i] > targetValue ? AppColors.fatAmber : barColor,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(
        canvas,
        Offset(left + (barWidth - tp.width) / 2, size.height - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant WeeklyChartPainter oldDelegate) => true;
}
