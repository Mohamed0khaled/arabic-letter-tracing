# Arabic Letter Tracing App (Proof of Concept)

A Flutter application for testing Arabic letter tracing functionality using SVG paths and BLoC state management.

## Features

- **Single Screen App**: TracingScreen displays Arabic letters for tracing practice
- **SVG Support**: Loads Arabic letter paths from SVG files
- **State Management**: Uses flutter_bloc (Cubit) to manage drawing states:
  - `TracingInitial` - Before user starts drawing
  - `TracingInProgress` - While user is drawing
  - `TracingCompleted` - After user finishes drawing
- **Interactive Drawing**: Touch-based drawing using GestureDetector and CustomPainter
- **Visual Feedback**: 
  - Letter path displayed in light gray
  - User's stroke painted in blue
  - Real-time state updates shown at bottom
- **Multiple SVG Files**: Switch between test.svg, testa.svg, and testo.svg

## Dependencies

- `flutter_bloc: ^9.1.1` - State management
- `flutter_svg: ^2.2.1` - SVG rendering support
- `path_parsing: ^1.1.0` - SVG path parsing
- `equatable: ^2.0.5` - Value equality for state management

## Project Structure

```
lib/
  ├── main.dart                    # App entry point
  ├── screens/
  │   └── tracing_screen.dart     # Main tracing screen with SVG loading
  ├── cubit/
  │   ├── tracing_cubit.dart      # State management logic
  │   └── tracing_state.dart      # State definitions
  └── widgets/
      └── tracing_painter.dart    # Custom painter for drawing

assets/
  └── letters/
      ├── test.svg                 # Sample SVG 1
      ├── testa.svg                # Sample SVG 2
      └── testo.svg                # Sample SVG 3
```

## How It Works

1. **SVG Loading**: The app loads SVG files from `assets/letters/` directory
2. **Path Extraction**: Extracts the path data from SVG and scales it for display
3. **Drawing**: User can draw on top of the letter path using touch input
4. **State Updates**: 
   - Touch start → `TracingInProgress`
   - Touch move → Updates current path
   - Touch end → `TracingCompleted`
5. **Reset**: Tap refresh icon to clear drawing and return to `TracingInitial`

## Running the App

```bash
# Get dependencies
flutter pub get

# Run on connected device or emulator
flutter run
```

## Usage

1. Launch the app to see the first SVG letter in light gray
2. Draw on the screen with your finger to trace the letter (blue stroke)
3. Watch the state indicator at the bottom update in real-time
4. Tap the refresh icon (top right) to clear your drawing
5. Tap the change icon to switch between different SVG files

## Future Enhancements

This is a proof-of-concept. Potential additions:
- Accuracy scoring by comparing user path to letter path
- Multiple letter support with navigation
- Progress tracking across letters
- Animation showing correct stroke order
- Haptic feedback during tracing

## Technical Notes

- Custom `PathProxyImpl` class implements path parsing from SVG data
- SVG paths are scaled and centered for consistent display
- Cubit pattern provides clean separation between UI and business logic
- Real-time path updates during drawing for smooth user experience

