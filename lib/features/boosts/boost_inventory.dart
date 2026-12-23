import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/puzzle/booster.dart';
import '../daily/daily_reward_panel.dart';

/// Compact strip of owned booster counts.
class BoostInventory extends StatelessWidget {
  const BoostInventory({super.key, required this.counts});
  final Map<Booster, int> counts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final b in Booster.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(boosterIcon(b), color: AppColors.gold, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${counts[b] ?? 0}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

String prizeText(Map<Booster, int> prize) =>
    prize.entries.map((e) => '+${e.value} ${e.key.label}').join(', ');
