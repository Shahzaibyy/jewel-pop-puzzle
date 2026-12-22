import 'package:material_ui/material_ui.dart';

import '../core/constants/game_constants.dart';
import '../core/theme/app_theme.dart';
import 'app_router.dart';
import 'app_scope.dart';
import 'app_services.dart';

class JewelPopApp extends StatelessWidget {
  const JewelPopApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: MaterialApp(
        title: GameConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
