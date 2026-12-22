/// Collectible gemstones. One piece is earned per level win; a gem is
/// complete at [GemCollection.piecesPerGem] pieces, then the next unlocks.
enum Gemstone { ruby, diamond, emerald, sapphire, amethyst, topaz }

class GemCollection {
  const GemCollection(this.totalPieces);

  static const piecesPerGem = 6;

  /// Total pieces earned so far (one per level won for the first time).
  final int totalPieces;

  int piecesOf(Gemstone gem) {
    final start = gem.index * piecesPerGem;
    final n = totalPieces - start;
    if (n <= 0) return 0;
    return n > piecesPerGem ? piecesPerGem : n;
  }

  bool isUnlocked(Gemstone gem) => piecesOf(gem) == piecesPerGem;

  /// Gem currently being filled, or null when all are complete.
  Gemstone? get active {
    final index = totalPieces ~/ piecesPerGem;
    return index < Gemstone.values.length ? Gemstone.values[index] : null;
  }

  int get unlockedCount => Gemstone.values.where(isUnlocked).length;
}
