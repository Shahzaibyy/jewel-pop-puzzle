/// Booster types. Inventory lives in player progress; usage in the session.
///
/// - [hint]: highlights the best next move (from the solver).
/// - [undo]: steps back one move.
/// - [extraSlots]: opens 4 more tray slots once per attempt.
/// - [magnet]: plays the next best moves for free (they don't count).
/// - [hammer]: smashes one stone immediately.
enum Booster {
  hint('Hint', 120),
  undo('Undo', 80),
  extraSlots('+4 Slots', 100),
  magnet('Magnet', 150),
  hammer('Hammer', 150);

  const Booster(this.label, this.coinPrice);

  final String label;

  /// Coins to buy one when the player has none left.
  final int coinPrice;
}
