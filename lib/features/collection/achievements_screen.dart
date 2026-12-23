import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/repositories/progress_controller.dart';
import '../../domain/progression/gem_collection.dart';
import 'collection_art.dart';
import 'sub_screen_scaffold.dart';

/// Gemstone achievements: every first-time level win adds a piece; six
/// pieces complete a gemstone (and pay a coin bonus).
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final collection = services.progress.gemCollection;
    final active = collection.active;
    return SubScreenScaffold(
      title: 'ACHIEVEMENTS',
      trailing: GoldPill(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.diamond, size: 18, color: Color(0xFF4FC3F7)),
            const SizedBox(width: 6),
            Text('${collection.unlockedCount}/${Gemstone.values.length}'),
          ],
        ),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 6),
            child: Text(
              'Complete levels to collect pieces & unlock rare gems!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.98,
              children: [
                for (final g in Gemstone.values) _GemCard(gem: g, collection: collection, active: g == active),
              ],
            ),
          ),
          if (active != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: GoldPill(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CoinIcon(size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Next Reward: ${CollectionArt.gemstoneName(active)} (+${ProgressController.gemstoneBonus} Coins)',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GemCard extends StatelessWidget {
  const _GemCard({required this.gem, required this.collection, required this.active});

  final Gemstone gem;
  final GemCollection collection;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final unlocked = collection.isUnlocked(gem);
    final pieces = collection.piecesOf(gem);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GoldPanel(
            highlight: unlocked || active,
            padding: const EdgeInsets.all(12),
            radius: 20,
            color: const Color(0xFF141226),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  CollectionArt.gemstoneName(gem).toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CollectionArt.gemstone(gem, unlocked: unlocked || active, size: 80),
                  ),
                ),
                if (unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(10)),
                    child: const Text(
                      'UNLOCKED ✓',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  )
                else if (active) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: pieces / GemCollection.piecesPerGem,
                      minHeight: 7,
                      color: AppColors.goldDeep,
                      backgroundColor: const Color(0xFF2A2647),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$pieces / ${GemCollection.piecesPerGem} Pieces',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ] else
                  Text(
                    '$pieces / ${GemCollection.piecesPerGem}',
                    style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
        ),
        if (active)
          Positioned(
            right: 8,
            top: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: AppColors.goldDeep, borderRadius: BorderRadius.circular(10)),
              child: const Text(
                'ACTIVE',
                style: TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
