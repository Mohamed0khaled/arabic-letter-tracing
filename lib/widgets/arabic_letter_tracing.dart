import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../cubit/tracing_cubit.dart';
import '../cubit/tracing_state.dart';
import '../models/letter_form.dart';
import '../utils/svg_path_parser.dart';
import 'tracing_painter.dart';

class ArabicLetterTracingWidget extends StatefulWidget {
  final String letter;
  final LetterForm form;
  final Color tracingColor;
  final Color correctColor;
  final Color incorrectColor;
  final double strokeWidth;
  final double tolerance;
  final double passThreshold;
  final bool showAccuracyColors;
  final bool showParticles;
  final Duration completionDelay;
  final VoidCallback? onComplete;
  final Function(double accuracy)? onAccuracyChanged;
  
  const ArabicLetterTracingWidget({
    Key? key,
    required this.letter,
    this.form = LetterForm.isolated,
    this.tracingColor = Colors.grey,
    this.correctColor = Colors.green,
    this.incorrectColor = Colors.red,
    this.strokeWidth = 5.0,
    this.tolerance = 40.0,
    this.passThreshold = 0.7,
    this.showAccuracyColors = true,
    this.showParticles = false,
    this.completionDelay = const Duration(seconds: 3),
    this.onComplete,
    this.onAccuracyChanged,
  }) : super(key: key);

  @override
  State<ArabicLetterTracingWidget> createState() => _ArabicLetterTracingWidgetState();
}

class _ArabicLetterTracingWidgetState extends State<ArabicLetterTracingWidget> 
    with SingleTickerProviderStateMixin {
  Path? _letterPath;
  bool _isLoading = true;
  late AnimationController _animationController;
  TracingCubit? _cubit;
  Timer? _completionTimer;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _loadLetterPath();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _completionTimer?.cancel();
    super.dispose();
  }
  
  @override
  void didUpdateWidget(ArabicLetterTracingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letter != widget.letter || oldWidget.form != widget.form) {
      _loadLetterPath();
    }
  }
  
  Future<void> _loadLetterPath() async {
    setState(() => _isLoading = true);
    
    final assetPath = _getAssetPath();
    debugPrint('Loading SVG from: $assetPath');
    
    final path = await SvgPathParser.parseFromAsset(assetPath);
    
    // Wait for the widget to be built to get the actual size
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final size = MediaQuery.of(context).size;
        final scaledPath = SvgPathParser.scaleAndCenterPath(
          path,
          Size(size.width, size.height * 0.4),
        );
        
        setState(() {
          _letterPath = scaledPath;
          _isLoading = false;
        });
        
        // Initialize cubit with letter path if already created
        if (_cubit != null) {
          _cubit!.setLetterPath(scaledPath, tolerance: widget.tolerance);
          _cubit!.setPassThreshold(widget.passThreshold);
        }
      }
    });
  }
  
  String _getAssetPath() {
    final formSuffix = widget.form.assetSuffix;
    return 'assets/letters/${widget.letter}_$formSuffix.svg';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    return BlocProvider(
      create: (context) {
        _cubit = TracingCubit();
        if (_letterPath != null) {
          _cubit!.setLetterPath(_letterPath!, tolerance: widget.tolerance);
          _cubit!.setPassThreshold(widget.passThreshold);
        }
        return _cubit!;
      },
      child: BlocConsumer<TracingCubit, TracingState>(
        listener: (context, state) {
          if (state is TracingCompleted) {
            _showCompletionFeedback(context, state);
            widget.onComplete?.call();
          }
          
          // Report accuracy changes
          if (state is TracingInProgress && widget.onAccuracyChanged != null) {
            widget.onAccuracyChanged!(state.overallAccuracy);
          }
        },
        builder: (context, state) {
          return RepaintBoundary(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) {
                // Cancel any pending completion timer
                _completionTimer?.cancel();
                context.read<TracingCubit>().startTracing(details.localPosition);
              },
              onPanUpdate: (details) {
                // Cancel timer while actively drawing
                _completionTimer?.cancel();
                context.read<TracingCubit>().updateTracing(details.localPosition);
              },
              onPanEnd: (_) {
                // Save current stroke before starting timer
                context.read<TracingCubit>().continueTracing();
                
                // Start timer when user lifts finger (allows multi-stroke letters)
                _completionTimer?.cancel();
                _completionTimer = Timer(widget.completionDelay, () {
                  if (mounted) {
                    context.read<TracingCubit>().endTracing();
                  }
                });
              },
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: TracingPainter(
                      letterPath: _letterPath,
                      userPaths: state is TracingInProgress 
                          ? state.allPaths 
                          : state is TracingCompleted 
                              ? state.allPaths 
                              : null,
                      userPoints: state is TracingInProgress
                          ? state.points
                          : state is TracingCompleted
                              ? state.points
                              : null,
                      accuracyFlags: state is TracingInProgress
                          ? state.accuracyFlags
                          : null,
                      tracingColor: widget.tracingColor,
                      correctColor: widget.correctColor,
                      incorrectColor: widget.incorrectColor,
                      strokeWidth: widget.strokeWidth,
                      showAccuracyColors: widget.showAccuracyColors,
                      showParticles: widget.showParticles,
                      animationValue: _animationController.value,
                    ),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
  
  void _showCompletionFeedback(BuildContext context, TracingCompleted state) {
    final accuracy = (state.accuracy * 100).toStringAsFixed(0);
    final message = state.isPassed
        ? '🎉 Excellent! $accuracy% accuracy!'
        : '💪 Try again! $accuracy% accuracy';
    
    final color = state.isPassed ? Colors.green : Colors.orange;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              state.isPassed ? Icons.check_circle : Icons.refresh,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Correct: ${state.correctPoints} | Incorrect: ${state.incorrectPoints}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
