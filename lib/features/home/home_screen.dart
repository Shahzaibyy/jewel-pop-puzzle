import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/progression/shape_collection.dart';
import '../daily/daily_reward_panel.dart';
import '../settings/settings_panel.dart';
import '../shell/main_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSelectTab});

  final ValueChanged<ShellTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        final next = p.highestUnlocked;
        final chest = _nextChest(p.claimedChests);
        final dailyReady = services.progress.dailyClaimable(DateTime.now()) != null;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  CoinPill(coins: p.coins, onTap: () => onSelectTab(ShellTab.shop)),
                  const Spacer(),
                  GoldPill(
                    onTap: () => onSelectTab(ShellTab.levels),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          services.progress.chestReady(chest)
                              ? '${p.totalStars}'
                              : '${p.totalStars} / ${MapChests.starsNeeded(chest)}',
                        ),
                        const SizedBox(width: 6),
                        Badge(
                          isLabelVisible: services.progress.chestReady(chest),
                          smallSize: 9,
                          backgroundColor: AppColors.danger,
                          child: const Icon(Icons.card_giftcard_rounded, color: AppColors.gold, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SquareIconButton(
                    icon: Icons.settings_rounded,
                    onTap: () => showSettingsPanel(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Badge(
                  isLabelVisible: dailyReady,
                  smallSize: 12,
                  backgroundColor: AppColors.danger,
                  child: GoldPill(
                    onTap: () => showDailyRewardPanel(context),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month_rounded, color: AppColors.gold, size: 20),
                        SizedBox(width: 8),
                        Text('Daily'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            const GoldTitle('JEWEL POP-IN', size: 38),
            const SizedBox(height: 6),
            const Text(
              'Gem Sort Puzzle',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 18),
            Flexible(
              flex: 6,
              child: Image.asset('assets/images/ui/jewel_box.png', fit: BoxFit.contain),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _QuickLink(
                    icon: Icons.diamond_outlined,
                    label: 'Gems',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.achievements),
                  ),
                  _QuickLink(
                    icon: Icons.auto_awesome_mosaic_rounded,
                    label: 'Collection',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.collection),
                  ),
                  _QuickLink(
                    icon: Icons.casino_rounded,
                    label: 'Lucky Spin',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.lucky),
                  ),
                  _QuickLink(
                    icon: Icons.inventory_2_rounded,
                    label: 'Mystery',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.mystery),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: GameButton(
                label: next > services.levels.levelCount
                    ? 'ALL LEVELS DONE'
                    : 'PLAY • LEVEL $next',
                height: 62,
                fontSize: 21,
                onPressed: next > services.levels.levelCount
                    ? null
                    : () => Navigator.of(context).pushNamed(AppRoutes.play, arguments: next),
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  static int _nextChest(Set<int> claimed) {
    var c = 1;
    while (claimed.contains(c)) {
      c++;
    }
    return c;
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          SquareIconButton(icon: icon, onTap: onTap, size: 52),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
