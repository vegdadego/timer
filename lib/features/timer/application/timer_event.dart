import 'package:equatable/equatable.dart';

/// Base class for all timer events.
///
/// Events represent actions that can be performed on the timer
/// and are dispatched to the TimerBloc for processing.
sealed class TimerEvent extends Equatable {
  const TimerEvent();

  @override
  List<Object> get props => [];
}

/// Event to start the timer with a specified duration.
///
/// Parameters:
/// - [duration]: The initial countdown duration in seconds.
final class TimerStarted extends TimerEvent {
  /// The initial duration for the timer in seconds.
  final int duration;

  const TimerStarted({required this.duration});

  @override
  List<Object> get props => [duration];
}

/// Event to pause the currently running timer.
final class TimerPaused extends TimerEvent {
  const TimerPaused();
}

/// Event to resume a paused timer.
final class TimerResumed extends TimerEvent {
  const TimerResumed();
}

/// Event to reset the timer to its initial state.
final class TimerReset extends TimerEvent {
  const TimerReset();
}

/// Internal event dispatched on each tick of the timer.
///
/// Parameters:
/// - [duration]: The updated remaining duration in seconds.
final class TimerTicked extends TimerEvent {
  /// The remaining duration in seconds.
  final int duration;

  const TimerTicked({required this.duration});

  @override
  List<Object> get props => [duration];
}

/// Event to add a lap time (save current duration).
///
/// **DESAFÍO 4**: Lap Times feature
/// Saves the current duration as a lap time while timer is running.
final class TimerLapAdded extends TimerEvent {
  const TimerLapAdded();
}

/// Event to change the timer's initial duration.
///
/// **DESAFÍO 1**: Duration customization
/// Updates the timer to a new duration without starting it.
final class TimerDurationChanged extends TimerEvent {
  /// The new duration in seconds.
  final int duration;

  const TimerDurationChanged({required this.duration});

  @override
  List<Object> get props => [duration];
}
