import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../features/timer/presentation/screens/timer_screen.dart';

/// Main application widget that sets up the app structure.
///
/// This widget is the root of the application and configures:
/// - App theme (Material 3)
/// - App title
/// - Initial route (TimerScreen)
///
/// **Architecture Note:**
/// The dependency injection has been moved to [TimerScreen].
/// This makes each screen self-contained and responsible for
/// its own dependencies, following the **Single Responsibility Principle**.
///
/// **Benefits of This Approach:**
/// 1. Each screen manages its own dependencies
/// 2. Screens can be tested independently
/// 3. Easy to navigate between different features
/// 4. Clear separation between app-level and feature-level concerns
///
/// **App-level vs Feature-level Dependencies:**
/// - App-level: Theme, navigation, global settings
/// - Feature-level: BLoCs, repositories, use cases
///
/// This separation makes the app more modular and scalable.
class TimerApp extends StatelessWidget {
  const TimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Timer',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const TimerScreen(),
    );
  }
}
