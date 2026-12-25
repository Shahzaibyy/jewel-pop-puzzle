import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/puzzle/booster.dart';
import '../../services/ads/banner_slot.dart';
import '../daily/daily_reward_panel.dart' show boosterIcon;

/// Shop: no real money. Free rewards for watching a short video (opt-in,
/// the reward is named on the button, capped per day), and boosters bought
/// with coins earned by playing.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  /// Video rewards, in order: what the player gets for one video.
  static const _videoRewards = <_VideoReward>[
    _VideoReward('+75 Coins', 'Spend them on boosters', Icons.monetization_on_rounded, coins: 75),
    _VideoReward('+1 Gem', 'One spin of the Lucky wheel', Icons.diamond_rounded, gems: 1),
    _VideoReward('Hint + Undo', 'Two boosters for a tricky level', Icons.lightbulb_rounded,
        boosters: {Booster.hint: 1, Booster.undo: 1}),
    _VideoReward('+4 Slots', 'Room to breathe when the tray fills', Icons.add_box_outlined,
        boosters: {Booster.extraSlots: 1}),
  ];

  static Future<void> _watch(BuildContext context, _VideoReward reward) async {
    final services = AppScope.of(context);
    final progress = services.progress;
    if (progress.adRewardsLeft(DateTime.now()) <= 0) {
      showToast(context, 'That\'s all the free videos for today. Come back tomorrow!');
      return;
    }
    if (!await services.rewarded()) {
      if (context.mounted) showToast(context, 'No video available right now. Try again soon.');
      return;
    }
    await progress.noteAdReward(DateTime.now());
    if (reward.coins > 0) await progress.addCoins(reward.coins);
    if (reward.gems > 0) await progress.addGems(reward.gems);
    if (reward.boosters.isNotEmpty) await progress.grantBoosters(reward.boosters);
    services.analytics.logEvent('rewarded_shop', {'reward': reward.title});
    if (context.mounted) showToast(context, '${reward.title} added!');
  }

  static Future<void> _buy(BuildContext context, Booster booster) async {
    final progress = AppScope.of(context).progress;
    if (!await progress.spendCoins(booster.coinPrice)) {
      if (context.mounted) showToast(context, 'Not enough coins. Watch a video for +75 coins!');
      return;
    }
    await progress.grantBooster(booster);
    if (context.mounted) showToast(context, '${booster.label} added!');
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        final left = services.progress.adRewardsLeft(DateTime.now());
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  Row(
                    children: [
                      const GoldTitle('SHOP', size: 34, align: TextAlign.left),
                      const Spacer(),
                      CoinPill(coins: p.coins),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GoldPanel(
                    highlight: true,
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(child: Text('FREE REWARDS', style: _cardTitle)),
                            Text(
                              '$left of ${services.progress.adRewardsPerDayLabel} left today',
                              style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Watch a short video to claim',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        for (final r in _videoRewards)
                          _Row(
                            icon: r.icon,
                            title: r.title,
                            subtitle: r.subtitle,
                            button: _ActionButton(
                              label: '▶ FREE',
                              green: true,
                              onTap: left > 0 ? () => _watch(context, r) : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GoldPanel(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BOOSTERS', style: _cardTitle),
                        const SizedBox(height: 4),
                        const Text(
                          'Buy with coins you earn by playing',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        for (final b in Booster.values)
                          _Row(
                            icon: boosterIcon(b),
                            title: b.label,
                            subtitle: 'You have ${p.boosterCount(b)}',
                            button: _ActionButton(
                              label: '${b.coinPrice}',
                              coin: true,
                              onTap: () => _buy(context, b),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const BannerSlot(),
          ],
        );
      },
    );
  }
}

class _VideoReward {
  const _VideoReward(
    this.title,
    this.subtitle,
    this.icon, {
    this.coins = 0,
    this.gems = 0,
    this.boosters = const {},
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final int coins;
  final int gems;
  final Map<Booster, int> boosters;
}

const _cardTitle = TextStyle(
  color: AppColors.goldDeep,
  fontWeight: FontWeight.w900,
  fontSize: 21,
  letterSpacing: 0.4,
);

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.subtitle, required this.button});
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget button;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF141226),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.gold, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        button,
      ],
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onTap, this.green = false, this.coin = false});

  final String label;
  final VoidCallback? onTap;
  final bool green;
  final bool coin;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          width: 96,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: green ? AppColors.success : AppColors.goldDeep,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (coin) ...[const CoinIcon(size: 16), const SizedBox(width: 4)],
              Text(
                label,
                style: TextStyle(
                  color: green ? Colors.white : const Color(0xFF3A2A00),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
