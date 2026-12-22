import 'dart:developer' as developer;

/// Thin logging facade. Swap the body for Crashlytics/Sentry later without
/// touching call sites.
abstract final class AppLogger {
  static void info(String message) =>
      developer.log(message, name: 'jewel_pop');

  static void warn(String message, [Object? error]) =>
      developer.log(message, name: 'jewel_pop', level: 900, error: error);

  static void error(String message, Object error, [StackTrace? stack]) =>
      developer.log(
        message,
        name: 'jewel_pop',
        level: 1000,
        error: error,
        stackTrace: stack,
      );
}
