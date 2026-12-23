import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/levels/level_catalog.dart';

/// Emblem, title and a loading bar. Warms up the first levels while the
/// bar fills so the first Play is instant.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void initState() {
    super.initState();
    _bar.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        AppRouter.toShell(context);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var i = 1; i <= 3; i++) {
        LevelCatalog.level(i);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/ui/jewel_box.png'), context);
    precacheImage(const AssetImage('assets/images/ui/star_gold.png'), context);
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Spacer(flex: 3),
              Image.asset('assets/images/ui/emblem.png', width: 220),
              const SizedBox(height: 28),
              const GoldTitle('JEWEL POP-IN', size: 34),
              const SizedBox(height: 8),
              const Text(
                'GEM SORT PUZZLE',
                style: TextStyle(
                  color: AppColors.gold,
                  letterSpacing: 5,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const Spacer(flex: 4),
              AnimatedBuilder(
                animation: _bar,
                builder: (_, _) => Container(
                  height: 14,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.outline, width: 1.4),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: Curves.easeInOut.transform(_bar.value),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: const LinearGradient(
                            colors: [AppColors.goldDark, AppColors.gold, Color(0xFFFFF6D6)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Loading...',
                style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 36),
              Semantics(label: GameConstants.appName, child: const SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
  }
}
