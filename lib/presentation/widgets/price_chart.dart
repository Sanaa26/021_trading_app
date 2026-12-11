import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/utils/money.dart';

class PriceChart extends StatefulWidget {
  const PriceChart({
    super.key,
    required this.livePricePaise,
    required this.previousClosePaise,
    required this.recentHistory,
    required this.isPositive,
  });

  final int livePricePaise;
  final int previousClosePaise;
  final List<int> recentHistory;
  final bool isPositive;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  String selectedTimeframe = '1D';
  int? touchedIndex;

  List<int> _generatePointsForTimeframe(String tf) {
    final baseHistory = widget.recentHistory.isNotEmpty
        ? widget.recentHistory
        : [widget.previousClosePaise, widget.livePricePaise];

    final count = switch (tf) {
      '1D' => 30,
      '1W' => 50,
      '1M' => 80,
      '1Y' => 120,
      _ => 30,
    };

    final random = Random(tf.hashCode + widget.livePricePaise);
    final result = <int>[];
    var current = widget.previousClosePaise;
    final volatility = (current * (tf == '1D' ? 0.002 : (tf == '1W' ? 0.006 : 0.012))).round();

    for (var i = 0; i < count - baseHistory.length; i++) {
      final delta = random.nextInt(max(10, volatility * 2)) - volatility;
      current = max(100, current + delta);
      result.add(current);
    }
    result.addAll(baseHistory);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final points = _generatePointsForTimeframe(selectedTimeframe);
    final theme = Theme.of(context);
    final lineColor = widget.isPositive ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    final displayPrice = (touchedIndex != null && touchedIndex! < points.length)
        ? points[touchedIndex!]
        : widget.livePricePaise;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Money.formatPaise(displayPrice),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (touchedIndex != null)
                    Text(
                      'Price at point ${touchedIndex! + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.hintColor),
                    )
                  else
                    Row(
                      children: [
                        Icon(
                          widget.isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                          color: lineColor,
                          size: 20,
                        ),
                        Text(
                          '${widget.isPositive ? '+' : ''}${Money.formatPaise(widget.livePricePaise - widget.previousClosePaise)} (${widget.isPositive ? '+' : ''}${((widget.livePricePaise - widget.previousClosePaise) / widget.previousClosePaise * 100).toStringAsFixed(2)}%)',
                          style: TextStyle(
                            color: lineColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          width: double.infinity,
          child: GestureDetector(
            onPanUpdate: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && points.isNotEmpty) {
                final localX = details.localPosition.dx.clamp(0.0, box.size.width);
                final idx = ((localX / box.size.width) * (points.length - 1)).round();
                setState(() => touchedIndex = idx.clamp(0, points.length - 1));
              }
            },
            onPanEnd: (_) => setState(() => touchedIndex = null),
            onTapDown: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && points.isNotEmpty) {
                final localX = details.localPosition.dx.clamp(0.0, box.size.width);
                final idx = ((localX / box.size.width) * (points.length - 1)).round();
                setState(() => touchedIndex = idx.clamp(0, points.length - 1));
              }
            },
            onTapUp: (_) => setState(() => touchedIndex = null),
            child: CustomPaint(
              painter: _InteractiveChartPainter(
                points: points,
                lineColor: lineColor,
                touchedIndex: touchedIndex,
                isDark: theme.brightness == Brightness.dark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['1D', '1W', '1M', '1Y'].map((tf) {
            final selected = selectedTimeframe == tf;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(tf),
                selected: selected,
                showCheckmark: false,
                selectedColor: theme.colorScheme.primary.withOpacity(0.18),
                labelStyle: TextStyle(
                  color: selected ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
                onSelected: (val) {
                  if (val) {
                    setState(() {
                      selectedTimeframe = tf;
                      touchedIndex = null;
                    });
                  }
                },
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _InteractiveChartPainter extends CustomPainter {
  _InteractiveChartPainter({
    required this.points,
    required this.lineColor,
    required this.touchedIndex,
    required this.isDark,
  });

  final List<int> points;
  final Color lineColor;
  final int? touchedIndex;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final minVal = points.reduce((a, b) => a < b ? a : b).toDouble();
    final maxVal = points.reduce((a, b) => a > b ? a : b).toDouble();
    final range = maxVal == minVal ? 1.0 : (maxVal - minVal);

    final stepX = size.width / (points.length - 1);
    final path = Path();
    final fillPath = Path();

    final coordinates = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final normalized = (points[i] - minVal) / range;
      final y = size.height - (normalized * (size.height - 24)) - 12;
      coordinates.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Gradient fill under chart line
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        lineColor.withOpacity(0.28),
        lineColor.withOpacity(0.0),
      ],
    );

    final fillPaint = Paint()
      ..shader = fillGradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Draw main curve path
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // Draw crosshair/touch indicator if touched
    if (touchedIndex != null && touchedIndex! < coordinates.length) {
      final touchPos = coordinates[touchedIndex!];

      // Vertical line
      final dashPaint = Paint()
        ..color = (isDark ? Colors.white38 : Colors.black26)
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(touchPos.dx, 0),
        Offset(touchPos.dx, size.height),
        dashPaint,
      );

      // Touch point glow & circle
      canvas.drawCircle(touchPos, 7.0, Paint()..color = lineColor.withOpacity(0.3));
      canvas.drawCircle(touchPos, 4.0, Paint()..color = lineColor);
      canvas.drawCircle(
        touchPos,
        2.0,
        Paint()..color = isDark ? Colors.black : Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.touchedIndex != touchedIndex ||
        oldDelegate.isDark != isDark;
  }
}
