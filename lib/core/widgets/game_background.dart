import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shared backdrop: deep navy with a soft gold glow behind the content.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key, required this.child, this.glow = true, this.safeArea = true});

  final Widget child;
  final bool glow;
  final bool safeArea;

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
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: glow
              ? const RadialGradient(
                  center: Alignment(0, -0.25),
                  radius: 0.9,
                  colors: [Color(0x33F3D677), Color(0x00F3D677)],
                )
              : null,
        ),
        child: safeArea ? SafeArea(child: child) : child,
      ),
    );
  }
}
