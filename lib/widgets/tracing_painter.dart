import 'package:flutter/material.dart';
import 'dart:math' as math;

class TracingPainter extends CustomPainter {
  final Path? letterPath;
  final List<Path>? userPaths; // Multiple separate paths (changed from single path)
  final List<Offset>? userPoints;
  final List<bool>? accuracyFlags;
  final Color tracingColor;
  final Color correctColor;
  final Color incorrectColor;
  final double strokeWidth;
  final bool showAccuracyColors;
  final bool showParticles;
  final double animationValue;
  
  TracingPainter({
    this.letterPath,
    this.userPaths,
    this.userPoints,
    this.accuracyFlags,
    required this.tracingColor,
    this.correctColor = Colors.green,
    this.incorrectColor = Colors.red,
    required this.strokeWidth,
    this.showAccuracyColors = true,
    this.showParticles = false,
    this.animationValue = 0.0,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    // Draw the letter guide path (light gray)
    if (letterPath != null) {
      // Background layer for visibility
      final bgPaint = Paint()
        ..color = tracingColor.withOpacity(0.15)
        ..strokeWidth = strokeWidth + 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      
      canvas.drawPath(letterPath!, bgPaint);
      
      // Main guide path
      final guidePaint = Paint()
        ..color = tracingColor.withOpacity(0.5)
        ..strokeWidth = strokeWidth + 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      
      canvas.drawPath(letterPath!, guidePaint);
      
      // Optional: Draw dashed effect for better guidance
      _drawDashedPath(canvas, letterPath!, tracingColor.withOpacity(0.3), strokeWidth);
    }
    
    // Draw user's tracing with accuracy-based colors
    if (userPoints != null && userPoints!.isNotEmpty) {
      if (showAccuracyColors && accuracyFlags != null) {
        _drawAccuracyBasedPath(canvas);
      } else if (userPaths != null) {
        // Draw all paths in solid color
        for (final path in userPaths!) {
          _drawSolidPath(canvas, path);
        }
      }
      
      // Optional: Draw particle trail effect
      if (showParticles && userPoints!.length > 1) {
        _drawParticleTrail(canvas);
      }
    }
  }
  
  /// Draw path with accuracy-based coloring (green/red segments)
  void _drawAccuracyBasedPath(Canvas canvas) {
    if (userPoints == null || userPoints!.isEmpty || accuracyFlags == null) return;
    
    for (int i = 0; i < userPoints!.length - 1; i++) {
      final start = userPoints![i];
      final end = userPoints![i + 1];
      final isCorrect = accuracyFlags![i];
      
      // Determine color based on accuracy
      final segmentColor = isCorrect ? correctColor : incorrectColor;
      
      // Outer glow for emphasis
      final glowPaint = Paint()
        ..color = segmentColor.withOpacity(0.3)
        ..strokeWidth = strokeWidth + 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      
      canvas.drawLine(start, end, glowPaint);
      
      // Main stroke
      final paint = Paint()
        ..color = segmentColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(start, end, paint);
      
      // Add white highlight for correct segments
      if (isCorrect) {
        final highlightPaint = Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..strokeWidth = strokeWidth * 0.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        
        canvas.drawLine(start, end, highlightPaint);
      }
    }
    
    // Draw dots at points for extra feedback
    for (int i = 0; i < userPoints!.length; i++) {
      final point = userPoints![i];
      final isCorrect = accuracyFlags![i];
      
      // Small dot at each point
      final dotPaint = Paint()
        ..color = (isCorrect ? correctColor : incorrectColor).withOpacity(0.6)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(point, strokeWidth * 0.4, dotPaint);
    }
  }
  
  /// Draw solid colored path (fallback when not showing accuracy)
  void _drawSolidPath(Canvas canvas, Path path) {
    // Outer glow
    final glowPaint = Paint()
      ..color = correctColor.withOpacity(0.3)
      ..strokeWidth = strokeWidth + 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    
    canvas.drawPath(path, glowPaint);
    
    // Main path
    final userPaint = Paint()
      ..color = correctColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    canvas.drawPath(path, userPaint);
  }
  
  /// Draw dashed line for letter guide
  void _drawDashedPath(Canvas canvas, Path path, Color color, double strokeWidth) {
    final dashWidth = 8.0;
    final dashSpace = 6.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth * 0.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      bool drawDash = true;
      
      while (distance < metric.length) {
        final length = drawDash ? dashWidth : dashSpace;
        final endDistance = math.min(distance + length, metric.length);
        
        if (drawDash) {
          final extractPath = metric.extractPath(distance, endDistance);
          canvas.drawPath(extractPath, paint);
        }
        
        distance = endDistance;
        drawDash = !drawDash;
      }
    }
  }
  
  /// Draw particle trail effect for fun visual feedback
  void _drawParticleTrail(Canvas canvas) {
    if (userPoints == null || userPoints!.isEmpty) return;
    
    // Draw sparkle particles at recent points
    final recentPoints = userPoints!.length > 10 
        ? userPoints!.sublist(userPoints!.length - 10) 
        : userPoints!;
    
    for (int i = 0; i < recentPoints.length; i++) {
      final point = recentPoints[i];
      final opacity = (i / recentPoints.length) * 0.5;
      final size = strokeWidth * 0.3 * (i / recentPoints.length);
      
      final particlePaint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      
      canvas.drawCircle(point, size, particlePaint);
    }
  }
  
  @override
  bool shouldRepaint(TracingPainter oldDelegate) {
    return oldDelegate.userPaths != userPaths ||
           oldDelegate.letterPath != letterPath ||
           oldDelegate.userPoints != userPoints ||
           oldDelegate.accuracyFlags != accuracyFlags ||
           oldDelegate.animationValue != animationValue;
  }
}
