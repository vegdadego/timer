import 'package:flutter/material.dart';
import 'package:wave/config.dart';
import 'package:wave/wave.dart';

/// Custom animated waves widget for creating fluid background animations.
///
/// This widget creates a visually appealing animated wave effect using
/// multiple gradient layers with different speeds and heights.
///
/// **Customization Points:**
/// - Adjust [waveColors] to match your brand colors
/// - Modify [durations] to change animation speed (higher = slower)
/// - Change [heightPercentages] to control wave amplitude
/// - Use [backgroundColor] to set the base color behind waves
///
/// **Animation Performance:**
/// The wave animation runs continuously and uses hardware acceleration.
/// For better performance on lower-end devices, consider:
/// - Reducing the number of gradient layers
/// - Increasing duration values (slower = less CPU)
/// - Using simpler colors (solid instead of gradients)
class CustomWaves extends StatelessWidget {
  /// Background color behind the waves.
  final Color backgroundColor;

  /// List of color pairs for each wave layer (gradient start and end).
  ///
  /// Each inner list should contain exactly 2 colors for gradient.
  /// More layers = more complex animation but potentially slower performance.
  ///
  /// Example:
  /// ```dart
  /// [
  ///   [Colors.blue.shade200, Colors.blue.shade400],  // Top wave
  ///   [Colors.cyan.shade300, Colors.cyan.shade500],  // Middle wave
  ///   [Colors.teal.shade400, Colors.teal.shade600],  // Bottom wave
  /// ]
  /// ```
  final List<List<Color>> waveColors;

  /// Duration in milliseconds for each wave layer animation.
  ///
  /// Higher values create slower, more calming animations.
  /// Lower values create faster, more energetic animations.
  ///
  /// Recommended range: 5000-30000 ms
  final List<int> durations;

  /// Height of each wave as a percentage of total widget height.
  ///
  /// Values should be between 0.0 and 1.0
  /// Smaller values create subtle waves
  /// Larger values create dramatic waves
  ///
  /// Example: [0.03, 0.06, 0.09] = 3%, 6%, 9% of screen height
  final List<double> heightPercentages;

  /// Amplitude of the wave oscillation.
  ///
  /// Higher values create more pronounced wave curves.
  /// Recommended range: 0-50
  final double waveAmplitude;

  /// Creates a custom waves widget with default Material 3 inspired colors.
  const CustomWaves({
    super.key,
    this.backgroundColor = const Color(0xFF0F0F1E),
    this.waveColors = const [
      [Color(0x4D2D2D44), Color(0x3300D9FF)],
      [Color(0x3300D9FF), Color(0x332D2D44)],
      [Color(0x262D2D44), Color(0x1A00D9FF)],
    ],
    this.durations = const [19440, 10800, 6000],
    this.heightPercentages = const [0.03, 0.05, 0.07],
    this.waveAmplitude = 25,
  });

  @override
  Widget build(BuildContext context) {
    // Runtime validation of list lengths
    assert(
      waveColors.length == durations.length &&
          waveColors.length == heightPercentages.length,
      'waveColors, durations, and heightPercentages must have the same length',
    );

    return Container(
      color: backgroundColor,
      child: WaveWidget(
        config: CustomConfig(
          gradients: waveColors,
          durations: durations,
          heightPercentages: heightPercentages,
          gradientBegin: Alignment.bottomLeft,
          gradientEnd: Alignment.topRight,
        ),
        waveAmplitude: waveAmplitude,
        size: const Size(double.infinity, double.infinity),
      ),
    );
  }
}

/// Predefined wave configurations for common use cases.
///
/// **Usage:**
/// ```dart
/// CustomWaves.calm()      // Slow, subtle animation
/// CustomWaves.energetic() // Fast, dramatic animation
/// CustomWaves.minimal()   // Very subtle, minimalist
/// ```
extension WavePresets on CustomWaves {
  /// Creates calm, slow-moving waves perfect for meditation or focus apps.
  static CustomWaves calm() {
    return const CustomWaves(
      durations: [30000, 25000, 20000], // Very slow
      heightPercentages: [0.02, 0.03, 0.04], // Subtle
      waveAmplitude: 15, // Gentle curves
    );
  }

  /// Creates energetic, fast-moving waves for dynamic, active interfaces.
  static CustomWaves energetic() {
    return const CustomWaves(
      durations: [8000, 6000, 4000], // Fast
      heightPercentages: [0.06, 0.09, 0.12], // Dramatic
      waveAmplitude: 40, // Strong curves
    );
  }

  /// Creates minimal, barely-there waves for professional, clean interfaces.
  static CustomWaves minimal() {
    return const CustomWaves(
      durations: [25000, 20000, 15000], // Slow
      heightPercentages: [0.01, 0.015, 0.02], // Very subtle
      waveAmplitude: 10, // Barely visible curves
      waveColors: [
        [Color(0x1A2D2D44), Color(0x1400D9FF)],
        [Color(0x1400D9FF), Color(0x1A2D2D44)],
        [Color(0x0F2D2D44), Color(0x0A00D9FF)],
      ],
    );
  }
}

/// **🎨 Customization Guide:**
///
/// 1. **Change Wave Colors:**
///    ```dart
///    CustomWaves(
///      waveColors: [
///        [Colors.purple.shade200, Colors.purple.shade400],
///        [Colors.pink.shade300, Colors.pink.shade500],
///      ],
///    )
///    ```
///
/// 2. **Adjust Animation Speed:**
///    ```dart
///    CustomWaves(
///      durations: [15000, 12000, 9000], // Slower
///      // or
///      durations: [5000, 4000, 3000],   // Faster
///    )
///    ```
///
/// 3. **Control Wave Height:**
///    ```dart
///    CustomWaves(
///      heightPercentages: [0.1, 0.15, 0.2], // Taller waves
///      // or
///      heightPercentages: [0.01, 0.02, 0.03], // Shorter waves
///    )
///    ```
///
/// 4. **Change Wave Curvature:**
///    ```dart
///    CustomWaves(
///      waveAmplitude: 50, // More curved
///      // or
///      waveAmplitude: 10, // Less curved
///    )
///    ```
///
/// **🖼️ Alternative Background Options:**
///
/// Instead of animated waves, you could use:
/// - Static gradient: `Container(decoration: BoxDecoration(gradient: ...))`
/// - Image: `Image.asset('assets/backgrounds/timer_bg.png')`
/// - Lottie animation: `Lottie.asset('assets/animations/background.json')`
/// - Custom painter: Create your own with `CustomPaint`
/// - Shader effects: Use `ShaderMask` for advanced effects
///
/// **📁 Asset Integration Points:**
///
/// To use custom images or animations instead of waves:
/// 1. Add assets to `pubspec.yaml`:
///    ```yaml
///    flutter:
///      assets:
///        - assets/images/
///        - assets/animations/
///    ```
///
/// 2. Replace wave widget:
///    ```dart
///    Image.asset(
///      'assets/images/background.png',
///      fit: BoxFit.cover,
///    )
///    ```
///
/// 3. For animated backgrounds:
///    ```dart
///    Lottie.asset(
///      'assets/animations/background.json',
///      fit: BoxFit.cover,
///    )
///    ```
