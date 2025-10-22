import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../application/timer_bloc.dart';
import '../../application/timer_state.dart';
import '../../data/repositories/ticker_repository_impl.dart';
import '../../domain/entities/ticker.dart';
import '../widgets/timer_view.dart';

/// Timer screen that provides the BLoC to its widget tree.
///
/// This screen acts as the **Composition Root** for the timer feature's
/// presentation layer. It's responsible for:
/// 1. Creating the dependencies (Ticker, Repository)
/// 2. Creating and providing the TimerBloc
/// 3. Displaying the TimerView
///
/// **Architecture Pattern:**
/// ```
/// TimerScreen (creates dependencies)
///     ↓ provides
/// BlocProvider<TimerBloc>
///     ↓ makes available to
/// TimerView and all children
/// ```
///
/// **Dependency Injection:**
/// Dependencies are created here and injected down the widget tree.
/// This keeps the presentation layer decoupled from the implementation
/// details while maintaining a clear dependency flow.
///
/// **BLoC Lifecycle:**
/// The BLoC is automatically disposed when this screen is removed
/// from the widget tree, thanks to BlocProvider's automatic cleanup.
///
/// **Navigation:**
/// When navigating to this screen, dependencies are created fresh.
/// If you want to share a BLoC across screens, provide it higher
/// in the widget tree (e.g., in MaterialApp or a parent route).
class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Material 3: Transparent app bar that blends with background
      appBar: AppBar(
        title: const Text('Flutter Timer'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      // Extend body behind the app bar for seamless background
      extendBodyBehindAppBar: false,
      body: BlocProvider(
        // Create the TimerBloc with all required dependencies
        create: (context) {
          // Step 1: Create domain entity
          const ticker = Ticker();

          // Step 2: Create data layer repository with injected ticker
          const timerRepository = TimerRepositoryImpl(ticker: ticker);

          // Step 3: Create and return BLoC with injected repository
          return TimerBloc(timerRepository: timerRepository);
        },
        // 🎯 DESAFÍO 3: Add listener for sound notification
        child: BlocListener<TimerBloc, TimerState>(
          listener: (context, state) {
            if (state is TimerRunComplete) {
              _playCompletionSound();
            }
          },
          child: const TimerView(),
        ),
      ),
    );
  }

  /// Plays a sound when timer completes.
  ///
  /// **DESAFÍO 3**: Uses audioplayers package to play notification sound.
  /// Falls back gracefully if sound file is not available.
  Future<void> _playCompletionSound() async {
    try {
      final player = AudioPlayer();
      await player.play(AssetSource('sounds/alarm.mp3'));
    } catch (e) {
      // Gracefully handle if sound file doesn't exist
      // In production, you should add a real alarm.mp3 file
      debugPrint('Could not play sound: $e');
    }
  }
}

/// **🎯 Alternative Dependency Injection Patterns:**
///
/// 1. **Pre-created BLoC (shared across screens):**
/// ```dart
/// class TimerScreen extends StatelessWidget {
///   final TimerBloc timerBloc;
///
///   const TimerScreen({required this.timerBloc});
///
///   @override
///   Widget build(BuildContext context) {
///     return BlocProvider.value(
///       value: timerBloc,  // Use existing instance
///       child: Scaffold(...),
///     );
///   }
/// }
/// ```
///
/// 2. **Using get_it or injectable for DI:**
/// ```dart
/// import 'package:get_it/get_it.dart';
///
/// class TimerScreen extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return BlocProvider(
///       create: (_) => GetIt.I<TimerBloc>(),  // From DI container
///       child: Scaffold(...),
///     );
///   }
/// }
/// ```
///
/// 3. **Lazy initialization:**
/// ```dart
/// class TimerScreen extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return BlocProvider(
///       lazy: true,  // BLoC created only when first accessed
///       create: (context) => TimerBloc(...),
///       child: Scaffold(...),
///     );
///   }
/// }
/// ```
///
/// **🔄 Multiple BLoC Providers:**
///
/// If you need multiple BLoCs (e.g., TimerBloc + SettingsBloc):
/// ```dart
/// MultiBlocProvider(
///   providers: [
///     BlocProvider(create: (_) => TimerBloc(...)),
///     BlocProvider(create: (_) => SettingsBloc(...)),
///     BlocProvider(create: (_) => ThemeBloc(...)),
///   ],
///   child: Scaffold(...),
/// )
/// ```
///
/// **🎨 Navigation with BLoC:**
///
/// 1. **Push new screen with new BLoC:**
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => TimerScreen()),
/// );
/// // Each screen gets its own BLoC instance
/// ```
///
/// 2. **Share BLoC across navigation:**
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (_) => BlocProvider.value(
///       value: context.read<TimerBloc>(),  // Pass existing BLoC
///       child: NextScreen(),
///     ),
///   ),
/// );
/// ```
///
/// **🧪 Testing Support:**
///
/// For testing, you can inject a mock BLoC:
/// ```dart
/// testWidgets('Timer screen test', (tester) async {
///   final mockBloc = MockTimerBloc();
///
///   await tester.pumpWidget(
///     MaterialApp(
///       home: BlocProvider.value(
///         value: mockBloc,
///         child: TimerScreen(),
///       ),
///     ),
///   );
///
///   // Test interactions...
/// });
/// ```
///
/// **🎭 BLoC Listeners:**
///
/// Add side effects (navigation, dialogs, snackbars):
/// ```dart
/// BlocProvider(
///   create: (_) => TimerBloc(...),
///   child: BlocListener<TimerBloc, TimerState>(
///     listener: (context, state) {
///       if (state is TimerRunComplete) {
///         // Show completion dialog
///         showDialog(
///           context: context,
///           builder: (_) => AlertDialog(
///             title: Text('Timer Complete!'),
///             content: Text('Great job staying focused!'),
///           ),
///         );
///       }
///     },
///     child: Scaffold(...),
///   ),
/// )
/// ```
///
/// **📊 BLoC Consumer:**
///
/// Combine listener and builder:
/// ```dart
/// BlocConsumer<TimerBloc, TimerState>(
///   listener: (context, state) {
///     // Side effects
///     if (state is TimerRunComplete) {
///       ScaffoldMessenger.of(context).showSnackBar(
///         SnackBar(content: Text('Timer completed!')),
///       );
///     }
///   },
///   builder: (context, state) {
///     // UI
///     return TimerView();
///   },
/// )
/// ```
///
/// **🔧 AppBar Customization Points:**
///
/// 1. **Hide AppBar when timer is running:**
/// ```dart
/// BlocBuilder<TimerBloc, TimerState>(
///   builder: (context, state) {
///     return Scaffold(
///       appBar: state is TimerRunInProgress ? null : AppBar(...),
///       body: TimerView(),
///     );
///   },
/// )
/// ```
///
/// 2. **Dynamic AppBar title:**
/// ```dart
/// appBar: AppBar(
///   title: BlocBuilder<TimerBloc, TimerState>(
///     builder: (context, state) {
///       return Text(switch (state) {
///         TimerInitial() => 'Ready',
///         TimerRunInProgress() => 'Running...',
///         TimerRunPause() => 'Paused',
///         TimerRunComplete() => 'Complete!',
///       });
///     },
///   ),
/// )
/// ```
///
/// 3. **AppBar actions:**
/// ```dart
/// appBar: AppBar(
///   title: Text('Flutter Timer'),
///   actions: [
///     IconButton(
///       icon: Icon(Icons.history),
///       onPressed: () {
///         // Show timer history
///       },
///     ),
///     IconButton(
///       icon: Icon(Icons.settings),
///       onPressed: () {
///         Navigator.push(
///           context,
///           MaterialPageRoute(builder: (_) => SettingsScreen()),
///         );
///       },
///     ),
///   ],
/// )
/// ```
///
/// **💾 State Persistence:**
///
/// Save timer state when app is closed:
/// ```dart
/// BlocProvider(
///   create: (_) => TimerBloc(...)
///     ..add(TimerRestored()),  // Restore from storage
///   child: BlocListener<TimerBloc, TimerState>(
///     listener: (context, state) {
///       // Save state to storage
///       SharedPreferences.getInstance().then((prefs) {
///         prefs.setInt('timer_duration', state.duration);
///         prefs.setString('timer_status', state.runtimeType.toString());
///       });
///     },
///     child: Scaffold(...),
///   ),
/// )
/// ```
