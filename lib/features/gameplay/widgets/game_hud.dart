import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/levels/level_def.dart';
import '../../../game/game_controller.dart';

/// Pause, "LEVEL n • HARD", coins, then Moves / Par (or the hammer prompt).
class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.controller, required this.coins, required this.onPause});

  final GameController controller;
  final int coins;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final level = controller.level;
    final tier = switch (level.tier) {
      LevelTier.hard => ' • HARD',
      LevelTier.special => ' • SPECIAL',
      LevelTier.normal => '',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              SquareIconButton(icon: Icons.pause_rounded, onTap: onPause, size: 46),
              Expanded(
                child: Center(
                  child: GoldPill(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Text('LEVEL ${level.id}$tier', style: const TextStyle(fontSize: 17)),
                  ),
                ),
              ),
              CoinPill(coins: coins),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: controller.hammerMode
                ? const GoldPill(
                    key: ValueKey('hammer'),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.hardware_rounded, color: AppColors.gold, size: 18),
                        SizedBox(width: 8),
                        Text('Tap stone to break!'),
                      ],
                    ),
                  )
                : _MovesLine(
                    key: const ValueKey('moves'),
                    left: controller.state.movesLeft,
                    moves: controller.state.moves,
                    par: level.par,
                    danger: controller.state.movesLeft <= 3,
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Moves left 12 • Par 20"; turns red and pulses in the last 3 moves.
class _MovesLine extends StatelessWidget {
  const _MovesLine({super.key, required this.left, required this.moves, required this.par, required this.danger});

  final int left;
  final int moves;
  final int par;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final line = Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Moves left: '),
          TextSpan(
            text: '$left',
            style: TextStyle(
              color: danger ? AppColors.danger : Colors.white,
              fontSize: danger ? 19 : 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          TextSpan(text: '   •   Used $moves / Par $par'),
        ],
      ),
      style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 15),
    );
    if (!danger) return line;
    return TweenAnimationBuilder<double>(
      key: ValueKey(left),
      tween: Tween(begin: 1.25, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.elasticOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: line,
    );
  }
}
