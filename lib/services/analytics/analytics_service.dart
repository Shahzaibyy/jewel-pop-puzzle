import '../../core/logging/app_logger.dart';

/// Analytics abstraction (Firebase Analytics or similar plugs in here).
abstract interface class AnalyticsService {
  void logEvent(String name, [Map<String, Object> params = const {}]);
}

/// Logs to the console in debug; sends nothing anywhere.
class DebugAnalyticsService implements AnalyticsService {
  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) =>
      AppLogger.info('analytics: $name $params');
}
