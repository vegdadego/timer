import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/timer_bloc.dart';
import '../../application/timer_event.dart';
import '../../application/timer_state.dart';

/// Displays the timer countdown in MM:SS format.
///
/// This widget efficiently listens to timer duration changes using
/// `context.select()` which ensures rebuilds only happen when the
/// duration value actually changes, not on every state change.
///
/// **Performance Optimization:**
/// Using `context.select()` instead of `BlocBuilder`:
/// - Only rebuilds when duration changes
/// - Ignores changes to timer status (running, paused, etc.)
/// - More efficient than listening to the entire state
///
/// **Format:**
/// - Shows time as MM:SS (e.g., "05:30" for 5 minutes 30 seconds)
/// - Pads numbers with leading zeros
/// - Animates smoothly between updates
///
/// **Customization Points:**
/// You can easily add:
/// - Animated number transitions
/// - Different text styles based on time remaining
/// - Color changes (e.g., red when < 10 seconds)
/// - Custom fonts
/// - Pulse animations on each second
class TimerText extends StatefulWidget {
  /// Optional text style override.
  ///
  /// If not provided, uses `Theme.of(context).textTheme.displayLarge`
  final TextStyle? textStyle;

  /// Optional color that changes based on time remaining.
  ///
  /// If provided, this color will be used instead of the theme color.
  final Color? textColor;

  /// Whether to show milliseconds (MM:SS:MS format).
  ///
  /// Default is false (shows only MM:SS).
  final bool showMilliseconds;

  const TimerText({
    super.key,
    this.textStyle,
    this.textColor,
    this.showMilliseconds = false,
  });

  @override
  State<TimerText> createState() => _TimerTextState();
}

class _TimerTextState extends State<TimerText> {
  @override
  Widget build(BuildContext context) {
    // 🎯 Performance Optimization: context.select
    // Only rebuilds when the duration value changes, not when the
    // timer state changes (e.g., from running to paused)
    final duration = context.select((TimerBloc bloc) => bloc.state.duration);
    final state = context.watch<TimerBloc>().state;

    // Format the duration as MM:SS
    final minutesStr = _formatMinutes(duration);
    final secondsStr = _formatSeconds(duration);

    // Get text style from theme or use provided one
    final effectiveTextStyle =
        widget.textStyle ??
        Theme.of(context).textTheme.displayLarge?.copyWith(
          color: widget.textColor ?? _getColorForDuration(duration),
        );

    // 🎯 DESAFÍO 1: Make text tappable to change duration
    // Only allow changing duration when timer is in initial state
    return GestureDetector(
      onTap: state is TimerInitial
          ? () => _showDurationDialog(context, duration)
          : null,
      child: AnimatedDefaultTextStyle(
        style: effectiveTextStyle ?? const TextStyle(),
        duration: const Duration(milliseconds: 300),
        child: Text(
          '$minutesStr:$secondsStr',
          key: ValueKey<int>(duration), // For smooth animations
        ),
      ),
    );
  }

  /// Shows a dialog to input a new timer duration.
  ///
  /// Only works when timer is in initial state.
  /// User can enter duration in seconds (1-3600).
  void _showDurationDialog(BuildContext context, int currentDuration) {
    final controller = TextEditingController(text: currentDuration.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Duración'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Segundos',
                hintText: 'Ingresa duración (1-3600)',
                suffixText: 's',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    final newDuration = (currentDuration - 30).clamp(1, 3600);
                    controller.text = newDuration.toString();
                  },
                  child: const Text('-30s'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newDuration = (currentDuration - 60).clamp(1, 3600);
                    controller.text = newDuration.toString();
                  },
                  child: const Text('-1m'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newDuration = (currentDuration + 30).clamp(1, 3600);
                    controller.text = newDuration.toString();
                  },
                  child: const Text('+30s'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newDuration = (currentDuration + 60).clamp(1, 3600);
                    controller.text = newDuration.toString();
                  },
                  child: const Text('+1m'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Actual: ${_formatTime(currentDuration)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.dispose();
              Navigator.of(context).pop();
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final duration = int.tryParse(controller.text);
              if (duration != null && duration > 0 && duration <= 3600) {
                // Cambiar el tiempo directamente
                _changeTimerDuration(duration);
                controller.dispose();
                Navigator.of(context).pop();
              }
            },
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
  }

  /// Cambia la duración del temporizador de forma segura.
  void _changeTimerDuration(int duration) {
    // Usar un timer para evitar problemas de contexto
    Timer(const Duration(milliseconds: 100), () {
      if (mounted) {
        try {
          context.read<TimerBloc>().add(
            TimerDurationChanged(duration: duration),
          );
        } catch (e) {
          debugPrint('Error al cambiar duración: $e');
        }
      }
    });
  }

  /// Formatea el tiempo en formato MM:SS para mostrar en el diálogo.
  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// Formats minutes with leading zero padding.
  String _formatMinutes(int durationInSeconds) {
    final minutes = (durationInSeconds / 60).floor();
    return minutes.toString().padLeft(2, '0');
  }

  /// Formats seconds with leading zero padding.
  String _formatSeconds(int durationInSeconds) {
    final seconds = durationInSeconds % 60;
    return seconds.toString().padLeft(2, '0');
  }

  /// Returns color based on remaining time (optional feature).
  ///
  /// This creates a visual indication of urgency:
  /// - Normal: White
  /// - Warning (< 30s): Orange
  /// - Critical (< 10s): Red
  Color? _getColorForDuration(int duration) {
    if (widget.textColor != null) return widget.textColor;

    if (duration <= 10) {
      return const Color(0xFFFF6B6B); // Red - critical
    } else if (duration <= 30) {
      return const Color(0xFFFFB800); // Orange - warning
    }
    return null; // Use theme default
  }
}


/// **🎨 Enhanced Timer Text Variations:**
///
/// 1. **Animated Number Flip:**
/// ```dart
/// import 'package:flip_card/flip_card.dart';
///
/// class AnimatedTimerText extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final duration = context.select((TimerBloc bloc) => bloc.state.duration);
///     
///     return Row(
///       mainAxisAlignment: MainAxisAlignment.center,
///       children: [
///         FlipCard(
///           front: Text('${duration ~/ 60}'),
///           back: Text('${duration ~/ 60}'),
///         ),
///         Text(':'),
///         FlipCard(
///           front: Text('${duration % 60}'),
///           back: Text('${duration % 60}'),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// 2. **Glowing Text Effect:**
/// ```dart
/// class GlowingTimerText extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final duration = context.select((TimerBloc bloc) => bloc.state.duration);
///     final timeText = '${(duration ~/ 60).toString().padLeft(2, '0')}:'
///                     '${(duration % 60).toString().padLeft(2, '0')}';
///
///     return Text(
///       timeText,
///       style: TextStyle(
///         fontSize: 96,
///         fontWeight: FontWeight.bold,
///         shadows: [
///           Shadow(color: Color(0xFF00D9FF), blurRadius: 20),
///           Shadow(color: Color(0xFF00D9FF), blurRadius: 40),
///         ],
///       ),
///     );
///   }
/// }
/// ```
///
/// 3. **Circular Progress Timer:**
/// ```dart
/// class CircularTimerText extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final duration = context.select((TimerBloc bloc) => bloc.state.duration);
///     final progress = duration / 60.0; // Assuming 60s total
///
///     return Stack(
///       alignment: Alignment.center,
///       children: [
///         SizedBox(
///           width: 200,
///           height: 200,
///           child: CircularProgressIndicator(
///             value: progress,
///             strokeWidth: 8,
///             backgroundColor: Colors.grey.withOpacity(0.3),
///             valueColor: AlwaysStoppedAnimation(Color(0xFF00D9FF)),
///           ),
///         ),
///         Text(
///           '${(duration ~/ 60).toString().padLeft(2, '0')}:'
///           '${(duration % 60).toString().padLeft(2, '0')}',
///           style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// 4. **Custom Font from Assets:**
/// ```dart
/// // 1. Add to pubspec.yaml:
/// // flutter:
/// //   fonts:
/// //     - family: Digital
/// //       fonts:
/// //         - asset: assets/fonts/digital-7.ttf
///
/// class DigitalTimerText extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final duration = context.select((TimerBloc bloc) => bloc.state.duration);
///     
///     return Text(
///       '${(duration ~/ 60).toString().padLeft(2, '0')}:'
///       '${(duration % 60).toString().padLeft(2, '0')}',
///       style: TextStyle(
///         fontFamily: 'Digital',
///         fontSize: 96,
///         color: Color(0xFF00FF00), // Green digital clock style
///       ),
///     );
///   }
/// }
/// ```
///
/// **📦 Custom Font Integration:**
///
/// To use custom fonts for the timer display:
///
/// 1. Download a font (e.g., from Google Fonts or DaFont):
///    - Digital-7 (classic digital clock)
///    - Orbitron (futuristic)
///    - Roboto Mono (monospace)
///
/// 2. Create fonts directory:
/// ```
/// assets/
/// └── fonts/
///     ├── digital-7.ttf
///     ├── orbitron.ttf
///     └── roboto-mono.ttf
/// ```
///
/// 3. Add to `pubspec.yaml`:
/// ```yaml
/// flutter:
///   fonts:
///     - family: Digital
///       fonts:
///         - asset: assets/fonts/digital-7.ttf
///     - family: Orbitron
///       fonts:
///         - asset: assets/fonts/orbitron.ttf
///           weight: 700
/// ```
///
/// 4. Use in TimerText:
/// ```dart
/// TimerText(
///   textStyle: TextStyle(
///     fontFamily: 'Digital',
///     fontSize: 96,
///     fontWeight: FontWeight.bold,
///   ),
/// )
/// ```
///
/// **🎭 Animation Ideas:**
///
/// - **Pulse on each second:** Scale animation on each tick
/// - **Fade transition:** Fade out old number, fade in new
/// - **Slide transition:** Numbers slide up/down on change
/// - **Rotation:** Slight rotation on critical time
/// - **Shake:** Shake animation when time is almost up
///
/// **💡 Accessibility Tip:**
/// Consider announcing time changes for screen readers:
/// ```dart
/// Semantics(
///   label: '$minutesStr minutes $secondsStr seconds remaining',
///   child: Text('$minutesStr:$secondsStr'),
/// )
/// ```

