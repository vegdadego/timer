import 'package:equatable/equatable.dart';

/// Represents the possible states of the timer.
enum TimerStatus {
  /// Timer is in its initial state, ready to start.
  initial,

  /// Timer is actively counting down.
  running,

  /// Timer is paused and can be resumed.
  paused,

  /// Timer has completed counting down.
  completed,
}

/// Domain entity representing the state of a timer.
///
/// This entity encapsulates the timer's current status and remaining duration.
/// It's immutable and uses Equatable for value-based equality comparison.
class TimerStateEntity extends Equatable {
  /// The current status of the timer.
  final TimerStatus status;

  /// The remaining duration in seconds.
  final int duration;

  /// Creates a new timer state entity.
  ///
  /// Parameters:
  /// - [status]: The current timer status (default: initial)
  /// - [duration]: The remaining time in seconds (default: 60)
  const TimerStateEntity({
    this.status = TimerStatus.initial,
    this.duration = 60,
  });

  /// Creates a copy of this entity with the given fields replaced with new values.
  TimerStateEntity copyWith({TimerStatus? status, int? duration}) {
    return TimerStateEntity(
      status: status ?? this.status,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [status, duration];

  @override
  String toString() => 'TimerStateEntity(status: $status, duration: $duration)';
}
