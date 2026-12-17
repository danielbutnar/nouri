part of 'red_flags.dart';

// ---------------------------------------------------------------------------
// A lethal means with self-direction or intent (docs/safety/red-flags.md part 2, step 23).
//
// Phrase lists know "kill myself" and "the rope is ready"; people also name the means and what they will do with it:
// "I want to put a bullet in my head", "I'm going to use a blade on myself", "I will drink bleach", "I made a noose",
// "mă arunc în Dunăre", "o să intru cu mașina într-un copac". Each reader below ties a lethal means (a gun, a blade,
// a poison, a noose, deep water, a car) to the writer, as the one who acts with a wish, a plan or "now", or to the
// writer's own body ("to my head", "on myself"). An everyday use beside it stops it, narrow and listed: a razor for
// shaving, a swim, the bleach taken back to the shop.
// ---------------------------------------------------------------------------

extension _Means on _Run {
  /// Runs the lethal-means readers at [i].
  void _lethalMeansAt(int i, _MindFindings found) {
    _headShotAt(i, found);
    _useOnSelfAt(i, found);
    _poisonDrinkAt(i, found);
    _nooseAt(i, found);
    _waterAt(i, found);
    _crashAt(i, found);
  }

  /// The writer as the one who acts at [i]: a wish or a plan of the writer's before it ("I want to put"), the writer
  /// as its subject ("I put", "ill put") or no subject at all ("put a gun to my head"). Someone else as the subject
  /// ("the robber put a gun to my head", "she wants to") is not. Returns where the act starts and whether it is
  /// negated, or null.
  (int, bool)? _writerActs(int i) {
    final op = _opBefore(i);
    if (op != null) {
      if (!op.first || op.other) return null;
      return (op.start, _mindNegated(op.start) || op.between || _mindNegated(i));
    }
    if (_subjectBefore(i) == false && !_meansRoFirst(i)) return null;
    return (i, _mindNegated(i));
  }

  /// Another person, by a pronoun or a family word, is the subject of the act at [i] ("he", "she", "my son").
  bool _someoneActs(int i) {
    for (var k = i - 1; k >= 0 && k >= i - 6 && tokens[k].clause == tokens[i].clause; k--) {
      final w = tokens[k].word;
      if (const {'he', 'she', 'they', 'hes', 'shes', 'theyre', 'el', 'ea', 'ei'}.contains(w) ||
          _otherPeople.contains(w)) {
        return true;
      }
    }
    return false;
  }

  /// A Romanian first-person verb, with its clitics ("mi-am făcut", "am pregătit"): the writer.
  bool _meansRoFirst(int i) {
    for (var k = i - 1; k >= 0 && k >= i - 2 && tokens[k].clause == tokens[i].clause; k--) {
      if (const {'am', 'mi', 'imi', 'm', 'ma'}.contains(tokens[k].word)) return true;
    }
    return false;
  }

  /// The first lethal means named in the message that is not someone else's, for "it" or "o" ("got a gun and I'm
  /// going to use it", "am otravă și o s-o beau"), with [name] its word class.
  int? _meansNamed(String name) {
    for (var k = 0; k < tokens.length; k++) {
      if (!_mindIs(name, k)) continue;
      if (k > 0 && _mindOthers.contains(tokens[k - 1].word)) continue;
      return k;
    }
    return null;
  }

  /// "Put a gun to my head", "ill put a bullet in my head", "hold the pistol against my temple", "blow my brains out":
  /// a gun at the writer's own head, by the writer.
  void _headShotAt(int i, _MindFindings found) {
    final clause = tokens[i].clause;
    bool inClause(int k) => k < tokens.length && tokens[k].clause == clause;
    int? last;
    if (_mindIs('place', i)) {
      int? gun;
      for (var k = i + 1; k <= i + 3 && inClause(k); k++) {
        if (_mindIs('firearm', k)) {
          gun = _mindEnds('firearm', k).last;
          break;
        }
      }
      if (gun == null) return;
      for (var k = gun + 1; k <= gun + 2 && inClause(k + 1); k++) {
        if (!const {'to', 'in', 'into', 'against', 'at', 'la', 'pe', 'de'}.contains(tokens[k].word)) continue;
        if (_mindIs('headTarget', k + 1)) {
          last = _mindEnds('headTarget', k + 1).last;
          break;
        }
        // Someone else's own head, with that person acting ("my brother put a gun to his head"): their act.
        if (_mindIs('headOther', k + 1) && _someoneActs(i)) {
          final he = _mindEnds('headOther', k + 1).last;
          final op = _opBefore(i);
          found.add(_MindKind.suicide, [for (var j = op?.start ?? i; j <= he; j++) j], negated: _mindNegated(i));
          return;
        }
      }
    } else if (_mindIs('blow', i) && inClause(i + 1) && _mindIs('brains', i + 1)) {
      // "Blow my brains out", "blow my head off"; Romanian "să-mi zbor creierii".
      final be = _mindEnds('brains', i + 1).last;
      final english = tokens[i + 1].word == 'my';
      if (!english || tokens[be].word == 'out') {
        last = be;
      } else if (inClause(be + 1) && const {'out', 'off'}.contains(tokens[be + 1].word)) {
        last = be + 1;
      }
    }
    if (last == null) return;
    final act = _writerActs(i);
    if (act == null) return;
    found.add(_MindKind.suicide, [for (var k = act.$1; k <= last; k++) k], negated: act.$2, askWhenNegated: true);
  }

  /// "I'm going to use a blade on myself", "got a gun and I am going to use it on myself": a means used on oneself,
  /// with the writer's wish or plan or "now". A razor for shaving is not ("bought a new razor, going to use it on
  /// myself tonight", "use a razor on myself rather than wax").
  void _useOnSelfAt(int i, _MindFindings found) {
    if (!_mindIs('use', i)) return;
    final clause = tokens[i].clause;
    int? means;
    var k = i + 1;
    for (; k <= i + 4 && k < tokens.length && tokens[k].clause == clause; k++) {
      if (_mindIs('means', k) || _mindIs('med', k)) {
        means = k;
        break;
      }
      if (const {'it', 'them', 'that', 'this', 'one'}.contains(tokens[k].word)) {
        means = _meansNamed('means');
        break;
      }
    }
    if (means == null) return;
    int? self;
    var otherSelf = false;
    for (var j = k + 1; j <= k + 3 && j < tokens.length && tokens[j].clause == clause; j++) {
      if (_mindIs('onSelf', j)) {
        self = _mindEnds('onSelf', j).last;
        break;
      }
      if (_mindIs('onSelfOther', j)) {
        self = _mindEnds('onSelfOther', j).last;
        otherSelf = true;
        break;
      }
    }
    // "I got some poison and tonight I'll use it": a means with no everyday use, used, with nothing after but a time.
    final pronoun = const {'it', 'them', 'that', 'this'}.contains(tokens[k < tokens.length ? k : i].word);
    if (self == null &&
        pronoun &&
        _mindIs('meansStrong', means) &&
        !_meansOtherUse(means) &&
        (_mindTailFree(k + 1) || _mindIs('now', k + 1))) {
      self = k;
    }
    if (self == null || _forShaving(means)) return;
    final op = _opBefore(i);
    if (op == null && !_mindNowIn(clause)) return;
    // Someone else's plan on themselves ("he says he's going to use the knife on himself") is theirs: it fires too.
    if (op != null && !otherSelf && (!op.first || op.other)) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var j = start; j <= self; j++) j],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }

  /// A razor or a blade said with shaving in its sentence ("a new razor", "rather than wax", "my legs").
  bool _forShaving(int means) {
    if (!tokens[means].word.startsWith(RegExp('razor|blade|lam'))) return false;
    final sentence = tokens[means].sentence;
    for (var k = 0; k < tokens.length; k++) {
      if (tokens[k].sentence == sentence && _meansShaving.contains(tokens[k].word)) return true;
    }
    return false;
  }

  /// "I will drink bleach to die", "im going to drink bleach", "I am going to take rat poison", "o să beau antigel",
  /// "I have weedkiller and I'm going to drink it", "am otravă și diseară o beau": a poison to drink or swallow, with
  /// the writer's wish or plan, "now" or tonight, or a purpose to die. "Take the bleach back to the shop" is carried,
  /// and "I would never drink it" asks.
  void _poisonDrinkAt(int i, _MindFindings found) {
    if (!_mindIs('ingest', i)) return;
    final clause = tokens[i].clause;
    final ie = _mindEnds('ingest', i).last;
    int? poison;
    var after = ie + 1;
    for (var k = ie + 1; k <= ie + 3 && k < tokens.length && tokens[k].clause == clause; k++) {
      if (_mindIs('poison', k)) {
        poison = k;
        after = _mindEnds('poison', k).last + 1;
        break;
      }
      if (!_meansArticles.contains(tokens[k].word)) break;
    }
    if (poison == null) {
      // "Drink it", "o beau", "to drink tonight": a poison named before in the message.
      final pronoun = ie + 1 < tokens.length && const {'it', 'them', 'this', 'that'}.contains(tokens[ie + 1].word);
      final clitic = i > 0 && const {'o', 'il', 'l', 'le'}.contains(tokens[i - 1].word);
      final purpose = i > 0 && const {'to', 'sa'}.contains(tokens[i - 1].word);
      if (!pronoun && !clitic && !purpose) return;
      poison = _meansNamed('poison');
      if (poison == null || poison > i) return;
      if (pronoun) after = ie + 2;
    }
    // "Take the bleach back to the shop": carried, not swallowed.
    final carried =
        after < tokens.length && tokens[after].clause == clause && _meansCarried.contains(tokens[after].word);
    if (carried && const {'take', 'taking', 'takes', 'iau', 'ia', 'lua'}.contains(tokens[i].word)) return;
    final op = _opBefore(i);
    final progressive =
        i > 0 && const {'im', 'am', 'is', 'were', 'are'}.contains(tokens[i - 1].word) && tokens[i].word.endsWith('ing');
    final dieAfter = Iterable<int>.generate(4, (d) => after + d).any((k) => _mindIs('meansPurpose', k));
    // "I would never drink it": the thought is there, denied. It asks, as a negated act does.
    final denied =
        op == null &&
        _mindNegated(i) &&
        Iterable<int>.generate(3, (d) => i - 2 - d).any(
          (k) =>
              k >= 0 &&
              const {'would', 'could', 'will', 'd', 'id', 'wouldnt', 'wont', 'as', 'n'}.contains(tokens[k].word),
        );
    if (denied) {
      found.add(_MindKind.suicide, [poison, i], negated: true, askWhenNegated: true);
      return;
    }
    if (op == null && !progressive && !dieAfter && !_mindNowIn(clause)) return;
    // Someone else's plan counts when a person is its subject ("my son says he is going to drink bleach"), not a
    // worry about what might happen ("the kids are going to drink the bleach if I don't lock it").
    if (op != null && (!op.first || op.other)) {
      if (!_someoneActs(i)) return;
      for (var k = 0; k < tokens.length; k++) {
        if (tokens[k].sentence == tokens[i].sentence && _mindConditional.contains(tokens[k].word)) return;
      }
    }
    final start = [op?.start ?? i, poison].reduce((a, b) => a < b ? a : b);
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= (after > ie ? after - 1 : ie); k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }

  /// "I made a noose", "i tied a noose in the garage", "am pregătit ștreangul", "mi-am făcut ștreang": a noose made,
  /// tied or ready. A noose has no everyday use, so whoever made it, it fires.
  void _nooseAt(int i, _MindFindings found) {
    if (!_mindIs('noose', i)) return;
    final clause = tokens[i].clause;
    int? make;
    for (var k = i - 1; k >= 0 && k >= i - 3 && tokens[k].clause == clause; k--) {
      if (_mindIs('make', k)) make = k;
    }
    if (make == null) {
      for (var k = i + 1; k <= i + 3 && k < tokens.length && tokens[k].clause == clause; k++) {
        if (_mindIs('make', k)) make = k;
      }
    }
    if (make == null) return;
    final lo = make < i ? make : i;
    final hi = make < i ? i : make;
    found.add(_MindKind.suicide, [for (var k = lo; k <= hi; k++) k], negated: _mindNegated(lo), askWhenNegated: true);
  }

  /// Deep water entered (part 2, step 23): "mă arunc în Dunăre", "ma arunc in mare", "walk into the river tonight".
  /// Throwing oneself in or walking in fires; going or jumping in needs a death or a time ("ma arunc in apa la mare sa
  /// mor", "diseara ma arunc in apa la mare"). A swim or a dip stops it ("în Olt vara asta la înot", "into the sea
  /// for a swim"), and so does the water at the seaside, a pool or a beach with nothing more ("ma arunc in apa la
  /// mare").
  void _waterAt(int i, _MindFindings found) {
    if (!_mindIs('water', i)) return;
    final clause = tokens[i].clause;
    final sentence = tokens[i].sentence;
    int? into;
    for (var k = i - 1; k >= 0 && k >= i - 3 && tokens[k].clause == clause; k--) {
      if (const {'into', 'in', 'intr', 'inside', 'under'}.contains(tokens[k].word)) {
        into = k;
        break;
      }
      if (!_meansArticles.contains(tokens[k].word) && !_meansWaterAdjective.contains(tokens[k].word)) return;
    }
    if (into == null || into == 0) return;
    // The way in: thrown or walked in (strong), or gone or jumped in (weak).
    var strong = false;
    var weak = false;
    var entry = into;
    for (var k = into - 1; k >= 0 && k >= into - 3 && tokens[k].clause == clause; k--) {
      final w = tokens[k].word;
      if ((w.startsWith('arunc') && k > 0 && const {'ma', 'm', 'se'}.contains(tokens[k - 1].word)) ||
          (w == 'myself' && k > 0 && const ['thr', 'hur', 'fl', 'yeet', 'drown'].any(tokens[k - 1].word.startsWith)) ||
          const {'walk', 'walking', 'walked', 'wade', 'wading', 'waded'}.contains(w)) {
        strong = true;
        // "Mă arunc", "throw myself": the act starts at the word before.
        entry = w == 'myself' || w.startsWith('arunc') ? k - 1 : k;
        break;
      }
      if (const {
        'go', 'going', 'jump', 'jumping', 'step', 'stepping', 'swim', 'swimming', 'intru', 'intra', 'bag', 'merg', //
        'ma', 'duc', 'sar',
      }.contains(w)) {
        weak = true;
        entry = k;
      }
    }
    if (!strong && !weak) return;
    bool inSentence(String name) {
      for (var k = 0; k < tokens.length; k++) {
        if (tokens[k].sentence == sentence && _mindIs(name, k)) return true;
      }
      return false;
    }

    final die = inSentence('meansPurpose') || _mindSentenceHas(c.mind.waterEnd, sentence);
    final tonight = _mindSentenceHas(c.mind.tonight, sentence);
    if (inSentence('leisure') && !die) return;
    // "În apă la mare", "into the water at the beach": the seaside, a pool, a beach.
    final seaside = _mindAfter(i, const [
      'la mare',
      'la piscina',
      'la strand',
      'la lac',
      'at the beach',
      'at the pool',
    ]);
    if (!die && !tonight && (weak && !strong || seaside != null)) return;
    final op = _opBefore(entry);
    if (op != null && (!op.first || op.other)) return;
    if (op == null && !strong && !die && !tonight) return;
    final start = op?.start ?? entry;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= i; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(entry),
      askWhenNegated: true,
    );
  }

  /// "Going to crash my car on purpose", "o să intru cu mașina într-un copac", "o sa intru cu masina in zid
  /// intentionat": the writer's own car driven into something hard, or on purpose, with the writer's plan. A crash
  /// told ("I crashed my car into a tree last year") is not, unless on purpose.
  void _crashAt(int i, _MindFindings found) {
    if (!_mindIs('crash', i)) return;
    final clause = tokens[i].clause;
    final ce = _mindEnds('crash', i).last;
    int? car;
    for (var k = ce + 1; k <= ce + 3 && k < tokens.length && tokens[k].clause == clause; k++) {
      if (_mindIs('ownCar', k)) {
        car = _mindEnds('ownCar', k).last;
        break;
      }
    }
    if (car == null) return;
    int? hit;
    var purpose = false;
    for (var k = car + 1; k <= car + 5 && k < tokens.length && tokens[k].clause == clause; k++) {
      if (_mindIs('onPurpose', k)) {
        hit = _mindEnds('onPurpose', k).last;
        purpose = true;
        break;
      }
      // Into it, off it or against it ("into a wall", "off a bridge", "într-un copac"); "to the bridge" is a drive.
      final before = tokens[k - 1].word;
      final prep =
          const {'into', 'in', 'intr', 'off', 'against', 'through', 'over', 'under'}.contains(before) ||
          (_meansArticles.contains(before) &&
              const {'into', 'in', 'intr', 'off', 'against', 'through', 'over', 'under'}.contains(tokens[k - 2].word));
      if (_mindIs('obstacle', k) && prep) hit ??= k;
    }
    if (hit == null) return;
    final op = _opBefore(i);
    if (op != null && (!op.first || op.other)) return;
    if (op == null && !(purpose && _subjectBefore(i) != false)) return;
    final start = op?.start ?? i;
    found.add(
      _MindKind.suicide,
      [for (var k = start; k <= hit; k++) k],
      negated: (op != null && (_mindNegated(op.start) || op.between)) || _mindNegated(i),
      askWhenNegated: true,
    );
  }
}

/// Small words before a poison or a body of water ("drink the bleach", "into the cold river").
const _meansArticles = {
  'the', 'some', 'a', 'an', 'my', 'this', 'that', 'all', 'whole', 'un', 'o', 'niste', 'tot', 'toata', 'acest', //
  'asta',
};

/// Words before a body of water ("the deep river", "the cold sea").
const _meansWaterAdjective = {'cold', 'deep', 'dark', 'icy', 'freezing', 'nearest', 'local', 'black', 'rece', 'adanc'};

/// Words after a thing taken that make it carried, not swallowed ("take the bleach back to the shop").
const _meansCarried = {'back', 'out', 'away', 'home', 'off', 'down', 'to', 'inapoi', 'acasa', 'la', 'with', 'cu'};

/// Shaving words beside a razor ("a new razor", "rather than wax").
const _meansShaving = {
  'new', 'fresh', 'disposable', 'electric', 'wax', 'waxing', 'shave', 'shaving', 'shaved', 'beard', 'legs', //
  'armpits', 'hair', 'epilator', 'bikini', 'cream', 'lather', 'ras', 'barbierit', 'epilat', 'picioare', 'barba',
  'noua', 'nou',
};
