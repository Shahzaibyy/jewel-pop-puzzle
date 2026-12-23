import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/progression/daily_reward.dart';

void main() {
  test('first claim is day 1; next day continues; same day is claimed', () {
    expect(DailyCalendar.claimableIndex(lastClaimDay: null, streak: 0, today: 100), 0);
    expect(DailyCalendar.claimableIndex(lastClaimDay: 100, streak: 1, today: 100), isNull);
    expect(DailyCalendar.claimableIndex(lastClaimDay: 100, streak: 1, today: 101), 1);
  });

  test('missing a day resets; after day 7 the cycle restarts', () {
    expect(DailyCalendar.claimableIndex(lastClaimDay: 100, streak: 4, today: 102), 0);
    expect(DailyCalendar.claimableIndex(lastClaimDay: 100, streak: 7, today: 101), 0);
  });
}
