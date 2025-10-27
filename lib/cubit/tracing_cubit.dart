import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'tracing_state.dart';

class TracingCubit extends Cubit<TracingState> {
  final List<Path> _allPaths = []; // Store all separate stroke paths
  Path _currentPath = Path();
  final List<Offset> _points = [];
  final List<bool> _accuracyFlags = [];
  Path? _letterPath;
  List<Offset>? _letterPathPoints;
  
  // Accuracy settings
  double _toleranceDistance = 40.0; // pixels - adjust for sensitivity
  double _passThreshold = 0.7; // 70% accuracy to pass
  
  TracingCubit() : super(TracingInitial());
  
  /// Set the reference letter path for accuracy detection
  void setLetterPath(Path letterPath, {double? tolerance}) {
    _letterPath = letterPath;
    if (tolerance != null) {
      _toleranceDistance = tolerance;
    }
    
    // Sample points from the letter path for faster comparison
    _letterPathPoints = _samplePathPoints(letterPath);
  }
  
  /// Set custom accuracy threshold (0.0 to 1.0)
  void setPassThreshold(double threshold) {
    _passThreshold = threshold.clamp(0.0, 1.0);
  }
  
  /// Set tolerance distance (in pixels)
  void setTolerance(double distance) {
    _toleranceDistance = distance;
  }
  
  void startTracing(Offset position) {
    // Start a new separate path (don't connect to previous strokes)
    _currentPath = Path();
    _currentPath.moveTo(position.dx, position.dy);
    _points.add(position);
    
    // Check if starting point is near the letter path
    final isCorrect = _isPointNearPath(position);
    _accuracyFlags.add(isCorrect);
    
    final accuracy = _calculateAccuracy();
    emit(TracingInProgress(
      [..._allPaths, _currentPath], // Include all previous paths + current
      points: List.from(_points),
      accuracyFlags: List.from(_accuracyFlags),
      overallAccuracy: accuracy,
      correctPoints: _accuracyFlags.where((x) => x).length,
      incorrectPoints: _accuracyFlags.where((x) => !x).length,
    ));
  }
  
  void updateTracing(Offset position) {
    // Throttle updates - only process if moved enough distance
    if (_points.isNotEmpty) {
      final lastPoint = _points.last;
      final distance = (position - lastPoint).distance;
      if (distance < 3.0) return; // Skip if moved less than 3 pixels
    }
    
    _currentPath.lineTo(position.dx, position.dy);
    _points.add(position);
    
    // Check accuracy of this point
    final isCorrect = _isPointNearPath(position);
    _accuracyFlags.add(isCorrect);
    
    final accuracy = _calculateAccuracy();
    
    // Update the last path in the list with current path
    final updatedPaths = [..._allPaths, _currentPath];
    
    emit(TracingInProgress(
      updatedPaths,
      points: List.from(_points),
      accuracyFlags: List.from(_accuracyFlags),
      overallAccuracy: accuracy,
      correctPoints: _accuracyFlags.where((x) => x).length,
      incorrectPoints: _accuracyFlags.where((x) => !x).length,
    ));
  }
  
  void continueTracing() {
    // Called when user lifts finger - save current path
    if (_points.isNotEmpty) {
      _allPaths.add(_currentPath);
      // Create a fresh path for next stroke
      _currentPath = Path();
      
      // Emit state with saved paths only (no current path)
      final accuracy = _calculateAccuracy();
      emit(TracingInProgress(
        List.from(_allPaths), // Only saved paths, not current
        points: List.from(_points),
        accuracyFlags: List.from(_accuracyFlags),
        overallAccuracy: accuracy,
        correctPoints: _accuracyFlags.where((x) => x).length,
        incorrectPoints: _accuracyFlags.where((x) => !x).length,
      ));
    }
  }
  
  void endTracing() {
    final accuracy = _calculateAccuracy();
    final isPassed = accuracy >= _passThreshold;
    
    emit(TracingCompleted(
      allPaths: [..._allPaths, _currentPath],
      points: List.from(_points),
      accuracy: accuracy,
      correctPoints: _accuracyFlags.where((x) => x).length,
      incorrectPoints: _accuracyFlags.where((x) => !x).length,
      isPassed: isPassed,
    ));
  }
  
  void reset() {
    _allPaths.clear();
    _currentPath = Path();
    _points.clear();
    _accuracyFlags.clear();
    emit(TracingInitial());
  }
  
  /// Check if a point is near the letter path
  bool _isPointNearPath(Offset point) {
    if (_letterPath == null || _letterPathPoints == null) {
      return true; // No reference path, consider all points correct
    }
    
    // Check distance to nearest point on the letter path
    double minDistance = double.infinity;
    
    for (final pathPoint in _letterPathPoints!) {
      final distance = (point - pathPoint).distance;
      if (distance < minDistance) {
        minDistance = distance;
      }
      
      // Early exit if we found a close point
      if (minDistance < _toleranceDistance) {
        return true;
      }
    }
    
    return minDistance < _toleranceDistance;
  }
  
  /// Calculate overall accuracy (0.0 to 1.0)
  double _calculateAccuracy() {
    if (_accuracyFlags.isEmpty) return 0.0;
    
    final correctCount = _accuracyFlags.where((x) => x).length;
    return correctCount / _accuracyFlags.length;
  }
  
  /// Sample points from a path for efficient distance checking
  List<Offset> _samplePathPoints(Path path, {int sampleCount = 100}) {
    final points = <Offset>[];
    final pathMetrics = path.computeMetrics();
    
    for (final metric in pathMetrics) {
      final length = metric.length;
      final step = length / sampleCount;
      
      for (double distance = 0; distance <= length; distance += step) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          points.add(tangent.position);
        }
      }
    }
    
    return points;
  }
}
