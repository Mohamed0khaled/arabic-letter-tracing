import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class TracingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TracingInitial extends TracingState {}

class TracingInProgress extends TracingState {
  final List<Path> allPaths; // Multiple separate paths (one per stroke)
  final List<Offset> points;
  final List<bool> accuracyFlags; // true = correct, false = incorrect
  final double overallAccuracy; // 0.0 to 1.0
  final int correctPoints;
  final int incorrectPoints;
  
  TracingInProgress(
    this.allPaths, {
    this.points = const [],
    this.accuracyFlags = const [],
    this.overallAccuracy = 0.0,
    this.correctPoints = 0,
    this.incorrectPoints = 0,
  });
  
  @override
  List<Object?> get props => [
    allPaths,
    points,
    accuracyFlags,
    overallAccuracy,
    correctPoints,
    incorrectPoints,
  ];
}

class TracingCompleted extends TracingState {
  final List<Path> allPaths; // All separate paths
  final List<Offset> points;
  final double accuracy; // 0.0 to 1.0
  final int correctPoints;
  final int incorrectPoints;
  final bool isPassed; // true if accuracy >= threshold
  final DateTime completedAt;
  
  TracingCompleted({
    required this.allPaths,
    required this.points,
    required this.accuracy,
    required this.correctPoints,
    required this.incorrectPoints,
    required this.isPassed,
  }) : completedAt = DateTime.now();
  
  @override
  List<Object?> get props => [
    allPaths,
    points,
    accuracy,
    correctPoints,
    incorrectPoints,
    isPassed,
    completedAt,
  ];
}
