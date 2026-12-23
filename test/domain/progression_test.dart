import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/progression/gem_collection.dart';
import 'package:jewel_pop/domain/progression/star_rating.dart';
import 'package:jewel_pop/services/ads/ad_service.dart';

void main() {
  group('starRating', () {
    test('3 stars within par and no boosters', () {
      expect(starRating(moves: 10, par: 10, boostersUsed: 0), 3);
    });
    test('2 stars with boosters or within 125% of par', () {
      expect(starRating(moves: 10, par: 10, boostersUsed: 1), 2);
      expect(starRating(moves: 12, par: 10, boostersUsed: 0), 2);
    });
    test('1 star otherwise', () {
      expect(starRating(moves: 13, par: 10, boostersUsed: 0), 1);
    });
  });

  group('GemCollection', () {
    test('fills gems in order', () {
      const c = GemCollection(8);
      expect(c.piecesOf(Gemstone.ruby), 6);
      expect(c.isUnlocked(Gemstone.ruby), isTrue);
      expect(c.piecesOf(Gemstone.diamond), 2);
      expect(c.active, Gemstone.diamond);
      expect(c.unlockedCount, 1);
    });
    test('active is null when everything is collected', () {
      final c = GemCollection(Gemstone.values.length * GemCollection.piecesPerGem);
      expect(c.active, isNull);
    });
  });

  test('InterstitialPolicy respects start level and frequency', () {
    final policy = InterstitialPolicy(every: 2, fromLevel: 3);
    expect(policy.shouldShowAfter(1), isFalse);
    expect(policy.shouldShowAfter(3), isFalse);
    expect(policy.shouldShowAfter(4), isTrue);
    expect(policy.shouldShowAfter(5), isFalse);
    expect(policy.shouldShowAfter(6), isTrue);
  });
}

