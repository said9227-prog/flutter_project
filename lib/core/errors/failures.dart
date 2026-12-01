/// Base class for recoverable application errors.
class AppFailure implements Exception {
  const AppFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppFailure: $message${cause == null ? '' : ' ($cause)'}';
}

/// Raised when the local SQLite database cannot be opened or migrated.
class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message, [super.cause]);
}

/// Raised when user input fails validation.
class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, [super.cause]);
}
