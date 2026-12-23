import 'package:material_ui/material_ui.dart';

import '../features/boosts/lucky_wheel_screen.dart';
import '../features/boosts/mystery_chest_screen.dart';
import '../features/collection/achievements_screen.dart';
import '../features/collection/collection_screen.dart';
import '../features/gameplay/gameplay_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/splash/splash_screen.dart';

/// Route names in one place. Screens never hard-code strings.
abstract final class AppRoutes {
  static const splash = '/';

  /// Home / Levels / Shop tabs. Argument: [ShellTab].
  static const shell = '/main';
  static const play = '/play';
  static const achievements = '/achievements';
  static const collection = '/collection';
  static const lucky = '/lucky';
  static const mystery = '/mystery';
}

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.shell => MainShell(initialTab: settings.arguments as ShellTab? ?? ShellTab.home),
      AppRoutes.play => GameplayScreen(levelId: settings.arguments as int? ?? 1),
      AppRoutes.achievements => const AchievementsScreen(),
      AppRoutes.collection => const CollectionScreen(),
      AppRoutes.lucky => const LuckyWheelScreen(),
      AppRoutes.mystery => const MysteryChestScreen(),
      _ => const MainShell(initialTab: ShellTab.home),
    };
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  /// Back to the main tabs, clearing gameplay and sub-screens.
  static void toShell(BuildContext context, [ShellTab tab = ShellTab.home]) {
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (_) => false, arguments: tab);
  }
}
