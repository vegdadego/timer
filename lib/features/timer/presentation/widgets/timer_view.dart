import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/timer_bloc.dart';
import '../../application/timer_state.dart';
import 'actions_buttons.dart';
import 'background.dart';
import 'timer_text.dart';

/// Main view that assembles all timer UI components.
///
/// This widget acts as a composition root for the timer presentation layer,
/// bringing together:
/// - [Background]: Animated wave background
/// - [TimerText]: Countdown display
/// - [ActionsButtons]: Context-aware action buttons
///
/// **Layout Structure:**
/// ```
/// Stack
/// ├─ Background (fills entire space)
/// └─ Column
///    ├─ Spacer (pushes content to center)
///    ├─ TimerText (centered)
///    ├─ SizedBox (spacing)
///    ├─ ActionsButtons (centered)
///    └─ Spacer (pushes content to center)
/// ```
///
/// **Material 3 Design:**
/// - Centered layout with generous spacing
/// - Consistent vertical rhythm
/// - Responsive padding that adapts to screen size
///
/// **Customization:**
/// You can easily modify the layout by:
/// - Changing spacing values
/// - Adding additional widgets (e.g., progress bar, sound toggle)
/// - Adjusting alignment and positioning
/// - Adding animations between sections
class TimerView extends StatelessWidget {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animated background layer (behind everything)
        const Background(),

        // Main content layer
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),

              // 🎯 DESAFÍO 2: Timer display with circular progress
              Center(
                child: BlocBuilder<TimerBloc, TimerState>(
                  builder: (context, state) {
                    // Calculate progress (1.0 = full, 0.0 = empty)
                    final progress = state.duration / state.initialDuration;

                    return SizedBox(
                      width: 280,
                      height: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Circular progress indicator
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 8,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.1,
                              ),
                              valueColor: AlwaysStoppedAnimation(
                                _getProgressColor(progress),
                              ),
                            ),
                          ),
                          // Timer text in the center
                          const TimerText(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 48),

              // Action buttons
              const ActionsButtons(),

              const SizedBox(height: 24),

              // 🎯 DESAFÍO 4: Lap times list
              BlocBuilder<TimerBloc, TimerState>(
                builder: (context, state) {
                  if (state.laps.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              'Laps',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: ListView.builder(
                              itemCount: state.laps.length,
                              reverse: true, // Show newest first
                              itemBuilder: (context, index) {
                                final lapNumber = state.laps.length - index;
                                final lapTime =
                                    state.laps[state.laps.length - 1 - index];
                                final minutes = (lapTime / 60).floor();
                                final seconds = lapTime % 60;

                                return ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: const Color(0xFF6C63FF),
                                    child: Text(
                                      '$lapNumber',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 18,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const Spacer(flex: 1),
            ],
          ),
        ),
      ],
    );
  }

  /// Returns progress color based on remaining time percentage.
  ///
  /// **DESAFÍO 2**: Visual feedback with color changes.
  /// - Green when > 50%
  /// - Orange when 20-50%
  /// - Red when < 20%
  Color _getProgressColor(double progress) {
    if (progress > 0.5) {
      return const Color(0xFF00D9FF); // Cyan - plenty of time
    } else if (progress > 0.2) {
      return const Color(0xFFFFB800); // Orange - warning
    } else {
      return const Color(0xFFFF6B6B); // Red - critical
    }
  }
}

/// **🎨 Alternative Layout Variations:**
///
/// 1. **Compact Layout (for smaller screens):**
/// ```dart
/// class CompactTimerView extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Stack(
///       children: [
///         const Background(),
///         SafeArea(
///           child: Padding(
///             padding: EdgeInsets.all(16),
///             child: Column(
///               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
///               children: [
///                 const TimerText(),
///                 const ActionsButtons(),
///               ],
///             ),
///           ),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// 2. **Landscape Layout:**
/// ```dart
/// class LandscapeTimerView extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Stack(
///       children: [
///         const Background(),
///         SafeArea(
///           child: Row(
///             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
///             children: [
///               const Expanded(child: Center(child: TimerText())),
///               const Padding(
///                 padding: EdgeInsets.all(24),
///                 child: ActionsButtons(),
///               ),
///             ],
///           ),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// 3. **With Progress Bar:**
/// ```dart
/// import 'package:flutter_bloc/flutter_bloc.dart';
///
/// class TimerViewWithProgress extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Stack(
///       children: [
///         const Background(),
///         SafeArea(
///           child: Column(
///             children: [
///               // Progress indicator at top
///               BlocBuilder<TimerBloc, TimerState>(
///                 builder: (context, state) {
///                   final progress = state.duration / 60.0;
///                   return LinearProgressIndicator(
///                     value: progress,
///                     minHeight: 6,
///                   );
///                 },
///               ),
///
///               Expanded(
///                 child: Column(
///                   mainAxisAlignment: MainAxisAlignment.center,
///                   children: [
///                     const TimerText(),
///                     const SizedBox(height: 48),
///                     const ActionsButtons(),
///                   ],
///                 ),
///               ),
///             ],
///           ),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// 4. **Circular Progress Timer:**
/// ```dart
/// import 'package:flutter_bloc/flutter_bloc.dart';
///
/// class CircularTimerView extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return Stack(
///       children: [
///         const Background(),
///         SafeArea(
///           child: Column(
///             mainAxisAlignment: MainAxisAlignment.center,
///             children: [
///               // Circular progress with timer text
///               BlocBuilder<TimerBloc, TimerState>(
///                 builder: (context, state) {
///                   final progress = state.duration / 60.0;
///                   return SizedBox(
///                     width: 280,
///                     height: 280,
///                     child: Stack(
///                       alignment: Alignment.center,
///                       children: [
///                         CircularProgressIndicator(
///                           value: progress,
///                           strokeWidth: 12,
///                           backgroundColor: Colors.white.withOpacity(0.1),
///                         ),
///                         const TimerText(),
///                       ],
///                     ),
///                   );
///                 },
///               ),
///               const SizedBox(height: 64),
///               const ActionsButtons(),
///             ],
///           ),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// **📱 Responsive Layout:**
///
/// Adapt layout based on screen size:
/// ```dart
/// class ResponsiveTimerView extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final size = MediaQuery.of(context).size;
///     final isSmallScreen = size.width < 400;
///     
///     return Stack(
///       children: [
///         const Background(),
///         SafeArea(
///           child: Column(
///             mainAxisAlignment: MainAxisAlignment.center,
///             children: [
///               TimerText(
///                 textStyle: TextStyle(
///                   fontSize: isSmallScreen ? 64 : 96,
///                 ),
///               ),
///               SizedBox(height: isSmallScreen ? 24 : 48),
///               const ActionsButtons(),
///             ],
///           ),
///         ),
///       ],
///     );
///   }
/// }
/// ```
///
/// **🎭 Additional UI Elements to Consider:**
///
/// 1. **Sound Toggle Button:**
/// ```dart
/// Positioned(
///   top: 16,
///   right: 16,
///   child: IconButton(
///     icon: Icon(Icons.volume_up),
///     onPressed: () {
///       // Toggle sound
///     },
///   ),
/// )
/// ```
///
/// 2. **Settings Button:**
/// ```dart
/// Positioned(
///   top: 16,
///   left: 16,
///   child: IconButton(
///     icon: Icon(Icons.settings),
///     onPressed: () {
///       Navigator.push(
///         context,
///         MaterialPageRoute(builder: (_) => SettingsScreen()),
///       );
///     },
///   ),
/// )
/// ```
///
/// 3. **Duration Selector (before starting):**
/// ```dart
/// BlocBuilder<TimerBloc, TimerState>(
///   buildWhen: (prev, curr) => curr is TimerInitial,
///   builder: (context, state) {
///     if (state is! TimerInitial) return SizedBox.shrink();
///     
///     return Row(
///       mainAxisAlignment: MainAxisAlignment.center,
///       children: [
///         _DurationButton('30s', 30),
///         _DurationButton('1m', 60),
///         _DurationButton('5m', 300),
///         _DurationButton('10m', 600),
///       ],
///     );
///   },
/// )
/// ```
///
/// 4. **Motivational Quote/Message:**
/// ```dart
/// Positioned(
///   bottom: 100,
///   left: 0,
///   right: 0,
///   child: BlocBuilder<TimerBloc, TimerState>(
///     builder: (context, state) {
///       final message = switch (state) {
///         TimerInitial() => 'Ready to focus?',
///         TimerRunInProgress() => 'Stay focused!',
///         TimerRunPause() => 'Take a breath',
///         TimerRunComplete() => 'Great job!',
///       };
///       
///       return Center(
///         child: Text(
///           message,
///           style: TextStyle(
///             fontSize: 18,
///             fontWeight: FontWeight.w300,
///             color: Colors.white.withOpacity(0.7),
///           ),
///         ),
///       );
///     },
///   ),
/// )
/// ```
///
/// **🎨 Animation Entry Points:**
///
/// Places where you can add animations:
///
/// 1. **Timer Text Entrance:**
/// ```dart
/// AnimatedSwitcher(
///   duration: Duration(milliseconds: 300),
///   child: TimerText(key: ValueKey(state.runtimeType)),
/// )
/// ```
///
/// 2. **Button Transitions:**
/// ```dart
/// AnimatedSwitcher(
///   duration: Duration(milliseconds: 300),
///   transitionBuilder: (child, animation) {
///     return FadeTransition(
///       opacity: animation,
///       child: ScaleTransition(scale: animation, child: child),
///     );
///   },
///   child: ActionsButtons(key: ValueKey(state.runtimeType)),
/// )
/// ```
///
/// 3. **Background Transitions:**
/// ```dart
/// AnimatedSwitcher(
///   duration: Duration(seconds: 1),
///   child: state is TimerRunComplete
///       ? Background(waves: CustomWaves.energetic())
///       : Background(),
/// )
/// ```
///
/// **📐 Safe Area Considerations:**
///
/// For devices with notches/dynamic islands:
/// ```dart
/// SafeArea(
///   minimum: EdgeInsets.all(16), // Minimum padding
///   child: Column(...),
/// )
/// ```
///
/// **♿ Accessibility:**
///
/// Add semantic structure:
/// ```dart
/// Semantics(
///   container: true,
///   label: 'Timer screen',
///   child: TimerView(),
/// )
/// ```

