import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../application/timer_bloc.dart';
import '../../application/timer_event.dart';
import '../../application/timer_state.dart';

/// Action buttons that adapt based on the current timer state.
///
/// This widget displays different button combinations depending on whether
/// the timer is initial, running, paused, or completed. It uses [BlocBuilder]
/// with [buildWhen] to optimize rebuilds.
///
/// **Button States:**
/// - Initial: [START] button
/// - Running: [PAUSE] and [RESET] buttons
/// - Paused: [RESUME] and [RESET] buttons
/// - Complete: [RESTART] button
///
/// **Performance Optimization:**
/// Uses `buildWhen` to only rebuild when necessary:
/// - Rebuilds on state type changes (Initial → Running → Paused → Complete)
/// - Does NOT rebuild when duration changes within the same state
///
/// **Material 3 Design:**
/// - Extended FABs for primary actions
/// - Regular FABs for secondary actions
/// - Consistent spacing and alignment
/// - Elevated button style with theme colors
class ActionsButtons extends StatelessWidget {
  /// Optional spacing between buttons.
  final double spacing;

  /// Optional custom button size for regular FABs.
  final double? buttonSize;

  const ActionsButtons({super.key, this.spacing = 16.0, this.buttonSize});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      // 🎯 Performance: Only rebuild when state TYPE changes
      // Not when duration changes within the same state type
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _buildButtonsForState(context, state),
          ),
        );
      },
    );
  }

  /// Builds appropriate buttons based on current timer state.
  ///
  /// Uses Dart 3 pattern matching for clean, type-safe state handling.
  ///
  /// **DESAFÍO 4**: Added LAP button for running state.
  List<Widget> _buildButtonsForState(BuildContext context, TimerState state) {
    return switch (state) {
      TimerInitial() => [_StartButton(duration: state.duration)],
      TimerRunInProgress() => [
        _PauseButton(size: buttonSize),
        SizedBox(width: spacing),
        _LapButton(size: buttonSize),
        SizedBox(width: spacing),
        _ResetButton(size: buttonSize),
      ],
      TimerRunPause() => [
        _ResumeButton(size: buttonSize),
        SizedBox(width: spacing),
        _ResetButton(size: buttonSize),
      ],
      TimerRunComplete() => [_RestartButton()],
    };
  }
}

// ============================================================================
// Private Button Widgets
// ============================================================================
// These are private to keep the API clean and prevent external instantiation

/// Start button - Displayed in initial state.
class _StartButton extends StatelessWidget {
  final int duration;

  const _StartButton({required this.duration});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () =>
          context.read<TimerBloc>().add(TimerStarted(duration: duration)),
      heroTag: 'start_button',
      backgroundColor: AppTheme.successColor,
      foregroundColor: AppTheme.primaryColor,
      icon: const Icon(Icons.play_arrow),
      label: const Text('START'),
    );
  }
}

/// Pause button - Displayed when timer is running.
class _PauseButton extends StatelessWidget {
  final double? size;

  const _PauseButton({this.size});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.read<TimerBloc>().add(const TimerPaused()),
      heroTag: 'pause_button',
      backgroundColor: AppTheme.pauseColor,
      foregroundColor: AppTheme.primaryColor,
      child: const Icon(Icons.pause),
    );
  }
}

/// Resume button - Displayed when timer is paused.
class _ResumeButton extends StatelessWidget {
  final double? size;

  const _ResumeButton({this.size});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.read<TimerBloc>().add(const TimerResumed()),
      heroTag: 'resume_button',
      backgroundColor: AppTheme.successColor,
      foregroundColor: AppTheme.primaryColor,
      child: const Icon(Icons.play_arrow),
    );
  }
}

/// Reset button - Displayed when timer is running or paused.
class _ResetButton extends StatelessWidget {
  final double? size;

  const _ResetButton({this.size});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
      heroTag: 'reset_button',
      backgroundColor: AppTheme.errorColor,
      foregroundColor: Colors.white,
      child: const Icon(Icons.replay),
    );
  }
}

/// Restart button - Displayed when timer is complete.
class _RestartButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () =>
          context.read<TimerBloc>().add(const TimerStarted(duration: 60)),
      heroTag: 'restart_button',
      backgroundColor: AppTheme.successColor,
      foregroundColor: AppTheme.primaryColor,
      icon: const Icon(Icons.replay),
      label: const Text('RESTART'),
    );
  }
}

/// Lap button - Displayed when timer is running.
///
/// **DESAFÍO 4**: Records current time as a lap.
class _LapButton extends StatelessWidget {
  final double? size;

  const _LapButton({this.size});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.read<TimerBloc>().add(const TimerLapAdded()),
      heroTag: 'lap_button',
      backgroundColor: const Color(0xFF6C63FF), // Purple
      foregroundColor: Colors.white,
      child: const Icon(Icons.flag),
    );
  }
}

/// **🎨 Alternative Button Designs:**
///
/// 1. **Glassmorphism Style:**
/// ```dart
/// ClipRRect(
///   borderRadius: BorderRadius.circular(30),
///   child: BackdropFilter(
///     filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
///     child: Container(
///       padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
///       decoration: BoxDecoration(
///         color: Colors.white.withOpacity(0.1),
///         borderRadius: BorderRadius.circular(30),
///         border: Border.all(color: Colors.white.withOpacity(0.2)),
///       ),
///       child: Text('START'),
///     ),
///   ),
/// )
/// ```
///
/// 2. **Animated Button with Scale Effect:**
/// ```dart
/// class AnimatedActionButton extends StatefulWidget {
///   @override
///   State<AnimatedActionButton> createState() => _AnimatedActionButtonState();
/// }
///
/// class _AnimatedActionButtonState extends State<AnimatedActionButton>
///     with SingleTickerProviderStateMixin {
///   late AnimationController _controller;
///   late Animation<double> _scale;
///
///   @override
///   void initState() {
///     super.initState();
///     _controller = AnimationController(
///       vsync: this,
///       duration: Duration(milliseconds: 200),
///     );
///     _scale = Tween<double>(begin: 1.0, end: 0.95).animate(_controller);
///   }
///
///   @override
///   Widget build(BuildContext context) {
///     return GestureDetector(
///       onTapDown: (_) => _controller.forward(),
///       onTapUp: (_) => _controller.reverse(),
///       onTapCancel: () => _controller.reverse(),
///       child: ScaleTransition(
///         scale: _scale,
///         child: FloatingActionButton(...),
///       ),
///     );
///   }
/// }
/// ```
///
/// 3. **Neumorphic Style:**
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     color: Color(0xFF1E1E2C),
///     borderRadius: BorderRadius.circular(50),
///     boxShadow: [
///       BoxShadow(
///         color: Colors.black.withOpacity(0.5),
///         offset: Offset(8, 8),
///         blurRadius: 15,
///       ),
///       BoxShadow(
///         color: Colors.white.withOpacity(0.05),
///         offset: Offset(-8, -8),
///         blurRadius: 15,
///       ),
///     ],
///   ),
///   child: Material(
///     color: Colors.transparent,
///     child: InkWell(
///       onTap: () {},
///       borderRadius: BorderRadius.circular(50),
///       child: Padding(
///         padding: EdgeInsets.all(20),
///         child: Icon(Icons.play_arrow),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// 4. **Icon Buttons with Custom Assets:**
/// ```dart
/// // 1. Add to pubspec.yaml:
/// // flutter:
/// //   assets:
/// //     - assets/icons/play.png
/// //     - assets/icons/pause.png
/// //     - assets/icons/reset.png
///
/// IconButton(
///   icon: Image.asset('assets/icons/play.png', width: 32, height: 32),
///   onPressed: () {},
///   iconSize: 64,
/// )
/// ```
///
/// **📁 Custom Icon Assets:**
///
/// To use custom icons instead of Material icons:
///
/// 1. Create icons directory:
/// ```
/// assets/
/// └── icons/
///     ├── play.png (or .svg)
///     ├── pause.png
///     ├── reset.png
///     └── restart.png
/// ```
///
/// 2. For SVG icons (recommended for scalability):
/// ```dart
/// import 'package:flutter_svg/flutter_svg.dart';
///
/// FloatingActionButton(
///   child: SvgPicture.asset(
///     'assets/icons/play.svg',
///     width: 24,
///     height: 24,
///   ),
/// )
/// ```
///
/// **🎯 Haptic Feedback:**
///
/// Add tactile feedback on button presses:
/// ```dart
/// import 'package:flutter/services.dart';
///
/// FloatingActionButton(
///   onPressed: () {
///     HapticFeedback.mediumImpact();  // Or: lightImpact(), heavyImpact()
///     context.read<TimerBloc>().add(TimerStarted(...));
///   },
/// )
/// ```
///
/// **🔊 Sound Effects:**
///
/// Add audio feedback:
/// ```dart
/// import 'package:audioplayers/audioplayers.dart';
///
/// final player = AudioPlayer();
///
/// FloatingActionButton(
///   onPressed: () async {
///     await player.play(AssetSource('sounds/button_click.mp3'));
///     context.read<TimerBloc>().add(TimerStarted(...));
///   },
/// )
/// ```
///
/// **♿ Accessibility Enhancements:**
///
/// Make buttons more accessible:
/// ```dart
/// Semantics(
///   button: true,
///   label: 'Start timer',
///   hint: 'Double tap to start the 60 second countdown',
///   child: FloatingActionButton(...),
/// )
/// ```
///
/// **🎨 Theme-aware Buttons:**
///
/// Automatically adapt to light/dark mode:
/// ```dart
/// final isDark = Theme.of(context).brightness == Brightness.dark;
///
/// FloatingActionButton(
///   backgroundColor: isDark ? Color(0xFF00D9FF) : Color(0xFF0077FF),
///   foregroundColor: isDark ? Colors.black : Colors.white,
/// )
/// ```
