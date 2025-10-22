import 'package:equatable/equatable.dart';

/// Base class for all timer states.
///
/// States represent the current condition of the timer
/// and are emitted by the TimerBloc in response to events.
///
/// **DESAFÍO 2 & 4**: Added initialDuration and laps to support
/// circular progress indicator and lap times functionality.
sealed class TimerState extends Equatable {
  /// The current remaining duration in seconds.
  final int duration;

  /// The initial duration when timer started (for progress calculation).
  final int initialDuration;

  /// List of lap times (in seconds).
  final List<int> laps;

  const TimerState(
    this.duration, {
    this.initialDuration = 60,
    this.laps = const [],
  });

  @override
  List<Object> get props => [duration, initialDuration, laps];
}

/// Initial state when the timer is ready to start.
final class TimerInitial extends TimerState {
  const TimerInitial(super.duration, {super.initialDuration, super.laps});

  @override
  String toString() =>
      'TimerInitial { duration: $duration, initialDuration: $initialDuration }';
}

/// State when the timer is actively running.
final class TimerRunInProgress extends TimerState {
  const TimerRunInProgress(super.duration, {super.initialDuration, super.laps});

  @override
  String toString() =>
      'TimerRunInProgress { duration: $duration, initialDuration: $initialDuration, laps: ${laps.length} }';
}

/// State when the timer is paused.
final class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, {super.initialDuration, super.laps});

  @override
  String toString() =>
      'TimerRunPause { duration: $duration, initialDuration: $initialDuration, laps: ${laps.length} }';
}

/// State when the timer has completed its countdown.
final class TimerRunComplete extends TimerState {
  const TimerRunComplete({int initialDuration = 60, List<int> laps = const []})
    : super(0, initialDuration: initialDuration, laps: laps);

  @override
  String toString() => 'TimerRunComplete';
}
