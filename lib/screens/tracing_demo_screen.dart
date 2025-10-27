import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/letter_form.dart';
import '../widgets/arabic_letter_tracing.dart';
import '../cubit/tracing_cubit.dart';

class TracingDemoScreen extends StatefulWidget {
  const TracingDemoScreen({Key? key}) : super(key: key);

  @override
  State<TracingDemoScreen> createState() => _TracingDemoScreenState();
}

class _TracingDemoScreenState extends State<TracingDemoScreen> {
  LetterForm _currentForm = LetterForm.mid; // Start with mid form as requested by client
  final String _letter = 'j'; // Letter ج (jim)
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'حروف نور - Arabic Letter Tracing',
          style: TextStyle(fontSize: 18),
        ),
        backgroundColor: Colors.teal[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
            tooltip: 'Info',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with letter info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal[700]!, Colors.teal[500]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'ج',
                  style: TextStyle(
                    fontSize: 80,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Letter Jim (ج) - ${_currentForm.displayName}',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Form selector buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: LetterForm.values.map((form) {
                final isSelected = form == _currentForm;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _currentForm = form;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected 
                            ? form.displayColor 
                            : Colors.grey[300],
                        foregroundColor: isSelected 
                            ? Colors.white 
                            : Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: isSelected ? 8 : 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getFormIcon(form),
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            form.assetSuffix.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Tracing canvas
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Background pattern
                    CustomPaint(
                      painter: _GridPainter(),
                      child: Container(),
                    ),
                    // Tracing widget
                    ArabicLetterTracingWidget(
                      key: ValueKey('${_letter}_$_currentForm'),
                      letter: _letter,
                      form: _currentForm,
                      tracingColor: Colors.grey[400]!,
                      correctColor: Colors.green,
                      incorrectColor: Colors.red,
                      strokeWidth: 6.0,
                      tolerance: 40.0, // 40 pixels tolerance
                      passThreshold: 0.7, // 70% accuracy to pass
                      showAccuracyColors: true,
                      showParticles: false,
                      onComplete: () {
                        // Completion feedback is now handled by widget
                      },
                      onAccuracyChanged: (accuracy) {
                        // Optional: Update UI with real-time accuracy
                        debugPrint('Accuracy: ${(accuracy * 100).toStringAsFixed(1)}%');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Status and controls
          _buildStatusBar(),
        ],
      ),
    );
  }
  
  IconData _getFormIcon(LetterForm form) {
    switch (form) {
      case LetterForm.isolated:
        return Icons.circle_outlined;
      case LetterForm.start:
        return Icons.play_arrow;
      case LetterForm.mid:
        return Icons.more_horiz;
      case LetterForm.end:
        return Icons.stop;
    }
  }
  
  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: Icons.refresh,
            label: 'Reset',
            color: Colors.orange,
            onPressed: () {
              // Access the TracingCubit through the widget's context
              final tracingWidget = context.findAncestorStateOfType<State<ArabicLetterTracingWidget>>();
              if (tracingWidget != null && tracingWidget.context.mounted) {
                tracingWidget.context.read<TracingCubit>().reset();
              }
              
              // Force rebuild to show clean slate
              setState(() {
                _currentForm = _currentForm;
              });
            },
          ),
          _buildControlButton(
            icon: Icons.navigate_next,
            label: 'Next Form',
            color: Colors.blue,
            onPressed: () {
              setState(() {
                final currentIndex = LetterForm.values.indexOf(_currentForm);
                _currentForm = LetterForm.values[(currentIndex + 1) % LetterForm.values.length];
              });
            },
          ),
          _buildControlButton(
            icon: Icons.navigate_before,
            label: 'Previous',
            color: Colors.purple,
            onPressed: () {
              setState(() {
                final currentIndex = LetterForm.values.indexOf(_currentForm);
                _currentForm = LetterForm.values[(currentIndex - 1 + LetterForm.values.length) % LetterForm.values.length];
              });
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
    );
  }
  
  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info, color: Colors.teal),
            SizedBox(width: 12),
            Text('About This Demo'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Arabic Letter Tracing Widget',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              const Text(
                'This is a test implementation for the "حروف نور" app.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              _buildInfoRow('Letter:', 'ج (Jim)'),
              _buildInfoRow('Forms:', '4 (Isolated, Start, Mid, End)'),
              _buildInfoRow('Technology:', 'Flutter + BLoC'),
              _buildInfoRow('SVG Support:', 'Yes (flutter_svg)'),
              const SizedBox(height: 16),
              const Text(
                'Features:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildFeatureItem('✓ Interactive touch tracing'),
              _buildFeatureItem('✓ Switch between letter forms'),
              _buildFeatureItem('✓ Visual feedback and animations'),
              _buildFeatureItem('✓ Reset and navigation controls'),
              _buildFeatureItem('✓ Responsive design'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}

/// Custom painter for grid background
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.05)
      ..strokeWidth = 1;
    
    const spacing = 40.0;
    
    // Draw vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Draw horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}
