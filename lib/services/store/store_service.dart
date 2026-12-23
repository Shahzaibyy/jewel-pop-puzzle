import 'package:flutter/foundation.dart';

/// Products sold in the Shop. Ids match the Play Console product ids.
enum Product {
  starterPack('starter_pack', r'$4.99'),
  removeAds('remove_ads', r'$2.99'),
  boosterBundle('booster_bundle', r'$3.99'),
  pouchOfCoins('coins_500', r'$0.99'),
  chestOfCoins('coins_2800', r'$4.99'),
  vaultOfCoins('coins_6500', r'$9.99');

  const Product(this.id, this.fallbackPrice);
  final String id;

  /// Shown until the store returns localized prices.
  final String fallbackPrice;
}

/// In-app purchase abstraction. Google Play Billing (in_app_purchase) plugs
/// in here; the Shop never imports a billing SDK directly.
abstract interface class StoreService {
  bool get available;
  String price(Product p);

  /// Returns true when the purchase completed and should be granted.
  Future<bool> buy(Product p);
  Future<List<Product>> restore();
}

/// Default until billing is wired: purchases succeed only in debug builds
/// (so testers can try the whole flow) and are unavailable in release.
class DebugStoreService implements StoreService {
  @override
  bool get available => kDebugMode;

  @override
  String price(Product p) => p.fallbackPrice;

  @override
  Future<bool> buy(Product p) async => kDebugMode;

  @override
  Future<List<Product>> restore() async => const [];
}
