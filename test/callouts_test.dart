import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/game/callouts.dart';

void main() {
  final csv = File('docs/voice/voice_lines.csv').readAsLinesSync();
  String lineFor(String cue) =>
      csv.firstWhere((l) => l.contains(',${cue}_01.ogg,')).split(',').last;

  test('every callout on screen is exactly the word spoken', () {
    final coach = CalloutCoach();
    final seen = <Callout>[
      for (var i = 0; i < 4; i++)
        coach.afterMove(combo: 1, sortedNow: true, unsorted: 3)!,
      coach.afterMove(combo: 1, sortedNow: true, unsorted: 1)!,
      coach.afterMove(combo: 1, sortedNow: false, unsorted: 1, stoneBroken: true)!,
      for (var c = 3; c <= 13; c += 2)
        coach.afterMove(combo: c, sortedNow: false, unsorted: 2)!,
      coach.tension(inDanger: true, movesLeft: 3)!,
      coach.tension(inDanger: true, movesLeft: 1)!,
    ];
    for (final c in seen) {
      expect(File('assets/voice/${c.cue}_01.ogg').existsSync(), isTrue, reason: c.cue);
      expect(lineFor(c.cue).toUpperCase(), c.text.toUpperCase(), reason: c.cue);
    }
  });

  test('quiet on ordinary moves and between combo tiers', () {
    final coach = CalloutCoach();
    expect(coach.afterMove(combo: 1, sortedNow: false, unsorted: 4), isNull);
    expect(coach.afterMove(combo: 4, sortedNow: false, unsorted: 4), isNull);
    expect(coach.tension(inDanger: false, movesLeft: 9), isNull);
    // "Careful!" only when danger starts, not every move in it.
    expect(coach.tension(inDanger: true, movesLeft: 3), isNotNull);
    expect(coach.tension(inDanger: true, movesLeft: 2), isNull);
  });

  test('every win, loss and start cue has takes', () {
    final files = Directory('assets/voice').listSync().map((f) => f.uri.pathSegments.last);
    for (final cue in ['vo_start', 'vo_win1', 'vo_win2', 'vo_win3', 'vo_lose']) {
      expect(files.any((f) => f.startsWith('${cue}_')), isTrue, reason: cue);
    }
  });
}
