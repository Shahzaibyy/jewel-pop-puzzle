import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../game/game_controller.dart';

/// Top bar: pause, level number, moves vs par, coins. Rebuilds only from
/// the controller, never from the game loop.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.controller,
    required this.coins,
    required this.onPause,
  });

  final GameController controller;
  final int coins;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton.outlined(
                  onPressed: onPause,
                  icon: const Icon(Icons.pause, color: AppColors.gold),
                ),
                const Spacer(),
                _Pill(text: 'LEVEL ${controller.level.id}'),
                const Spacer(),
                _Pill(text: '● $coins'),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Moves: ${controller.state.moves} / Par: ${controller.level.par}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
