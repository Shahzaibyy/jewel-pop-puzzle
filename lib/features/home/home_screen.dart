import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../core/constants/game_constants.dart';
import '../../core/widgets/coin_badge.dart';
import '../../core/widgets/game_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: GameBackground(
        child: ListenableBuilder(
          listenable: progress,
          builder: (context, _) {
            final p = progress.progress;
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: CoinBadge(coins: p.coins),
                  ),
                  const Spacer(),
                  Text(GameConstants.appName, style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text('Stars: ${p.totalStars}', style: textTheme.bodyMedium),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.play,
                      arguments: p.highestUnlocked,
                    ),
                    child: Text('PLAY LEVEL ${p.highestUnlocked}'),
                  ),
                  const SizedBox(height: 12),
                  const _MenuButton(label: 'Levels', route: AppRoutes.levels),
                  const _MenuButton(label: 'Gem Collection', route: AppRoutes.achievements),
                  const _MenuButton(label: 'Settings', route: AppRoutes.settings),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.label, required this.route});

  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: () => Navigator.of(context).pushNamed(route),
        child: Text(label),
      ),
    );
  }
}
