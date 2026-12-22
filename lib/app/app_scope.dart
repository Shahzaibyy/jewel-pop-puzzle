import 'package:flutter/widgets.dart';

import 'app_services.dart';

/// Lightweight dependency injection via InheritedWidget. No package needed;
/// replace with Riverpod/get_it later only if the app outgrows it.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      services != oldWidget.services;
}
