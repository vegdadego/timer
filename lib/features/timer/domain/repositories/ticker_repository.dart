/// Repository contract (abstraction) for providing timer tick events.
///
/// **Clean Architecture Principle - Dependency Inversion:**
/// This is an ABSTRACTION in the domain layer that defines the contract
/// for how the application needs to receive tick events. The domain layer
/// defines WHAT it needs, not HOW it's implemented.
///
/// **Key Points:**
/// - Located in domain layer (business logic)
/// - Does NOT depend on any implementation details
/// - Does NOT depend on Flutter, BLoC, or any external framework
/// - Only uses pure Dart types (Stream, int)
/// - The data layer will depend on THIS interface, not the other way around
///
/// This interface defines the contract for a ticker mechanism that emits
/// periodic countdown events.
abstract class TimerRepository {
  /// Creates a stream that emits countdown values at regular intervals.
  ///
  /// Parameters:
  /// - [ticks]: The total number of ticks to count down from
  ///
  /// Returns:
  /// A stream of integers representing countdown values
  ///
  /// Example:
  /// ```dart
  /// final stream = repository.ticker(ticks: 5);
  /// // Emits: 5, 4, 3, 2, 1 (one value per second)
  /// ```
  Stream<int> ticker({required int ticks});
}
