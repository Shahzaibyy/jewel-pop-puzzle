import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/levels/level_catalog.dart';
import '../../domain/progression/gem_collection.dart';
import '../../domain/progression/shape_collection.dart';
import 'collection_art.dart';
import 'sub_screen_scaffold.dart';

/// Shapes won on special levels, plus a Gemstones tab.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  bool _shapes = true;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final p = services.progress.progress;
    final collection = services.progress.gemCollection;
    final total = ShapeCollection.all.length + Gemstone.values.length;
    final owned = p.shapes.length + collection.unlockedCount;
    return SubScreenScaffold(
      title: 'COLLECTION',
      trailing: GoldPill(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
            const SizedBox(width: 4),
            Text('$owned / $total'),
          ],
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.outline, width: 1.4),
              ),
              child: Row(
                children: [
                  for (final (label, value) in const [('Shapes', true), ('Gemstones', false)])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _shapes = value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _shapes == value ? AppColors.goldDeep : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: _shapes == value ? const Color(0xFF3A2A00) : Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.95,
              children: _shapes
                  ? [
                      for (final s in ShapeCollection.all)
                        _ShapeCard(shape: s, collected: p.shapes.contains(s.id), stars: p.starsFor(s.level)),
                    ]
                  : [
                      for (final g in Gemstone.values)
                        GoldPanel(
                          highlight: collection.isUnlocked(g),
                          radius: 20,
                          padding: const EdgeInsets.all(12),
                          color: const Color(0xFF141226),
                          child: Column(
                            children: [
                              Text(
                                CollectionArt.gemstoneName(g).toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: CollectionArt.gemstone(g, unlocked: collection.isUnlocked(g)),
                                ),
                              ),
                              Text(
                                '${collection.piecesOf(g)} / ${GemCollection.piecesPerGem}',
                                style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                    ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: GoldPill(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
                  SizedBox(width: 8),
                  Text('Complete special levels to grow your collection!', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShapeCard extends StatelessWidget {
  const _ShapeCard({required this.shape, required this.collected, required this.stars});

  final CollectibleShape shape;
  final bool collected;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: collected ? () => _showDetail(context) : null,
      child: GoldPanel(
        highlight: collected,
        radius: 20,
        padding: const EdgeInsets.all(12),
        color: const Color(0xFF141226),
        child: Column(
          children: [
            Text(
              shape.name.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: CollectionArt.shape(shape.id, collected: collected),
              ),
            ),
            if (collected)
              Row(
                children: [
                  Text(
                    'Level ${shape.level}',
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  StarRow(stars: stars, size: 13),
                ],
              )
            else
              Text(
                'Unlock at Lv. ${shape.level}',
                style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700),
              ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final level = LevelCatalog.level(shape.level);
    showGamePanel<void>(
      context,
      Stack(
        clipBehavior: Clip.none,
        children: [
          GoldPanel(
            highlight: true,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GoldPill(
                  child: Text('COLLECTED • LEVEL ${shape.level}', style: const TextStyle(fontSize: 14)),
                ),
                const SizedBox(height: 10),
                GoldTitle(shape.name.toUpperCase(), size: 28),
                const SizedBox(height: 6),
                StarRow(stars: stars, size: 28, big: true),
                const SizedBox(height: 14),
                CollectionArt.shape(shape.id, collected: true, size: 200),
                const SizedBox(height: 16),
                GoldPill(
                  child: Text(
                    '${level.geometry.regionCount} Colors • ${level.geometry.slotCount} Jewels • Sorted',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 14),
                Builder(
                  builder: (ctx) => GameButton(
                    label: 'REPLAY LEVEL',
                    icon: Icons.replay_rounded,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pushNamed(AppRoutes.play, arguments: shape.level);
                    },
                  ),
                ),
                Builder(
                  builder: (ctx) => TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text(
                      'Back to Collection',
                      style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -6,
            top: -14,
            child: Builder(builder: (ctx) => CloseBadge(onTap: () => Navigator.of(ctx).pop())),
          ),
        ],
      ),
    );
  }
}
