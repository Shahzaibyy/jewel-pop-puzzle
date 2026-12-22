import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shared gradient backdrop for every screen.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.background],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
