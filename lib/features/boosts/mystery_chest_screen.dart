import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/progression/lucky_wheel.dart';
import '../collection/sub_screen_scaffold.dart';
import '../daily/daily_reward_panel.dart';

/// Open a chest for one random booster.
class MysteryChestScreen extends StatefulWidget {
  const MysteryChestScreen({super.key});

  @override
  State<MysteryChestScreen> createState() => _MysteryChestScreenState();
}

class _MysteryChestScreenState extends State<MysteryChestScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  final _rng = math.Random();
  bool _opening = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_opening) return;
    final services = AppScope.of(context);
    if (!await services.progress.spendGems(LuckyWheel.gemCost)) {
      if (mounted) showToast(context, 'You need a gem to open the chest. Earn gems with 3-star clears!');
      return;
    }
    setState(() => _opening = true);
    await _shake.forward(from: 0);
    final booster = LuckyWheel.chestPrizes[_rng.nextInt(LuckyWheel.chestPrizes.length)];
    await services.progress.grantBooster(booster);
    if (!mounted) return;
    setState(() => _opening = false);
    await showGamePanel<void>(
      context,
      GoldPanel(
        highlight: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldTitle('YOU GOT', size: 24),
            const SizedBox(height: 14),
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF141226),
              child: Icon(boosterIcon(booster), color: AppColors.gold, size: 42),
            ),
            const SizedBox(height: 10),
            Text(
              '+1 ${booster.label}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (ctx) => GameButton(label: 'NICE!', height: 50, onPressed: () => Navigator.of(ctx).pop()),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        return SubScreenScaffold(
          title: 'MYSTERY BOOSTS',
          trailing: GemPill(gems: p.gems),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _shake,
                      builder: (_, child) => Transform.rotate(
                        angle: math.sin(_shake.value * math.pi * 8) * 0.06 * (1 - _shake.value),
                        child: Transform.scale(scale: 1 + 0.08 * math.sin(_shake.value * math.pi), child: child),
                      ),
                      child: Image.asset('assets/images/ui/mystery_chest.png', width: 280),
                    ),
                  ),
                ),
                const Text(
                  'Open to receive a random booster!',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                ),
                const SizedBox(height: 14),
                GoldPanel(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Text(
                        'POSSIBLE BOOSTERS',
                        style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (final b in LuckyWheel.chestPrizes)
                            Column(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: const Color(0xFF141226),
                                  child: Icon(boosterIcon(b), color: AppColors.gold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b.label,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GameButton(
                  label: 'OPEN CHEST • ${LuckyWheel.gemCost} GEM',
                  icon: Icons.diamond,
                  onPressed: _opening ? null : _open,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Random booster added directly to your inventory',
                  style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
