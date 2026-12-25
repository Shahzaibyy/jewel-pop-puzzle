import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/puzzle/booster.dart';
import '../../daily/daily_reward_panel.dart';

/// Four booster buttons. Shows the owned count, the coin price, or
/// "▶ FREE" (a rewarded video) when the player can't afford it. Otherwise the coin price when
/// none are left. The fourth slot is Hammer on stone levels, else Magnet.
class BoosterBar extends StatelessWidget {
  const BoosterBar({
    super.key,
    required this.items,
    required this.counts,
    this.coins = 1 << 30,
    required this.onUse,
    this.active,
  });

  final List<Booster> items;
  final Map<Booster, int> counts;

  /// Coins owned: a booster the player can't afford offers a free video.
  final int coins;
  final ValueChanged<Booster> onUse;

  /// Booster in an armed state (hammer waiting for a stone tap).
  final Booster? active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      child: Row(
        children: [
          for (final b in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: _BoosterButton(
                  booster: b,
                  count: counts[b] ?? 0,
                  adOffer: (counts[b] ?? 0) == 0 && coins < b.coinPrice,
                  active: active == b,
                  onTap: () => onUse(b),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.booster,
    required this.count,
    this.adOffer = false,
    required this.active,
    required this.onTap,
  });

  final Booster booster;
  final int count;

  /// Shows "▶ FREE": tapping plays a rewarded video for one use.
  final bool adOffer;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 72,
            width: double.infinity,
            decoration: BoxDecoration(
              color: active ? const Color(0xFF3A2F10) : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: active ? AppColors.gold : AppColors.outline, width: active ? 2.4 : 1.6),
              boxShadow: [
                if (active) BoxShadow(color: AppColors.gold.withValues(alpha: 0.5), blurRadius: 14),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(boosterIcon(booster), color: AppColors.gold, size: 26),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    booster.label,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -4,
            top: -8,
            child: active
                ? const CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.surface,
                    child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
                  )
                : count > 0
                ? Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.goldDeep,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  )
                : adOffer
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: const Text(
                      '▶ FREE',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.goldDeep,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CoinIcon(size: 12),
                        const SizedBox(width: 3),
                        Text(
                          '${booster.coinPrice}',
                          style: const TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900, fontSize: 12),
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
