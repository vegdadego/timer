/// Domain entity representing a ticker mechanism.
///
/// This entity is responsible for emitting periodic tick events at one-second intervals.
/// It encapsulates the timing logic at the domain level, independent of any framework.
///
/// **Design Principle:**
/// - This is a pure Dart entity with no dependencies on Flutter or any external packages
/// - It represents a domain concept (time progression) in a framework-agnostic way
/// - The implementation uses only Dart's core Stream API
class Ticker {
  /// Creates a new Ticker instance.
  const Ticker();

  /// Generates a stream that emits countdown values at 1-second intervals.
  ///
  /// The stream starts from [ticks] and counts down to 1, emitting each value
  /// after a 1-second delay.
  ///
  /// Parameters:
  /// - [ticks]: The starting number to count down from
  ///
  /// Returns:
  /// A stream of integers representing the countdown (from [ticks] to 1)
  ///
  /// Example:
  /// ```dart
  /// final ticker = Ticker();
  /// final stream = ticker.tick(ticks: 5);
  /// // After 1s: emits 5
  /// // After 2s: emits 4
  /// // After 3s: emits 3
  /// // After 4s: emits 2
  /// // After 5s: emits 1
  /// // Then completes
  /// ```
  Stream<int> tick({required int ticks}) {
    return Stream.periodic(
      const Duration(seconds: 1),
      (x) => ticks - x - 1,
    ).take(ticks);
  }
}
