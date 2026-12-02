import 'package:equatable/equatable.dart';

/// An expected error returned by use cases instead of being thrown.
abstract class Failure extends Equatable {
  /// Creates a failure with a [message] and the [cause] that produced it.
  const Failure(this.message, {this.cause});

  /// Description of what went wrong, meant for logs (not for the player).
  final String message;

  /// The error or exception that produced this failure, if any.
  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}

/// The local database cannot be opened, read or written.
class StorageFailure extends Failure {
  /// Creates a storage failure.
  const StorageFailure(super.message, {super.cause});
}

/// The local database schema cannot be migrated.
class MigrationFailure extends Failure {
  /// Creates a migration failure.
  const MigrationFailure(super.message, {super.cause});
}

/// An error nobody expected; it is logged and reported as a failure.
class UnexpectedFailure extends Failure {
  /// Creates an unexpected failure.
  const UnexpectedFailure(super.message, {super.cause});
}
