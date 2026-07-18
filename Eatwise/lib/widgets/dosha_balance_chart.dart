import 'package:flutter/material.dart';
import 'dart:math' as math;
// import '../core/theme/eatwisely_colors_new.dart';

/// A beautiful circular chart showing dosha balance percentages
/// Displays Vata (blue), Pitta (red), and Kapha (green) proportions
class DoshaBalanceChart extends StatelessWidget {
  final Map<String, double> doshaScores;
  final double size;
  final bool showLabels;
  final bool showPercentages;

  const DoshaBalanceChart({
    super.key,
    required this.doshaScores,
    this.size = 200,
    this.showLabels = true,
    this.showPercentages = true,
  });

  @override
  Widget build(BuildContext context) {
    // CODE SILVER: Beautiful donut chart with in-chart labels
    // 🔥 BUILD 23.0: Removed unused vata, pitta, kapha variables (legend removed)

    return Column(
      children: [
        // Thick donut chart with center labels
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _DoshaChartPainter(doshaScores),
              ),
            ),
            // Center labels inside donut hole
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dosha',
                  style: TextStyle(
                    fontSize: size * 0.08,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  'Balance',
                  style: TextStyle(
                    fontSize: size * 0.08,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),

        // 🔥 BUILD 23.0 MANDATE 2.3: Removed redundant legend bars
        // The donut chart with internal labels is sufficient
      ],
    );
  }

  // 🔥 BUILD 23.0 MANDATE 2.3: Removed _buildCompactLegend and _buildLegendItem methods
  // Redundant horizontal bars removed per user directive

  // 🔥 BUILD 23.0: Removed deprecated method entirely
}

class _DoshaChartPainter extends CustomPainter {
  final Map<String, double> doshaScores;

  _DoshaChartPainter(this.doshaScores);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;

    // Filter out doshas with 0 or very small percentages
    final activeDoshaScores = Map<String, double>.from(doshaScores)
      ..removeWhere((key, value) => value <= 0.0);

    if (activeDoshaScores.isEmpty) {
      // If all are 0, show a default balanced chart
      activeDoshaScores.addAll({'vata': 33.33, 'pitta': 33.33, 'kapha': 33.33});
    }

    // Calculate percentages (should total 100)
    final vata = math.max(activeDoshaScores['vata'] ?? 0.0, 0.0);
    final pitta = math.max(activeDoshaScores['pitta'] ?? 0.0, 0.0);
    final kapha = math.max(activeDoshaScores['kapha'] ?? 0.0, 0.0);

    // Normalize to ensure they sum to 100%
    final total = vata + pitta + kapha;
    final normalizedVata = total > 0 ? (vata / total) * 100 : 0.0;
    final normalizedPitta = total > 0 ? (pitta / total) * 100 : 0.0;
    final normalizedKapha = total > 0 ? (kapha / total) * 100 : 0.0;

    // Convert percentages to radians
    final vataAngle = (normalizedVata / 100) * 2 * math.pi;
    final pittaAngle = (normalizedPitta / 100) * 2 * math.pi;
    final kaphaAngle = (normalizedKapha / 100) * 2 * math.pi;

    double startAngle = -math.pi / 2; // Start at top

    // Draw segments only for active doshas
    if (normalizedVata > 0) {
      _drawSegment(
        canvas,
        center,
        radius,
        startAngle,
        vataAngle,
        _DoshaColors.vata,
      );
      startAngle += vataAngle;
    }

    if (normalizedPitta > 0) {
      _drawSegment(
        canvas,
        center,
        radius,
        startAngle,
        pittaAngle,
        _DoshaColors.pitta,
      );
      startAngle += pittaAngle;
    }

    if (normalizedKapha > 0) {
      _drawSegment(
        canvas,
        center,
        radius,
        startAngle,
        kaphaAngle,
        _DoshaColors.kapha,
      );
    }

    // Percentage labels only for active doshas
    int displayVataInt = normalizedVata > 0 ? normalizedVata.round() : 0;
    int displayPittaInt = normalizedPitta > 0 ? normalizedPitta.round() : 0;
    int displayKaphaInt = normalizedKapha > 0 ? normalizedKapha.round() : 0;

    // Correct rounding differences by adjusting the largest segment
    List<int> activeInts = [];
    if (normalizedVata > 0) activeInts.add(displayVataInt);
    if (normalizedPitta > 0) activeInts.add(displayPittaInt);
    if (normalizedKapha > 0) activeInts.add(displayKaphaInt);

    if (activeInts.isNotEmpty) {
      int summed = activeInts.reduce((a, b) => a + b);
      int delta = 100 - summed;
      if (delta != 0) {
        int maxVal = activeInts.reduce(math.max);
        if (normalizedVata > 0 && displayVataInt == maxVal) {
          displayVataInt += delta;
        } else if (normalizedPitta > 0 && displayPittaInt == maxVal) {
          displayPittaInt += delta;
        } else if (normalizedKapha > 0) {
          displayKaphaInt += delta;
        }
      }
    }

    double displayVata = displayVataInt.toDouble();
    double displayPitta = displayPittaInt.toDouble();
    double displayKapha = displayKaphaInt.toDouble();

    startAngle = -math.pi / 2; // Reset to draw labels
    if (normalizedVata > 0) {
      _drawPercentageLabel(
          canvas, center, radius, startAngle, vataAngle, 'Vata', displayVata);
      startAngle += vataAngle;
    }
    if (normalizedPitta > 0) {
      _drawPercentageLabel(
          canvas, center, radius, startAngle, pittaAngle, 'Pitta', displayPitta);
      startAngle += pittaAngle;
    }
    if (normalizedKapha > 0) {
      _drawPercentageLabel(
          canvas, center, radius, startAngle, kaphaAngle, 'Kapha', displayKapha);
    }

    // Draw center circle (white background) - larger for thinner donut
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.7, centerPaint);

    // Draw center border with subtle shadow effect
    final borderPaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius * 0.7, borderPaint);
  }

  void _drawSegment(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    Color color,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final innerRadius = radius * 0.7; // ✅ BUILD 15.9: Thinner donut

    // Determine light/dark colors based on base color
    Color lightColor, darkColor;
    if (color == _DoshaColors.vata) {
      lightColor = _DoshaColors.vataLight;
      darkColor = _DoshaColors.vataDark;
    } else if (color == _DoshaColors.pitta) {
      lightColor = _DoshaColors.pittaLight;
      darkColor = _DoshaColors.pittaDark;
    } else {
      lightColor = _DoshaColors.kaphaLight;
      darkColor = _DoshaColors.kaphaDark;
    }

    // 🔥 BUILD 25.0 MANDATE 2.1: "AWARD-WINNING" 3D BEVELED DONUT (ALL PLATFORMS)
    // Create donut ring path (web-compatible, no center overlap)
    final path = Path()
      ..moveTo(
        center.dx + radius * math.cos(startAngle),
        center.dy + radius * math.sin(startAngle),
      )
      ..arcTo(
        rect,
        startAngle,
        sweepAngle,
        false,
      )
      ..lineTo(
        center.dx + innerRadius * math.cos(startAngle + sweepAngle),
        center.dy + innerRadius * math.sin(startAngle + sweepAngle),
      )
      ..arcTo(
        Rect.fromCircle(center: center, radius: innerRadius),
        startAngle + sweepAngle,
        -sweepAngle,
        false,
      )
      ..close();

    // Calculate lighting angle (simulate light from top-left)
    final lightAngle = -math.pi * 0.75; // Top-left light source
    final segmentMidAngle = startAngle + (sweepAngle / 2);
    final angleDiff = (segmentMidAngle - lightAngle).abs();

    // Determine if segment faces light (highlight) or away from light (shadow)
    final facingLight = angleDiff < math.pi / 2 || angleDiff > math.pi * 1.5;

    // Layer 1: Base fill with radial gradient (shadow base)
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          darkColor,
          color,
          darkColor,
        ],
        stops: [0.0, 0.4, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, shadowPaint);

    // Layer 2: Main color with sweep gradient
    // Ensure sweepAngle is not zero to avoid assertion failure
    if (sweepAngle > 0.01) {
      final mainPaint = Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: facingLight
              ? [color, lightColor, color, darkColor]
              : [darkColor, color, darkColor, color],
          stops: [0.0, 0.3, 0.6, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.fill
        ..blendMode = BlendMode.multiply;
      canvas.drawPath(path, mainPaint);
    }

    // Layer 3: Top highlight (glossy finish)
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(0, -0.5), // Offset to top
        radius: 1.2,
        colors: [
          lightColor.withValues(alpha: 0.6),
          color.withValues(alpha: 0.3),
          Colors.transparent,
        ],
        stops: [0.0, 0.4, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.screen;
    canvas.drawPath(path, highlightPaint);

    // Layer 4: Bottom shadow (depth)
    final bottomShadowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(0, 0.6), // Offset to bottom
        radius: 0.8,
        colors: [
          Colors.black.withValues(alpha: 0.25),
          Colors.transparent,
        ],
        stops: [0.0, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.multiply;
    canvas.drawPath(path, bottomShadowPaint);

    // Layer 5: Beveled edge effect (inner edge highlight)
    final innerEdgePaint = Paint()
      ..color = lightColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final innerRect =
        Rect.fromCircle(center: center, radius: innerRadius + 1.5);
    canvas.drawArc(innerRect, startAngle, sweepAngle, false, innerEdgePaint);

    // Layer 6: Beveled edge effect (outer edge shadow)
    final outerEdgePaint = Paint()
      ..color = darkColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outerRect = Rect.fromCircle(center: center, radius: radius - 1);
    canvas.drawArc(outerRect, startAngle, sweepAngle, false, outerEdgePaint);

    // Layer 7: Clean separator between segments
    final separatorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(
        center.dx + radius * math.cos(startAngle),
        center.dy + radius * math.sin(startAngle),
      ),
      Offset(
        center.dx + innerRadius * math.cos(startAngle),
        center.dy + innerRadius * math.sin(startAngle),
      ),
      separatorPaint,
    );
  }

  // 🔥 BUILD 24.0 MANDATE 1.3: Draw external bubble labels (like calorie mockup)
  void _drawPercentageLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    String label,
    double percentage,
  ) {
    // Calculate position INSIDE the donut (internal positioning)
    final midAngle = startAngle + (sweepAngle / 2);
    final bubbleRadius = radius * 0.85; // Position bubbles INSIDE the ring

    final bubbleX = center.dx + bubbleRadius * math.cos(midAngle);
    final bubbleY = center.dy + bubbleRadius * math.sin(midAngle);
    final bubbleCenter = Offset(bubbleX, bubbleY);

    // Draw white circular bubble background
    final bubblePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(bubbleCenter, 20, bubblePaint);

    // Draw bubble shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(bubbleCenter, 20, shadowPaint);

    // Draw bubble border
    final borderPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(bubbleCenter, 20, borderPaint);

    // Draw percentage text inside bubble
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${percentage.toInt()}%',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    final textOffset = Offset(
      bubbleX - textPainter.width / 2,
      bubbleY - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);

    // Draw connecting line from bubble to donut segment (shorter line)
    final lineStartX = center.dx + (radius * 0.75) * math.cos(midAngle);
    final lineStartY = center.dy + (radius * 0.75) * math.sin(midAngle);
    final lineEndX = bubbleX - 18 * math.cos(midAngle);
    final lineEndY = bubbleY - 18 * math.sin(midAngle);

    final linePaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(lineStartX, lineStartY),
      Offset(lineEndX, lineEndY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_DoshaChartPainter oldDelegate) {
    return oldDelegate.doshaScores != doshaScores;
  }
}

/// Updated color palette to match app's green theme (#80B851)
class _DoshaColors {
  // Green color palette for doshas

  // Vata: Light Green
  static final vata = Color(0xFF81C784); // Light green
  static final vataLight = Color(0xFFA5D6A7); // Lighter green
  static final vataDark = Color(0xFF66BB6A); // Medium green

  // Pitta: Medium Green
  static final pitta = Color(0xFF4CAF50); // Standard green
  static final pittaLight = Color(0xFF81C784); // Light green
  static final pittaDark = Color(0xFF388E3C); // Dark green

  // Kapha: Dark Green
  static final kapha = Color(0xFF2E7D32); // Dark green
  static final kaphaLight = Color(0xFF4CAF50); // Medium green
  static final kaphaDark = Color(0xFF1B5E20); // Very dark green
}

/// A bar chart comparing Prakriti vs Vikriti
class DoshaComparisonChart extends StatelessWidget {
  final Map<String, double> prakriti;
  final Map<String, double> vikriti;
  final double height;

  const DoshaComparisonChart({
    super.key,
    required this.prakriti,
    required this.vikriti,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Constitution vs Current State',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(child: _buildDoshaBar('Vata', 'vata')),
              SizedBox(width: 16),
              Expanded(child: _buildDoshaBar('Pitta', 'pitta')),
              SizedBox(width: 16),
              Expanded(child: _buildDoshaBar('Kapha', 'kapha')),
            ],
          ),
        ),
        SizedBox(height: 12),
        _buildLegend(),
      ],
    );
  }

  Widget _buildDoshaBar(String label, String dosha) {
    final prakritiValue = prakriti[dosha] ?? 0;
    final vikritiValue = vikriti[dosha] ?? 0;

    Color color;
    switch (dosha) {
      case 'vata':
        color = _DoshaColors.vata;
        break;
      case 'pitta':
        color = _DoshaColors.pitta;
        break;
      case 'kapha':
        color = _DoshaColors.kapha;
        break;
      default:
        color = Colors.grey;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Prakriti bar (lighter, background)
              Container(
                width: double.infinity,
                height: (prakritiValue / 100) * height,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              // Vikriti bar (darker, foreground)
              Container(
                width: double.infinity,
                height: (vikritiValue / 100) * height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              // Percentage labels
              Positioned(
                top: 8,
                child: Column(
                  children: [
                    Text(
                      '${vikritiValue.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if ((prakritiValue - vikritiValue).abs() > 5)
                      Text(
                        '(${prakritiValue.toStringAsFixed(0)}%)',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem('Constitution', Colors.grey[400]!),
        SizedBox(width: 16),
        _buildLegendItem('Current State', Colors.grey[700]!),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

/// A simple dosha indicator showing dominant dosha
class DoshaIndicator extends StatelessWidget {
  final String dominantDosha;
  final double size;

  const DoshaIndicator({
    super.key,
    required this.dominantDosha,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    Color color;

    switch (dominantDosha.toLowerCase().split('_')[0]) {
      case 'vata':
        color = _DoshaColors.vata;
        break;
      case 'pitta':
        color = _DoshaColors.pitta;
        break;
      case 'kapha':
        color = _DoshaColors.kapha;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          dominantDosha.split('_')[0].toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.3,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
