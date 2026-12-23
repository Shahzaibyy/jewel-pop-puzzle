import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../data/repositories/progress_controller.dart';
import '../../../domain/progression/gem_collection.dart';
import '../../../domain/progression/shape_collection.dart';
import '../../collection/collection_art.dart';

/// Dimmed overlay that hosts a result panel above the board.
class ResultOverlay extends StatelessWidget {
  const ResultOverlay({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (_, t, child) => ColoredBox(
          color: Color.fromRGBO(11, 10, 24, 0.82 * t.clamp(0, 1)),
          child: Transform.scale(scale: 0.9 + 0.1 * t, child: Opacity(opacity: t.clamp(0, 1), child: child)),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class LevelCompletePanel extends StatelessWidget {
  const LevelCompletePanel({
    super.key,
    required this.levelId,
    required this.stars,
    required this.moves,
    required this.par,
    required this.reward,
    required this.gemPieces,
    required this.onDouble,
    required this.onNext,
    required this.onHome,
    required this.doubled,
    required this.isLast,
  });

  final int levelId;
  final int stars;
  final int moves;
  final int par;
  final WinReward reward;
  final int gemPieces;
  final VoidCallback onDouble;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final bool doubled;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final collection = GemCollection(gemPieces);
    final gem = reward.gemPiece;
    final shape = reward.shape == null
        ? null
        : ShapeCollection.all.firstWhere((s) => s.id == reward.shape);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StarRow(stars: stars, size: 48, big: true),
        const SizedBox(height: 10),
        GoldTitle('LEVEL $levelId COMPLETE!', size: 30),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Moves: $moves / Par: $par  •  '),
              TextSpan(
                text: '+${reward.coins} Coins',
                style: const TextStyle(color: AppColors.gold),
              ),
              if (reward.gems > 0)
                TextSpan(
                  text: '  •  +${reward.gems} Gem',
                  style: const TextStyle(color: Color(0xFF4FC3F7)),
                ),
            ],
          ),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
        ),
        const SizedBox(height: 18),
        if (shape != null) ...[
          CollectionArt.shape(shape.id, collected: true, size: 150),
          const SizedBox(height: 10),
          GoldPanel(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Text(
                  'NEW SHAPE: ${shape.name.toUpperCase()}',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 17),
                ),
                const Text(
                  'Added to your Collection',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ] else if (gem != null) ...[
          SizedBox(
            height: 160,
            child: CollectionArt.gemstone(
              gem,
              unlocked: collection.isUnlocked(gem),
              size: 150,
            ),
          ),
          const SizedBox(height: 10),
          GoldPanel(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      '${CollectionArt.gemstoneName(gem)} Gemstone',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    const Spacer(),
                    Text(
                      '${collection.piecesOf(gem)} / ${GemCollection.piecesPerGem} Pieces',
                      style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: collection.piecesOf(gem) / GemCollection.piecesPerGem,
                    minHeight: 9,
                    color: AppColors.goldDeep,
                    backgroundColor: const Color(0xFF141226),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reward.gemstoneCompleted != null
                      ? 'Gemstone complete! +${ProgressController.gemstoneBonus} coins'
                      : 'Complete ${GemCollection.piecesPerGem - collection.piecesOf(gem)} more levels to unlock this gem!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ] else
          Image.asset('assets/images/ui/diamond_progress.png', height: 150),
        const SizedBox(height: 16),
        if (!doubled)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GameButton(
              label: 'DOUBLE COINS (+${reward.coins})',
              style: GameButtonStyle.gold,
              icon: Icons.play_circle_fill_rounded,
              height: 52,
              fontSize: 16,
              onPressed: onDouble,
            ),
          ),
        GameButton(label: isLast ? 'BACK TO MAP' : 'NEXT LEVEL  ›', onPressed: onNext),
        const SizedBox(height: 10),
        GameButton(label: 'Back to Home', style: GameButtonStyle.dark, height: 50, fontSize: 16, onPressed: onHome),
      ],
    );
  }
}

class BracketFullPanel extends StatelessWidget {
  const BracketFullPanel({
    super.key,
    required this.outOfMoves,
    required this.canAddSlots,
    required this.coinPrice,
    required this.onWatchAd,
    required this.onBuy,
    required this.onRetry,
    required this.onQuit,
  });

  /// Out of moves (offer +5 moves) rather than a full bracket (+4 slots).
  final bool outOfMoves;
  final bool canAddSlots;
  final int coinPrice;
  final VoidCallback onWatchAd;
  final VoidCallback onBuy;
  final VoidCallback onRetry;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: GoldPanel(
            highlight: true,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141226),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF3A3560)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF26223F),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.diamond_outlined, color: Colors.white, size: 18),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: -16,
                      top: -16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.goldDeep, borderRadius: BorderRadius.circular(12)),
                        child: const Text(
                          '+4',
                          style: TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  outOfMoves
                      ? 'You ran out of moves! Add +5 moves to finish the board.'
                      : canAddSlots
                      ? 'No moves left! Add +4 extra slots to keep playing.'
                      : 'No moves left! You already used +4 Slots on this try.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 18),
                if (canAddSlots) ...[
                  GameButton(
                    label: outOfMoves ? '+5 MOVES • WATCH AD' : '+4 SLOTS • WATCH AD',
                    icon: Icons.play_circle_fill_rounded,
                    fontSize: 16,
                    onPressed: onWatchAd,
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: outOfMoves ? '+5 MOVES • $coinPrice COINS' : '+4 SLOTS • $coinPrice COINS',
                    style: GameButtonStyle.blue,
                    fontSize: 16,
                    onPressed: onBuy,
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFF3A3560)),
                  const SizedBox(height: 6),
                ],
                GameButton(label: 'RETRY LEVEL (FREE)', style: GameButtonStyle.dark, fontSize: 16, onPressed: onRetry),
                TextButton(
                  onPressed: onQuit,
                  child: const Text(
                    'Quit to Map',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF0506E), AppColors.dangerDark],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.gold, width: 2),
          ),
          child: Text(
            outOfMoves ? 'OUT OF MOVES!' : 'BRACKET FULL!',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: 1),
          ),
        ),
      ],
    );
  }
}
