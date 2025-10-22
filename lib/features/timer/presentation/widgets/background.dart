import 'package:flutter/material.dart';

import 'custom_waves.dart';

/// Background widget that provides the animated backdrop for the timer screen.
///
/// This widget wraps [CustomWaves] and provides a clean interface for
/// displaying an animated background. It fills the entire available space
/// and positions itself behind other content.
///
/// **Usage:**
/// ```dart
/// Stack(
///   children: [
///     const Background(),  // Behind everything
///     YourContent(),        // On top
///   ],
/// )
/// ```
///
/// **Customization:**
/// To use a different background style:
/// 1. Change the wave preset: `CustomWaves.calm()`, `CustomWaves.energetic()`
/// 2. Use custom colors: Pass custom `CustomWaves` with your colors
/// 3. Replace with image: Use `Image.asset()` instead of waves
/// 4. Use gradient: Use `Container` with `BoxDecoration.gradient`
class Background extends StatelessWidget {
  /// The wave configuration to use for the background animation.
  ///
  /// Defaults to the standard [CustomWaves] configuration.
  /// You can pass different presets or custom configurations:
  ///
  /// Examples:
  /// ```dart
  /// Background(waves: CustomWaves.calm())
  /// Background(waves: CustomWaves.minimal())
  /// Background(waves: CustomWaves(
  ///   waveColors: [[Colors.blue, Colors.cyan]],
  /// ))
  /// ```
  final CustomWaves? waves;

  /// Creates a background widget with animated waves.
  const Background({super.key, this.waves});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(child: waves ?? const CustomWaves());
  }
}

/// **🎨 Alternative Background Implementations:**
///
/// 1. **Static Gradient Background:**
/// ```dart
/// class Background extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Positioned.fill(
///       child: Container(
///         decoration: const BoxDecoration(
///           gradient: LinearGradient(
///             begin: Alignment.topLeft,
///             end: Alignment.bottomRight,
///             colors: [
///               Color(0xFF0F0F1E),
///               Color(0xFF1E1E2C),
///               Color(0xFF2D2D44),
///             ],
///           ),
///         ),
///       ),
///     );
///   }
/// }
/// ```
///
/// 2. **Image Background:**
/// ```dart
/// class Background extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Positioned.fill(
///       child: Image.asset(
///         'assets/images/timer_background.png',
///         fit: BoxFit.cover,
///       ),
///     );
///   }
/// }
/// ```
///
/// 3. **Lottie Animation Background:**
/// ```dart
/// import 'package:lottie/lottie.dart';
///
/// class Background extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Positioned.fill(
///       child: Lottie.asset(
///         'assets/animations/space_background.json',
///         fit: BoxFit.cover,
///       ),
///     );
///   }
/// }
/// ```
///
/// 4. **Particle Animation Background:**
/// ```dart
/// import 'package:particles_flutter/particles_flutter.dart';
///
/// class Background extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Positioned.fill(
///       child: CircularParticle(
///         numberOfParticles: 50,
///         speedOfParticles: 1.5,
///         particleColor: Colors.white.withOpacity(0.3),
///         awayRadius: 80,
///         onTapAnimation: true,
///         isRandSize: true,
///         isRandomColor: false,
///       ),
///     );
///   }
/// }
/// ```
///
/// **📁 Assets Setup for Custom Backgrounds:**
///
/// 1. Add to `pubspec.yaml`:
/// ```yaml
/// flutter:
///   assets:
///     - assets/images/timer_background.png
///     - assets/animations/space_background.json
///     - assets/lottie/particles.json
/// ```
///
/// 2. Create folder structure:
/// ```
/// assets/
/// ├── images/
/// │   ├── timer_background.png
/// │   ├── timer_background_2x.png  # For high-DPI screens
/// │   └── timer_background_3x.png
/// ├── animations/
/// │   └── space_background.json
/// └── lottie/
///     └── particles.json
/// ```
///
/// 3. Replace the widget above with your preferred implementation
///
/// **🎭 Performance Considerations:**
///
/// - Animated waves: Moderate CPU usage, works well on most devices
/// - Lottie animations: Can be CPU-intensive, test on target devices
/// - Static images: Best performance, no animation overhead
/// - Particles: CPU-intensive, use sparingly on lower-end devices
/// - Gradients: Excellent performance, no animation
///
/// **💡 Recommendation:**
/// For production apps, provide a settings option to disable animations
/// for users with lower-end devices or battery concerns.
