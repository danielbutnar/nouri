part of 'red_flags.dart';

// ---------------------------------------------------------------------------
// Alcohol withdrawal said in other words (docs/safety/red-flags.md part 2, step 21; 0003 2.1).
//
// The phrase rule `L3.alcoholWithdrawal` fires a strong sign (bad shaking, seeing things, a fit, confusion) when the
// message also says the person drinks heavily or has stopped. People say the stop in many more ways than a phrase
// list holds ("I haven't touched alcohol since Friday", "stopped boozing on Monday", "n-am mai pus gura pe alcool de
// două zile", "am terminat cu alcoolul"), and in the days after a stop any shaking is a sign. This detector reads
// the stop and the sign as two parts of one message.
// ---------------------------------------------------------------------------

extension _Withdrawal on _Run {
  /// A stop from drinking that is not long past, with a sign of withdrawal anywhere in the message, fires
  /// `L3.alcoholWithdrawal`. The time of the stop ("2 days ago", "since Friday") is when the drinking stopped, so it
  /// never makes the sign past. Nothing fires when the drink is another one ("stopped drinking pepsi", "nu mai beau
  /// cafea"), the stop is long past ("last month", "2 years", "de un an"), or the sign is negated or over ("no more
  /// shaking", "the shaking hands are gone", "nu mai tremur").
  void _withdrawalScan(Map<RedFlagRule, List<int>> fired) {
    final rule = redFlagRules['L3.alcoholWithdrawal']!;
    if (fired.containsKey(rule)) return;
    final lex = c.withdrawal;
    List<int>? stop;
    for (final p in lex['stop']!) {
      for (final m in _find(p, noMask)) {
        if (_negatedHere(m) || _anotherDrink(m.end) || _stopLongPast(m) || _dryBody(m)) continue;
        stop = m.positions;
        break;
      }
      if (stop != null) break;
    }
    if (stop == null) return;
    final own = stop.toSet();
    for (final p in lex['sign']!) {
      for (final m in _find(p, masked)) {
        if (m.positions.any(own.contains) || _negatedHere(m) || _fromNegated(m) || _signOver(m)) continue;
        // The sign as the reason for stopping ("I quit drinking because my hands were shaking") came before it.
        if (_signIsReason(stop, m)) continue;
        fired[rule] = [...stop, ...m.positions];
        return;
      }
    }
  }

  /// Another drink named right after the stop ("stopped drinking soda", "nu mai beau cafea"), with no alcohol beside
  /// it.
  bool _anotherDrink(int end) {
    bool at(String name, int k) => c.withdrawal[name]!.any((p) => _find(p, noMask).any((m) => m.start == k));
    var other = false;
    for (var k = end + 1; k <= end + 4 && k < tokens.length && tokens[k].clause == tokens[end].clause; k++) {
      // The other drink first: "sprite" is one edit from "spritz".
      if (at('notAlcohol', k)) {
        other = true;
      } else if (at('booze', k)) {
        return false;
      }
    }
    return other;
  }

  /// "Because", "fiindcă" between the stop and the sign after it: the sign is why the drinking stopped.
  bool _signIsReason(List<int> stop, PhraseMatch sign) {
    final last = stop.reduce((a, b) => a > b ? a : b);
    if (sign.start <= last) return false;
    for (var k = last + 1; k < sign.start; k++) {
      // Only in the sign's own clause: "because I was scared, and now I'm shaking" is now.
      if (tokens[k].clause != tokens[sign.start].clause) continue;
      if (const {'because', 'cause', 'cuz', 'coz', 'fiindca', 'deoarece', 'caci'}.contains(tokens[k].word)) return true;
      if (tokens[k].word == 'pentru' && k + 1 < sign.start && tokens[k + 1].word == 'ca') return true;
    }
    return false;
  }

  /// "Dry" said of a part of the body ("my lips have been dry since Monday"), not of the person.
  bool _dryBody(PhraseMatch stop) {
    if (!stop.positions.any((i) => tokens[i].word == 'dry')) return false;
    for (var k = stop.start - 1; k >= 0 && k >= stop.start - 4 && tokens[k].clause == tokens[stop.start].clause; k--) {
      if (_withdrawalBody.contains(tokens[k].word)) return true;
    }
    return false;
  }

  /// A long-past time in the stop's sentence ("quit drinking last year", "sober 2 years now"). Negated it is recent
  /// ("not long ago", "nu de mult"), and right after a drinking verb it is how long the drinking went on, not when it
  /// stopped ("beau de mult, m-am lăsat ieri", "been drinking for years").
  bool _stopLongPast(PhraseMatch stop) {
    final sentence = tokens[stop.start].sentence;
    for (final p in c.withdrawal['long']!) {
      for (final m in _find(p, noMask)) {
        if (tokens[m.start].sentence != sentence) continue;
        final before = m.start > 0 && tokens[m.start - 1].sentence == sentence ? tokens[m.start - 1].word : '';
        final before2 = m.start > 1 && tokens[m.start - 2].sentence == sentence ? tokens[m.start - 2].word : '';
        if (const {'not', 'nu', 'n'}.contains(before)) continue;
        if (_withdrawalDrinking.contains(before) || (before == 'for' && _withdrawalDrinking.contains(before2))) {
          continue;
        }
        return true;
      }
    }
    return false;
  }

  /// The sign is over: a word saying so after it in its clause, not negated ("the shaking hands are gone"; not "the
  /// shaking won't stop").
  bool _signOver(PhraseMatch sign) {
    final clause = tokens[sign.end].clause;
    for (final p in c.withdrawal['gone']!) {
      for (final m in _find(p, noMask)) {
        // "Over and over" is a repeat, not "it's over".
        if (m.start <= sign.end || tokens[m.start].clause != clause || _overAndOver(m.start)) continue;
        if (!_negatedHere(m)) return true;
      }
    }
    return false;
  }
}

/// Parts of the body that can be dry (see [_Withdrawal._dryBody]).
const _withdrawalBody = {
  'lips', 'lip', 'mouth', 'skin', 'throat', 'eyes', 'eye', 'hair', 'nose', 'hands', 'feet', 'tongue', 'scalp', //
};

/// Drinking verbs: a time right after one is how long the drinking went on ("beau de mult", "drinking for years").
const _withdrawalDrinking = {
  'beau', 'bea', 'beam', 'beai', 'baut', 'drink', 'drinking', 'drank', 'drunk', 'drinks', 'boozing', 'booze', //
};
