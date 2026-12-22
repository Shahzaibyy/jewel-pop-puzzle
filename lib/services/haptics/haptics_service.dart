import 'package:flutter/services.dart';

enum HapticKind { light, medium, heavy, selection }

abstract interface class HapticsService {
  set enabled(bool value);
  void trigger(HapticKind kind);
}

/// Uses the platform haptics built into Flutter: no plugin needed.
class SystemHapticsService implements HapticsService {
  bool _enabled = true;

  @override
  set enabled(bool value) => _enabled = value;

  @override
  void trigger(HapticKind kind) {
    if (!_enabled) return;
    switch (kind) {
      case HapticKind.light:
        HapticFeedback.lightImpact();
      case HapticKind.medium:
        HapticFeedback.mediumImpact();
      case HapticKind.heavy:
        HapticFeedback.heavyImpact();
      case HapticKind.selection:
        HapticFeedback.selectionClick();
    }
  }
}
