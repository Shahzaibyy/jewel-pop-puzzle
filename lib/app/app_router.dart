import 'package:material_ui/material_ui.dart';

import '../features/achievements/achievements_screen.dart';
import '../features/gameplay/gameplay_screen.dart';
import '../features/home/home_screen.dart';
import '../features/level_select/level_select_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';

/// Route names in one place. Screens never hard-code strings.
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const levels = '/levels';
  static const play = '/play';
  static const achievements = '/achievements';
  static const settings = '/settings';
}

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.home => const HomeScreen(),
      AppRoutes.levels => const LevelSelectScreen(),
      AppRoutes.play => GameplayScreen(levelId: settings.arguments as int? ?? 1),
      AppRoutes.achievements => const AchievementsScreen(),
      AppRoutes.settings => const SettingsScreen(),
      _ => const HomeScreen(),
    };
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}
