import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../domain/puzzle/booster.dart';
import '../../services/store/store_service.dart';

/// Shop from the design: starter pack, remove ads, booster bundle and
/// three coin packs. Purchases go through [StoreService].
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static Future<void> buy(BuildContext context, Product product) async {
    final services = AppScope.of(context);
    if (!services.store.available) {
      showToast(context, 'The store is not available yet');
      return;
    }
    if (!await services.store.buy(product)) return;
    final progress = services.progress;
    switch (product) {
      case Product.starterPack:
        await progress.addCoins(1000);
        await progress.grantBoosters({for (final b in Booster.values) b: 2});
        await progress.setNoAds();
      case Product.removeAds:
        await progress.setNoAds();
      case Product.boosterBundle:
        await progress.grantBoosters({
          Booster.hint: 3,
          Booster.undo: 1,
          Booster.extraSlots: 1,
          Booster.magnet: 1,
        });
      case Product.pouchOfCoins:
        await progress.addCoins(500);
      case Product.chestOfCoins:
        await progress.addCoins(2800);
      case Product.vaultOfCoins:
        await progress.addCoins(6500);
    }
    services.analytics.logEvent('purchase', {'product': product.id});
    if (context.mounted) showToast(context, 'Purchase complete!');
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final store = services.store;
    return ListenableBuilder(
      listenable: services.progress,
      builder: (context, _) {
        final p = services.progress.progress;
        return ListView(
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                GoldPanel(
                  highlight: true,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('STARTER PACK', style: _cardTitle),
                            const SizedBox(height: 10),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _Chip(icon: CoinIcon(size: 18), label: '1,000'),
                                _Chip(
                                  icon: Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
                                  label: '2× Boosters',
                                ),
                                _Chip(
                                  icon: Icon(Icons.verified_user_rounded, color: AppColors.lilac, size: 18),
                                  label: 'No Ads',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _PriceButton(
                        price: store.price(Product.starterPack),
                        onTap: () => buy(context, Product.starterPack),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: const BoxDecoration(
                      color: AppColors.goldDeep,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(26),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'BEST VALUE',
                      style: TextStyle(color: Color(0xFF3A2A00), fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GoldPanel(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF141226),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.shield_rounded, color: AppColors.lilac, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.noAds ? 'ADS REMOVED' : 'REMOVE ADS',
                          style: _cardTitle.copyWith(color: Colors.white),
                        ),
                        const Text('No Interstitial Ads', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  _PriceButton(
                    price: p.noAds ? 'Owned' : store.price(Product.removeAds),
                    lilac: true,
                    onTap: p.noAds ? null : () => buy(context, Product.removeAds),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GoldPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('BOOSTER BUNDLE', style: _cardTitle)),
                      _PriceButton(
                        price: store.price(Product.boosterBundle),
                        small: true,
                        onTap: () => buy(context, Product.boosterBundle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      _BundleItem(icon: Icons.lightbulb_rounded, label: '3× Hint'),
                      _BundleItem(icon: Icons.undo_rounded, label: 'Undo'),
                      _BundleItem(icon: Icons.add_box_outlined, label: '+4 Slots'),
                      _BundleItem(icon: Icons.bolt_rounded, label: 'Magnet'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final (product, name, coins, icon) in const [
                  (Product.pouchOfCoins, 'Pouch of\nGems', '500', Icons.monetization_on_rounded),
                  (Product.chestOfCoins, 'Chest of\nGems', '2,800', Icons.savings_rounded),
                  (Product.vaultOfCoins, 'Vault of\nGems', '6,500', Icons.diamond_rounded),
                ]) ...[
                  Expanded(
                    child: GoldPanel(
                      padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
                      radius: 20,
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFF141226),
                            child: Icon(icon, color: AppColors.gold, size: 28),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '$coins Coins',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 10),
                          _PriceButton(
                            price: store.price(product),
                            outline: true,
                            onTap: () => buy(context, product),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (product != Product.vaultOfCoins) const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () async {
                  final restored = await store.restore();
                  if (context.mounted) {
                    showToast(
                      context,
                      restored.isEmpty ? 'Nothing to restore' : 'Restored ${restored.length} purchases',
                    );
                  }
                },
                child: const Text(
                  'Restore Purchases',
                  style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

const _cardTitle = TextStyle(
  color: AppColors.goldDeep,
  fontWeight: FontWeight.w900,
  fontSize: 21,
  letterSpacing: 0.4,
);

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFF141226),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _BundleItem extends StatelessWidget {
  const _BundleItem({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141226),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

class _PriceButton extends StatelessWidget {
  const _PriceButton({
    required this.price,
    required this.onTap,
    this.lilac = false,
    this.small = false,
    this.outline = false,
  });

  final String price;
  final VoidCallback? onTap;
  final bool lilac;
  final bool small;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 18, vertical: small ? 8 : 14),
        decoration: BoxDecoration(
          color: outline ? const Color(0xFF141226) : (lilac ? AppColors.lilac : AppColors.goldDeep),
          borderRadius: BorderRadius.circular(12),
          border: outline ? Border.all(color: AppColors.outline, width: 1.4) : null,
        ),
        child: Text(
          price,
          style: TextStyle(
            color: outline ? AppColors.gold : (lilac ? AppColors.surface : const Color(0xFF3A2A00)),
            fontWeight: FontWeight.w900,
            fontSize: small ? 17 : 19,
          ),
        ),
      ),
    );
  }
}
