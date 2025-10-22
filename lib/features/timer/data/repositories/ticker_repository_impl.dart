import '../../domain/entities/ticker.dart';
import '../../domain/repositories/ticker_repository.dart';

/// Concrete implementation of [TimerRepository] in the data layer.
///
/// **Clean Architecture - Data Layer:**
/// This class is part of the DATA layer and implements the contract
/// defined by the DOMAIN layer's abstract repository.
///
/// **Dependency Injection Pattern:**
/// This implementation receives a [Ticker] entity through constructor injection.
/// This follows the Dependency Inversion Principle:
/// - High-level modules (this repository) should not depend on low-level modules
/// - Both should depend on abstractions (the Ticker entity from domain)
///
/// **Benefits of Constructor Injection:**
/// 1. **Testability**: Easy to inject mock/fake Ticker instances in tests
/// 2. **Flexibility**: Can swap Ticker implementations without changing this class
/// 3. **Explicit Dependencies**: Dependencies are clear from the constructor
/// 4. **Immutability**: The ticker dependency is final and set at creation
///
/// **Flow:**
/// Domain (TimerRepository) ← Data (TimerRepositoryImpl uses Ticker)
///                            ↑
///                         Domain (Ticker entity)
class TimerRepositoryImpl implements TimerRepository {
  /// The ticker entity responsible for generating time-based events.
  ///
  /// This is injected via constructor, allowing for:
  /// - Different ticker implementations
  /// - Easy testing with mock tickers
  /// - Clear dependency declaration
  final Ticker _ticker;

  /// Creates a new timer repository implementation.
  ///
  /// Parameters:
  /// - [ticker]: The ticker entity to use for generating tick events
  ///
  /// Example:
  /// ```dart
  /// final ticker = Ticker();
  /// final repository = TimerRepositoryImpl(ticker: ticker);
  /// ```
  const TimerRepositoryImpl({required Ticker ticker}) : _ticker = ticker;

  @override
  Stream<int> ticker({required int ticks}) {
    // Delegate to the injected ticker entity
    // The repository acts as an adapter between the domain contract
    // and the actual ticker implementation
    return _ticker.tick(ticks: ticks);
  }
}
