import 'package:flutter/material.dart';

/// Enum representing the four forms of Arabic letters
enum LetterForm {
  isolated,  // حرف منفرد (only)
  start,     // حرف أول (beginning)
  mid,       // حرف وسط (middle)
  end        // حرف أخير (final)
}

extension LetterFormExtension on LetterForm {
  String get displayName {
    switch (this) {
      case LetterForm.isolated:
        return 'Isolated (منفرد)';
      case LetterForm.start:
        return 'Start (أول)';
      case LetterForm.mid:
        return 'Mid (وسط)';
      case LetterForm.end:
        return 'End (أخير)';
    }
  }

  String get assetSuffix {
    switch (this) {
      case LetterForm.isolated:
        return 'only';
      case LetterForm.start:
        return 'beginning';
      case LetterForm.mid:
        return 'mid';
      case LetterForm.end:
        return 'final';
    }
  }

  Color get displayColor {
    switch (this) {
      case LetterForm.isolated:
        return Colors.purple;
      case LetterForm.start:
        return Colors.green;
      case LetterForm.mid:
        return Colors.orange;
      case LetterForm.end:
        return Colors.red;
    }
  }
}
