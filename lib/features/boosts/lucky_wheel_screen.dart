import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/progression/lucky_wheel.dart';
import '../collection/sub_screen_scaffold.dart';
import 'boost_inventory.dart';

/// Spin for a random booster prize. The prize is picked first, then the
/// wheel animates to land on it (never the other way round).
class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  final _rng = math.Random();
  double _from = 0;
  double _to = 0;
  bool _spinning = false;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_spinning) return;
    final services = AppScope.of(context);
    // Out of gems: the button offers one free spin for a video instead.
    if (services.progress.progress.gems < LuckyWheel.gemCost) {
      if (!await services.rewarded()) {
        if (mounted) showToast(context, 'No video right now. Earn gems with 3-star clears!');
        return;
      }
    } else if (!await services.progress.spendGems(LuckyWheel.gemCost)) {
      return;
    }
    if (!mounted) return;
    final index = _rng.nextInt(LuckyWheel.slices.length);
    setState(() {
      _spinning = true;
      _from = _to % 1;
      _to = LuckyWheel.stopTurns(index);
    });
    await _spin.forward(from: 0);
    final prize = LuckyWheel.slices[index];
    await services.progress.grantBoosters(prize);
    if (!mounted) return;
    setState(() => _spinning = false);
    showToast(context, 'You won ${prizeText(prize)}!');
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        return SubScreenScaffold(
          title: 'LUCKY BOOSTS',
          trailing: GemPill(gems: p.gems),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Column(
              children: [
                const Text(
                  'Use your gems to spin for random boosters!',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final s = box.maxWidth;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset('assets/images/ui/wheel_rim_a.png', width: s),
                              AnimatedBuilder(
                                animation: _spin,
                                builder: (_, child) {
                                  final t = Curves.easeOutQuart.transform(_spin.value);
                                  final turns = _from + (_to - _from) * t;
                                  return Transform.rotate(angle: turns * 2 * math.pi, child: child);
                                },
                                child: Image.asset('assets/images/ui/wheel_slices.png', width: s * 0.86),
                              ),
                              Image.asset('assets/images/ui/wheel_bulbs.png', width: s * 0.98),
                              Image.asset('assets/images/ui/wheel_hub.png', width: s * 0.2),
                              Positioned(
                                top: -s * 0.02,
                                child: Image.asset('assets/images/ui/wheel_pointer.png', width: s * 0.11),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                BoostInventory(counts: p.boosters),
                const SizedBox(height: 14),
                GameButton(
                  label: p.gems >= LuckyWheel.gemCost
                      ? 'SPIN WHEEL • ${LuckyWheel.gemCost} GEM'
                      : '▶ FREE SPIN • WATCH VIDEO',
                  icon: p.gems >= LuckyWheel.gemCost ? Icons.diamond : Icons.play_circle_fill_rounded,
                  onPressed: _spinning ? null : _go,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Every spin guarantees 1 random booster!',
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
