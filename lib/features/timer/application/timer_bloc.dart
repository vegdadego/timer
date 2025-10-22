import 'dart:async';
import 'package:bloc/bloc.dart';

import '../domain/repositories/ticker_repository.dart';
import 'timer_event.dart';
import 'timer_state.dart';

/// BLoC responsible for managing timer state and business logic.
///
/// **Application Layer - BLoC Pattern:**
/// This BLoC is part of the APPLICATION layer and orchestrates the timer
/// use case by coordinating between events, domain logic, and state emission.
///
/// **Clean Architecture Benefits:**
/// - Depends on domain abstractions ([TimerRepository]), not implementations
/// - No direct dependency on Flutter widgets or data sources
/// - Can be tested independently with mock repositories
/// - Business logic is isolated and reusable
///
/// This BLoC handles timer events and emits corresponding states.
/// It uses a [TimerRepository] to get periodic tick events and
/// manages the timer lifecycle (start, pause, resume, reset).
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  final TimerRepository _timerRepository;

  static const int _initialDuration = 60;

  StreamSubscription<int>? _tickerSubscription;

  /// Creates a new TimerBloc instance.
  ///
  /// Parameters:
  /// - [timerRepository]: Repository providing tick events from the domain layer.
  ///
  /// **Dependency Injection:**
  /// The repository is injected via constructor, following the same pattern
  /// as the data layer. This allows for easy testing and loose coupling.
  TimerBloc({required TimerRepository timerRepository})
    : _timerRepository = timerRepository,
      super(
        const TimerInitial(_initialDuration, initialDuration: _initialDuration),
      ) {
    on<TimerStarted>(_onStarted);
    on<TimerPaused>(_onPaused);
    on<TimerResumed>(_onResumed);
    on<TimerReset>(_onReset);
    on<TimerTicked>(_onTicked);
    on<TimerLapAdded>(_onLapAdded);
    on<TimerDurationChanged>(_onDurationChanged);
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }

  /// Handles the [TimerStarted] event.
  ///
  /// Starts a new timer with the specified duration and subscribes
  /// to tick events from the repository.
  ///
  /// **DESAFÍO 2**: Stores initialDuration for progress calculation.
  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    emit(
      TimerRunInProgress(
        event.duration,
        initialDuration: event.duration,
        laps: const [],
      ),
    );
    _tickerSubscription?.cancel();
    _tickerSubscription = _timerRepository
        .ticker(ticks: event.duration)
        .listen((duration) => add(TimerTicked(duration: duration)));
  }

  /// Handles the [TimerPaused] event.
  ///
  /// Pauses the currently running timer and maintains the current duration.
  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerRunInProgress) {
      _tickerSubscription?.pause();
      emit(
        TimerRunPause(
          state.duration,
          initialDuration: state.initialDuration,
          laps: state.laps,
        ),
      );
    }
  }

  /// Handles the [TimerResumed] event.
  ///
  /// Resumes a paused timer from its current duration.
  void _onResumed(TimerResumed event, Emitter<TimerState> emit) {
    if (state is TimerRunPause) {
      _tickerSubscription?.resume();
      emit(
        TimerRunInProgress(
          state.duration,
          initialDuration: state.initialDuration,
          laps: state.laps,
        ),
      );
    }
  }

  /// Handles the [TimerReset] event.
  ///
  /// Resets the timer to its initial state and cancels any active subscription.
  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    final initialDur = state.initialDuration;
    emit(TimerInitial(initialDur, initialDuration: initialDur, laps: const []));
  }

  /// Handles the [TimerTicked] event.
  ///
  /// Updates the timer duration on each tick. Emits [TimerRunComplete]
  /// when the countdown reaches zero.
  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    emit(
      event.duration > 0
          ? TimerRunInProgress(
              event.duration,
              initialDuration: state.initialDuration,
              laps: state.laps,
            )
          : TimerRunComplete(
              initialDuration: state.initialDuration,
              laps: state.laps,
            ),
    );
  }

  /// Handles the [TimerLapAdded] event.
  ///
  /// **DESAFÍO 4**: Adds current duration to lap times list.
  /// Only works when timer is running.
  void _onLapAdded(TimerLapAdded event, Emitter<TimerState> emit) {
    if (state is TimerRunInProgress) {
      final newLaps = List<int>.from(state.laps)..add(state.duration);
      emit(
        TimerRunInProgress(
          state.duration,
          initialDuration: state.initialDuration,
          laps: newLaps,
        ),
      );
    }
  }

  /// Handles the [TimerDurationChanged] event.
  ///
  /// **DESAFÍO 1**: Updates timer to new duration in initial state.
  /// Cancels any active timer and sets new initial duration.
  void _onDurationChanged(
    TimerDurationChanged event,
    Emitter<TimerState> emit,
  ) {
    _tickerSubscription?.cancel();
    emit(
      TimerInitial(
        event.duration,
        initialDuration: event.duration,
        laps: const [],
      ),
    );
  }
}
