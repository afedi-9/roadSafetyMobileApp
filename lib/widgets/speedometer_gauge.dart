import 'dart:math';
import 'package:flutter/material.dart';

class SpeedometerGauge extends StatelessWidget {
  final double currentSpeed;
  final double speedLimit;
  final double maxSpeed;
  final bool isActive;

  const SpeedometerGauge({
    super.key,
    required this.currentSpeed,
    required this.speedLimit,
    this.maxSpeed = 120.0,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSpeeding = currentSpeed > speedLimit;
    final Color speedColor = isSpeeding 
        ? Colors.red 
        : currentSpeed > speedLimit * 0.9 
            ? Colors.orange 
            : Colors.green;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Speedometer Gauge
          SizedBox(
            width: 250,
            height: 250,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background Circle
                CustomPaint(
                  size: const Size(250, 250),
                  painter: SpeedometerPainter(
                    currentSpeed: currentSpeed,
                    speedLimit: speedLimit,
                    maxSpeed: maxSpeed,
                    speedColor: speedColor,
                    isActive: isActive,
                  ),
                ),
                
                // Center Display
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      currentSpeed.toStringAsFixed(0),
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: speedColor,
                      ),
                    ),
                    const Text(
                      'km/h',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Limit: ${speedLimit.toInt()} km/h',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Speed Status
          if (isSpeeding)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Over Speed Limit!',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else if (currentSpeed > speedLimit * 0.9)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.speed,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Approaching Limit',
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Safe Speed',
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SpeedometerPainter extends CustomPainter {
  final double currentSpeed;
  final double speedLimit;
  final double maxSpeed;
  final Color speedColor;
  final bool isActive;

  SpeedometerPainter({
    required this.currentSpeed,
    required this.speedLimit,
    required this.maxSpeed,
    required this.speedColor,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    
    // Draw background arc (gauge track)
    final trackPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0.75 * pi, // Start angle (bottom left)
      1.5 * pi,  // Sweep angle (270 degrees)
      false,
      trackPaint,
    );
    
    // Draw speed limit marker
    final limitAngle = 0.75 * pi + (speedLimit / maxSpeed) * 1.5 * pi;
    final limitPaint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    
    final limitX = center.dx + radius * cos(limitAngle);
    final limitY = center.dy + radius * sin(limitAngle);
    canvas.drawLine(
      Offset(limitX, limitY),
      Offset(
        center.dx + (radius + 15) * cos(limitAngle),
        center.dy + (radius + 15) * sin(limitAngle),
      ),
      limitPaint,
    );
    
    // Draw current speed arc (progress)
    if (isActive && currentSpeed > 0) {
      final speedPaint = Paint()
        ..shader = SweepGradient(
          startAngle: 0.75 * pi,
          endAngle: 0.75 * pi + (currentSpeed / maxSpeed) * 1.5 * pi,
          colors: currentSpeed > speedLimit
              ? [Colors.orange, Colors.red]
              : [Colors.lightGreen, Colors.green],
          tileMode: TileMode.clamp,
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..strokeWidth = 20
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0.75 * pi,
        (currentSpeed / maxSpeed) * 1.5 * pi,
        false,
        speedPaint,
      );
    }
    
    // Draw tick marks
    final tickPaint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 2;
    
    for (int i = 0; i <= 12; i++) {
      final angle = 0.75 * pi + (i / 12) * 1.5 * pi;
      final isMajor = i % 3 == 0;
      final tickLength = isMajor ? 15.0 : 8.0;
      
      final startX = center.dx + (radius - tickLength) * cos(angle);
      final startY = center.dy + (radius - tickLength) * sin(angle);
      final endX = center.dx + radius * cos(angle);
      final endY = center.dy + radius * sin(angle);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        tickPaint..strokeWidth = isMajor ? 3 : 2,
      );
      
      // Draw speed labels for major ticks
      if (isMajor) {
        final speed = (i / 12 * maxSpeed).toInt();
        final textSpan = TextSpan(
          text: speed.toString(),
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        );
        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        
        final labelRadius = radius - 35;
        final labelX = center.dx + labelRadius * cos(angle) - textPainter.width / 2;
        final labelY = center.dy + labelRadius * sin(angle) - textPainter.height / 2;
        
        textPainter.paint(canvas, Offset(labelX, labelY));
      }
    }
    
    // Draw needle
    if (isActive) {
      final needleAngle = 0.75 * pi + (currentSpeed / maxSpeed) * 1.5 * pi;
      final needlePaint = Paint()
        ..color = speedColor
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      final needleLength = radius - 30;
      final needleX = center.dx + needleLength * cos(needleAngle);
      final needleY = center.dy + needleLength * sin(needleAngle);
      
      canvas.drawLine(center, Offset(needleX, needleY), needlePaint);
      
      // Draw center circle
      final centerPaint = Paint()
        ..color = speedColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, 8, centerPaint);
      
      final centerBorderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, 5, centerBorderPaint);
    }
  }

  @override
  bool shouldRepaint(SpeedometerPainter oldDelegate) {
    return oldDelegate.currentSpeed != currentSpeed ||
        oldDelegate.isActive != isActive;
  }
}
