import 'package:querencia/core/errors/app_logger.dart';

/// One call received by [FakeAppLogger].
class LoggedCall {
  /// Creates a record of a logger call.
  const LoggedCall(this.level, this.message, {this.error, this.stackTrace});

  /// `info`, `debug` or `error`.
  final String level;

  /// Message passed to the logger.
  final String message;

  /// Error passed to the logger, if any.
  final Object? error;

  /// Stack trace passed to the logger, if any.
  final StackTrace? stackTrace;
}

/// An [AppLogger] that records what it receives, for tests.
class FakeAppLogger implements AppLogger {
  /// Calls received so far, in order.
  final List<LoggedCall> calls = [];

  /// Calls received at the `error` level.
  List<LoggedCall> get errors =>
      calls.where((c) => c.level == 'error').toList();

  /// Calls received at the `debug` level.
  List<LoggedCall> get debugs =>
      calls.where((c) => c.level == 'debug').toList();

  @override
  void debug(String message) => calls.add(LoggedCall('debug', message));

  @override
  void info(String message) => calls.add(LoggedCall('info', message));

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      calls.add(
        LoggedCall('error', message, error: error, stackTrace: stackTrace),
      );
}
