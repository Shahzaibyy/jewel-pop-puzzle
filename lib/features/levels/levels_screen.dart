import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../services/ads/banner_slot.dart';
import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/levels/level_def.dart';
import '../../domain/progression/shape_collection.dart';

/// Winding level map from the design: completed levels with stars, the
/// current level glowing gold, locked levels dark, and a star chest after
/// every [MapChests.every] levels. Starts at the bottom (level 1).
class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key, required this.visible});

  /// Scrolls to the current level whenever the tab becomes visible.
  final bool visible;

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

/// A map stop: a level or a chest.
class _Node {
  const _Node.level(this.level) : chest = null;
  const _Node.chest(this.chest) : level = null;
  final int? level;
  final int? chest;
}

class _LevelsScreenState extends State<LevelsScreen> {
  static const _spacing = 108.0;
  static const _bottomPad = 90.0;
  final _scroll = ScrollController();
  List<_Node> _nodes = const [];

  @override
  void initState() {
    super.initState();
    if (widget.visible) _jumpToCurrent();
  }

  @override
  void didUpdateWidget(LevelsScreen old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) _jumpToCurrent();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jumpToCurrent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final current = AppScope.of(context).progress.progress.highestUnlocked;
      final index = _nodes.indexWhere((n) => n.level == current);
      if (index < 0) return;
      final target = index * _spacing - _scroll.position.viewportDimension / 2 + _bottomPad;
      _scroll.jumpTo(target.clamp(0, _scroll.position.maxScrollExtent));
    });
  }

  List<_Node> _buildNodes(int levelCount) => [
    for (var l = 1; l <= levelCount; l++) ...[
      _Node.level(l),
      if (l % MapChests.every == 0 && l < levelCount) _Node.chest(l ~/ MapChests.every),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    if (_nodes.isEmpty) _nodes = _buildNodes(services.levels.levelCount);
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  CoinPill(coins: p.coins),
                  const Expanded(child: GoldTitle('LEVELS', size: 26)),
                  GoldPill(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
                        const SizedBox(width: 4),
                        Text('${p.totalStars}/${services.levels.levelCount * 3}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = box.maxWidth;
                  final height = _nodes.length * _spacing + _bottomPad * 2;
                  Offset center(int i) => Offset(
                    width / 2 + math.sin(i * 0.95) * width * 0.24,
                    height - _bottomPad - i * _spacing,
                  );
                  return SingleChildScrollView(
                    controller: _scroll,
                    reverse: true,
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PathPainter([
                                for (var i = 0; i < _nodes.length; i++) center(i),
                              ]),
                            ),
                          ),
                          for (var i = 0; i < _nodes.length; i++)
                            _positioned(context, center(i), _nodes[i]),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const BannerSlot(),
          ],
        );
      },
    );
  }

  Widget _positioned(BuildContext context, Offset c, _Node node) {
    const box = 150.0;
    return Positioned(
      left: c.dx - box / 2,
      top: c.dy - box / 2,
      width: box,
      height: box,
      child: Center(
        child: node.level != null ? _LevelNode(level: node.level!) : _ChestNode(chest: node.chest!),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final p = services.progress.progress;
    final stars = p.starsFor(level);
    final current = level == p.highestUnlocked && stars == 0;
    final locked = level > p.highestUnlocked;
    final tier = services.levels.tierOf(level);
    final size = current ? 84.0 : 62.0;
    final (Color a, Color b) = current
        ? (const Color(0xFFFFE9A6), AppColors.goldDeep)
        : locked
        ? (const Color(0xFF2A2647), const Color(0xFF1A1730))
        : stars == 3
        ? (const Color(0xFF34D399), AppColors.successDark)
        : (const Color(0xFF5B8DEF), AppColors.blueDark);
    return GestureDetector(
      onTap: () {
        if (locked) {
          showToast(context, 'Finish level ${p.highestUnlocked} first');
          return;
        }
        Navigator.of(context).pushNamed(AppRoutes.play, arguments: level);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(center: const Alignment(-0.3, -0.4), colors: [a, b]),
                  border: Border.all(
                    color: locked ? const Color(0xFF3A3560) : Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    if (current) BoxShadow(color: AppColors.gold.withValues(alpha: 0.6), blurRadius: 28),
                    const BoxShadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 6),
                  ],
                ),
                child: Text(
                  '$level',
                  style: TextStyle(
                    color: current ? const Color(0xFF5A3D00) : (locked ? AppColors.textMuted : Colors.white),
                    fontWeight: FontWeight.w900,
                    fontSize: current ? 32 : 24,
                  ),
                ),
              ),
              if (locked)
                const Positioned(
                  right: -2,
                  bottom: -2,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: Color(0xFF15122B),
                    child: Icon(Icons.lock_rounded, size: 13, color: AppColors.textMuted),
                  ),
                ),
              if (tier != LevelTier.normal && !locked)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: tier == LevelTier.hard ? AppColors.danger : const Color(0xFF8E44D8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tier == LevelTier.hard ? 'HARD' : 'SPECIAL',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (current)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2F10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outline),
              ),
              child: const Text(
                'PLAY',
                style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            )
          else if (stars > 0)
            StarRow(stars: stars, size: 16),
        ],
      ),
    );
  }
}

class _ChestNode extends StatelessWidget {
  const _ChestNode({required this.chest});
  final int chest;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final progress = services.progress;
    final claimed = progress.progress.claimedChests.contains(chest);
    final ready = progress.chestReady(chest);
    final need = MapChests.starsNeeded(chest);
    return GestureDetector(
      onTap: () async {
        if (claimed) return;
        if (!ready) {
          showToast(
            context,
            progress.progress.highestUnlocked <= MapChests.afterLevel(chest)
                ? 'Clear level ${MapChests.afterLevel(chest)} to reach this chest'
                : 'Collect $need stars to open this chest',
          );
          return;
        }
        final booster = await progress.claimChest(chest);
        if (booster != null && context.mounted) {
          showToast(context, 'Chest opened: +${MapChests.coins} coins and +1 ${booster.label}');
        }
      },
      child: Opacity(
        opacity: claimed ? 0.45 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gold, width: 2),
                boxShadow: [
                  if (ready) BoxShadow(color: AppColors.gold.withValues(alpha: 0.6), blurRadius: 22),
                ],
              ),
              child: Icon(
                claimed ? Icons.check_rounded : Icons.card_giftcard_rounded,
                color: AppColors.gold,
                size: 30,
              ),
            ),
            const SizedBox(height: 4),
            GoldPill(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Text('★ $need', style: const TextStyle(fontSize: 13, color: AppColors.gold)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashed gold trail through the node centers.
class _PathPainter extends CustomPainter {
  _PathPainter(this.points);
  final List<Offset> points;

  final Paint _paint = Paint()
    ..color = AppColors.goldDeep
    ..strokeWidth = 5
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i], b = points[i + 1];
      final len = (b - a).distance;
      const dash = 10.0, gap = 10.0;
      for (var d = 34.0; d < len - 34; d += dash + gap) {
        canvas.drawLine(
          Offset.lerp(a, b, d / len)!,
          Offset.lerp(a, b, math.min(d + dash, len - 34) / len)!,
          _paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.points != points;
}
