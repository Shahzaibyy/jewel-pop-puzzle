import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/progression/daily_reward.dart';
import '../../domain/puzzle/booster.dart';

Future<void> showDailyRewardPanel(BuildContext context) =>
    showGamePanel<void>(context, const _DailyRewardPanel());

IconData boosterIcon(Booster b) => switch (b) {
  Booster.hint => Icons.lightbulb_rounded,
  Booster.undo => Icons.undo_rounded,
  Booster.extraSlots => Icons.add_box_outlined,
  Booster.magnet => Icons.bolt_rounded,
  Booster.hammer => Icons.hardware_rounded,
};

String rewardText(DailyReward r) {
  final parts = <String>[
    for (final e in r.boosters.entries) '+${e.value} ${e.key.label}',
    if (r.coins > 0) '${r.boosters.isEmpty ? '+' : ''}${r.coins} Coins',
    if (r.gems > 0) '+${r.gems} Gems',
  ];
  return parts.join(r.boosters.isNotEmpty && r.coins > 0 ? ' & ' : '\n');
}

class _DailyRewardPanel extends StatelessWidget {
  const _DailyRewardPanel();

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final progress = services.progress;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final p = progress.progress;
        final now = DateTime.now();
        final claimable = progress.dailyClaimable(now);
        final today = DailyCalendar.currentIndex(
          lastClaimDay: p.lastDailyDay,
          streak: p.dailyStreak,
          today: DailyCalendar.dayNumber(now),
        );
        Future<void> claim(int multiplier) async {
          if (multiplier == 2 && !await services.rewarded()) {
            if (context.mounted) showToast(context, 'No video available right now. Try again later.');
            return;
          }
          final reward = await progress.claimDaily(now, multiplier: multiplier);
          if (reward != null && context.mounted) {
            Navigator.of(context).pop();
            showToast(context, 'Claimed: ${rewardText(reward).replaceAll('\n', ' ')}');
          }
        }

        return GoldPanel(
          highlight: true,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: AppColors.gold, size: 28),
                  const SizedBox(width: 6),
                  const Expanded(child: GoldTitle('DAILY REWARD', size: 26, align: TextAlign.left)),
                  CloseBadge(onTap: () => Navigator.of(context).pop()),
                ],
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.82,
                children: [
                  for (var i = 0; i < 6; i++)
                    _DayCard(
                      day: i + 1,
                      reward: DailyCalendar.days[i],
                      isToday: i == today && claimable != null,
                      claimed: claimable == null ? i <= today : i < today,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFB0102C), Color(0xFF7A0A1E)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: today == 6 && claimable != null ? AppColors.gold : const Color(0xFFE23D5B),
                    width: 2,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.card_giftcard_rounded, color: AppColors.gold, size: 36),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DAY 7 • GRAND CHEST',
                            style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                          Text(
                            '500 Coins + 2 Boosters',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.diamond_rounded, color: AppColors.gold),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (claimable != null) ...[
                GameButton(
                  label: 'CLAIM ×2 (WATCH AD)',
                  style: GameButtonStyle.gold,
                  icon: Icons.play_circle_fill_rounded,
                  onPressed: () => claim(2),
                ),
                const SizedBox(height: 10),
                GameButton(label: 'CLAIM', style: GameButtonStyle.dark, onPressed: () => claim(1)),
              ] else
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Come back tomorrow for your next reward!',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.reward, required this.isToday, required this.claimed});

  final int day;
  final DailyReward reward;
  final bool isToday;
  final bool claimed;

  @override
  Widget build(BuildContext context) {
    final future = !isToday && !claimed;
    final icon = reward.boosters.isNotEmpty ? boosterIcon(reward.boosters.keys.first) : null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF141226),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isToday ? AppColors.gold : const Color(0xFF3A3560),
          width: isToday ? 2.4 : 1.2,
        ),
      ),
      child: Opacity(
        opacity: future ? 0.55 : 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.goldDeep, borderRadius: BorderRadius.circular(8)),
                child: const Text(
                  'TODAY',
                  style: TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900, fontSize: 12),
                ),
              )
            else
              Text('Day $day', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            if (icon != null)
              Icon(icon, color: AppColors.gold, size: 28)
            else
              const CoinIcon(size: 28),
            Text(
              rewardText(reward),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (claimed)
              const Icon(Icons.check_circle_rounded, color: AppColors.gold, size: 18)
            else if (future)
              const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted, size: 16)
            else
              const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
