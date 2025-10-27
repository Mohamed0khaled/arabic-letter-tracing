import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_parsing/path_parsing.dart';
import 'package:xml/xml.dart';

class SvgPathParser {
  /// Parse SVG from asset and return a Flutter Path
  static Future<Path> parseFromAsset(String assetPath) async {
    try {
      final svgString = await rootBundle.loadString(assetPath);
      return parseFromString(svgString);
    } catch (e) {
      debugPrint('Error loading SVG from $assetPath: $e');
      return Path(); // Return empty path on error
    }
  }
  
  /// Parse SVG string and extract path data
  static Path parseFromString(String svgString) {
    try {
      final document = XmlDocument.parse(svgString);
      
      // Find all path elements and combine them
      final pathElements = document.findAllElements('path');
      
      if (pathElements.isEmpty) {
        debugPrint('No path elements found in SVG');
        return Path();
      }
      
      final combinedPath = Path();
      
      for (final pathElement in pathElements) {
        final pathData = pathElement.getAttribute('d');
        if (pathData != null && pathData.isNotEmpty) {
          final singlePath = Path();
          final parser = _PathProxyImpl(singlePath);
          writeSvgPathDataToPath(pathData, parser);
          combinedPath.addPath(singlePath, Offset.zero);
        }
      }
      
      return combinedPath;
    } catch (e) {
      debugPrint('Error parsing SVG string: $e');
      return Path();
    }
  }
  
  /// Scale and center the path to fit within target size
  static Path scaleAndCenterPath(Path path, Size targetSize, {double padding = 40.0}) {
    final bounds = path.getBounds();
    
    if (bounds.width == 0 || bounds.height == 0) {
      return path;
    }
    
    // Calculate scale to fit within target size with padding
    final availableWidth = targetSize.width - (padding * 2);
    final availableHeight = targetSize.height - (padding * 2);
    
    final scaleX = availableWidth / bounds.width;
    final scaleY = availableHeight / bounds.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    
    // Calculate translation to center the path
    final scaledWidth = bounds.width * scale;
    final scaledHeight = bounds.height * scale;
    
    final translateX = (targetSize.width - scaledWidth) / 2 - bounds.left * scale;
    final translateY = (targetSize.height - scaledHeight) / 2 - bounds.top * scale;
    
    // Apply transformation
    final matrix = Matrix4.identity()
      ..translate(translateX, translateY)
      ..scale(scale);
    
    return path.transform(matrix.storage);
  }
}

/// Implementation of PathProxy for SVG path parsing
class _PathProxyImpl implements PathProxy {
  final Path path;
  
  _PathProxyImpl(this.path);
  
  @override
  void moveTo(double x, double y) {
    path.moveTo(x, y);
  }
  
  @override
  void lineTo(double x, double y) {
    path.lineTo(x, y);
  }
  
  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) {
    path.cubicTo(x1, y1, x2, y2, x3, y3);
  }
  
  @override
  void close() {
    path.close();
  }
}
