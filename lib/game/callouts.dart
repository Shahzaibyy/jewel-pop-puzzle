/// Words shown on the board and spoken by the voice: always the same word.
///
/// The voice rewards smart play and raises the tension when it matters,
/// without narrating every tap:
/// - combo words at each new tier (Nice! at 3 in a row, Great! at 5 ...);
/// - a word when a color is sorted, and "One color left!" near the end;
/// - "Careful!" when moves or the bracket run low, "Last move!" at one;
/// - "Smash!" when a stone breaks.
library;

/// One callout: the text drawn on the board and its voice cue.
typedef Callout = ({String text, String cue});

const List<String> praiseWords = [
  'Nice!',
  'Great!',
  'Sweet!',
  'Brilliant!',
  'Dazzling!',
  'Spectacular!',
];

String _cue(String word) =>
    'vo_${word.toLowerCase().replaceAll(RegExp('[^a-z]'), '')}';

/// The combo word for [combo] consecutive direct moves (null below 3).
String? praiseFor(int combo) {
  if (combo < 3) return null;
  final i = ((combo - 3) ~/ 2).clamp(0, praiseWords.length - 1);
  return praiseWords[i];
}

/// Tracks one attempt and picks what to say after each change.
class CalloutCoach {
  static const _sortedWords = ['SORTED!', 'PERFECT!', 'SMART MOVE!', 'GENIUS!'];

  int _sorted = 0;
  bool _saidOneLeft = false;
  bool _wasInDanger = false;
  bool _saidLastMove = false;

  void reset() {
    _sorted = 0;
    _saidOneLeft = false;
    _wasInDanger = false;
    _saidLastMove = false;
  }

  /// Callout for a move. [combo] is the direct-move streak after it,
  /// [sortedNow] whether it completed a color, [unsorted] colors still
  /// unsorted, [stoneBroken] whether a stone broke.
  Callout? afterMove({
    required int combo,
    required bool sortedNow,
    required int unsorted,
    bool stoneBroken = false,
  }) {
    if (sortedNow && unsorted == 1 && !_saidOneLeft) {
      _saidOneLeft = true;
      _sorted++;
      return (text: 'ONE COLOR LEFT!', cue: 'vo_onecolor');
    }
    if (sortedNow && unsorted > 0) {
      final word = _sortedWords[_sorted % _sortedWords.length];
      _sorted++;
      return (text: word, cue: _cue(word.replaceAll(' ', '')));
    }
    if (stoneBroken) return (text: 'SMASH!', cue: 'vo_smash');
    // Speak a combo word only when it changes tier (3, 5, 7 ...).
    final word = praiseFor(combo);
    if (word != null && (combo - 3).isEven) {
      return (text: word, cue: _cue(word));
    }
    return null;
  }

  /// Tension callout as the state changes (null if nothing new).
  Callout? tension({required bool inDanger, required int movesLeft}) {
    Callout? c;
    if (movesLeft == 1 && !_saidLastMove) {
      _saidLastMove = true;
      c = (text: 'LAST MOVE!', cue: 'vo_lastmove');
    } else if (inDanger && !_wasInDanger) {
      c = (text: 'CAREFUL!', cue: 'vo_careful');
    }
    _wasInDanger = inDanger;
    return c;
  }
}
