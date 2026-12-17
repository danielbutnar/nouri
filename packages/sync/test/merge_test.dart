import 'dart:math';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  group('jsonEquals', () {
    test('maps ignore key order, lists keep it, 1 == 1.0', () {
      expect(jsonEquals({'a': 1, 'b': 2}, {'b': 2, 'a': 1}), isTrue);
      expect(jsonEquals([1, 2], [2, 1]), isFalse);
      expect(jsonEquals(1, 1.0), isTrue);
      expect(jsonEquals({'a': null}, <String, Object?>{}), isFalse);
      expect(jsonEquals(null, absent), isFalse);
      expect(jsonEquals(absent, absent), isTrue);
      expect(jsonEquals([1], {'0': 1}), isFalse);
      expect(jsonEquals('1', 1), isFalse);
      expect(
        jsonEquals(
          {
            'a': [
              1,
              {'b': true},
            ],
          },
          {
            'a': [
              1,
              {'b': true},
            ],
          },
        ),
        isTrue,
      );
    });
  });

  group('scalars (atomic)', () {
    // Every combination of "unchanged / changed" on each side, for one value.
    test('no change anywhere', () => expect(merge3(1, 1, 1), 1));
    test('only local changed takes local', () => expect(merge3(1, 2, 1), 2));
    test('only remote changed takes remote', () => expect(merge3(1, 1, 3), 3));
    test('both changed to the same value', () => expect(merge3(1, 5, 5), 5));
    test('both changed differently: local wins', () => expect(merge3(1, 2, 3), 2));
    test('no base, sides differ: local wins', () => expect(merge3(absent, 'a', 'b'), 'a'));
    test('no base, sides equal', () => expect(merge3(absent, 'a', 'a'), 'a'));
    test('null is a value, not a deletion', () {
      expect(merge3(1, null, 1), isNull);
      expect(merge3(1, 1, null), isNull);
      expect(merge3(null, null, 2), 2);
    });
    test('type changes are changes', () {
      expect(merge3(1, '1', 1), '1');
      expect(merge3(1, 1, [1]), [1]);
      expect(merge3(1, {'a': 1}, [1]), {'a': 1});
    });
  });

  group('maps', () {
    test('different keys changed on each side: both kept', () {
      expect(merge3({'a': 1, 'b': 1}, {'a': 2, 'b': 1}, {'a': 1, 'b': 3}), {'a': 2, 'b': 3});
    });
    test('same key changed on both: local wins, others merge', () {
      expect(merge3({'a': 1, 'b': 1}, {'a': 2, 'b': 1}, {'a': 3, 'b': 4}), {'a': 2, 'b': 4});
    });
    test('key added on one side', () {
      expect(merge3({'a': 1}, {'a': 1, 'n': 1}, {'a': 1}), {'a': 1, 'n': 1});
      expect(merge3({'a': 1}, {'a': 1}, {'a': 1, 'n': 1}), {'a': 1, 'n': 1});
    });
    test('key added on both sides differently: local wins', () {
      expect(merge3({'a': 1}, {'a': 1, 'n': 'l'}, {'a': 1, 'n': 'r'}), {'a': 1, 'n': 'l'});
    });
    test('key deleted on one side, unchanged on the other: deleted', () {
      expect(merge3({'a': 1, 'b': 1}, {'a': 1}, {'a': 1, 'b': 1, 'c': 1}), {'a': 1, 'c': 1});
      expect(merge3({'a': 1, 'b': 1}, {'a': 1, 'b': 1, 'c': 1}, {'a': 1}), {'a': 1, 'c': 1});
    });
    test('key deleted on both sides: deleted', () {
      expect(merge3({'a': 1, 'b': 1}, {'a': 2}, {'a': 1}), {'a': 2});
    });
    test('deleted on one side, changed on the other: local decides', () {
      expect(merge3({'a': 1, 'b': 1}, {'a': 1}, {'a': 1, 'b': 2, 'c': 0}), {'a': 1, 'c': 0});
      expect(merge3({'a': 1, 'b': 1}, {'a': 1, 'b': 2, 'c': 0}, {'a': 1}), {'a': 1, 'b': 2, 'c': 0});
    });
    test('nested maps merge recursively', () {
      final base = {
        'consent': {'body': false, 'conditions': false},
        'n': 1,
      };
      final local = {
        'consent': {'body': true, 'conditions': false},
        'n': 1,
      };
      final remote = {
        'consent': {'body': false, 'conditions': true},
        'n': 2,
      };
      expect(merge3(base, local, remote), {
        'consent': {'body': true, 'conditions': true},
        'n': 2,
      });
    });
    test('no base: union, local wins on shared keys', () {
      expect(merge3(absent, {'a': 1, 'b': 1}, {'b': 2, 'c': 3}), {'a': 1, 'b': 1, 'c': 3});
    });
    test('base of another type is treated as no base', () {
      expect(merge3([1], {'a': 1}, {'b': 2}), {'a': 1, 'b': 2});
    });
    test('key order: local order, then remote-only keys', () {
      final m = merge3({}, {'z': 1, 'a': 1}, {'m': 1, 'z': 2}) as Map;
      expect(m.keys.toList(), ['z', 'a', 'm']);
    });
    test('the result does not alias inputs in a way that changes them', () {
      final local = {'a': 1};
      final remote = {'b': 2};
      merge3(<String, Object?>{}, local, remote);
      expect(local, {'a': 1});
      expect(remote, {'b': 2});
    });
  });

  group('lists of objects with ids', () {
    Map<String, Object?> item(String id, [Object? v = 0]) => {'id': id, 'v': v};

    test('item changed on each side: both changes kept', () {
      final base = [item('a'), item('b')];
      expect(merge3(base, [item('a', 1), item('b')], [item('a'), item('b', 2)]), [item('a', 1), item('b', 2)]);
    });
    test('fields of one item changed on each side merge', () {
      final base = [
        {'id': 'a', 'x': 0, 'y': 0},
      ];
      expect(
        merge3(
          base,
          [
            {'id': 'a', 'x': 1, 'y': 0},
          ],
          [
            {'id': 'a', 'x': 0, 'y': 1},
          ],
        ),
        [
          {'id': 'a', 'x': 1, 'y': 1},
        ],
      );
    });
    test('same item field changed on both: local wins', () {
      expect(merge3([item('a')], [item('a', 1), item('n')], [item('a', 2)]), [item('a', 1), item('n')]);
    });
    test('both sides appending keep their additions together, local first', () {
      final base = [item('a')];
      expect(merge3(base, [item('a'), item('l1'), item('l2')], [item('a'), item('r1'), item('r2')]), [
        item('a'),
        item('l1'),
        item('l2'),
        item('r1'),
        item('r2'),
      ]);
    });
    test('additions on both sides are kept, remote ones after their predecessor', () {
      final base = [item('a'), item('b')];
      final local = [item('a'), item('l'), item('b')];
      final remote = [item('a'), item('b'), item('r')];
      expect(merge3(base, local, remote), [item('a'), item('l'), item('b'), item('r')]);
    });
    test('remote addition at the front stays at the front', () {
      expect(merge3([item('a')], [item('a', 1)], [item('r'), item('a')]), [item('r'), item('a', 1)]);
    });
    test('deleted on one side, unchanged on the other: deleted', () {
      final base = [item('a'), item('b'), item('c')];
      expect(merge3(base, [item('a'), item('c')], [item('a'), item('b'), item('c', 9)]), [item('a'), item('c', 9)]);
      expect(merge3(base, [item('a'), item('b'), item('c', 9)], [item('b'), item('c')]), [item('b'), item('c', 9)]);
    });
    test('deleted on one side, changed on the other: local decides', () {
      final base = [item('a'), item('b')];
      expect(merge3(base, [item('a', 1)], [item('a'), item('b', 2)]), [item('a', 1)]);
      expect(merge3(base, [item('a'), item('b', 2)], [item('a', 1)]), [item('a', 1), item('b', 2)]);
    });
    test('remote reordered, local only edited: remote order, local edits', () {
      final base = [item('a'), item('b'), item('c')];
      final local = [item('a', 1), item('b'), item('c')];
      final remote = [item('c'), item('a'), item('b')];
      expect(merge3(base, local, remote), [item('c'), item('a', 1), item('b')]);
    });
    test('both reordered: local order', () {
      final base = [item('a'), item('b'), item('c')];
      final local = [item('b'), item('a'), item('c'), item('l')];
      final remote = [item('c'), item('b'), item('a'), item('x')];
      expect(merge3(base, local, remote), [item('b'), item('a'), item('x'), item('c'), item('l')]);
    });
    test('local reordered and remote added: local order, remote addition placed after its predecessor', () {
      final base = [item('a'), item('b')];
      expect(merge3(base, [item('b'), item('a')], [item('a'), item('r'), item('b')]), [
        item('b'),
        item('a'),
        item('r'),
      ]);
    });
    test('no base: union by id, local wins per item', () {
      expect(merge3(absent, [item('a', 1), item('b')], [item('a', 2), item('c')]), [
        item('a', 1),
        item('b'),
        item('c'),
      ]);
    });
    test('an emptied list merges with additions on the other side', () {
      expect(merge3([item('a')], <Object?>[], [item('a'), item('n')]), [item('n')]);
    });
    test('the result is deterministic', () {
      final base = [item('a'), item('b')];
      final local = [item('b', 1), item('l')];
      final remote = [item('r'), item('a', 2)];
      final first = merge3(base, local, remote);
      for (var i = 0; i < 5; i++) {
        expect(merge3(base, local, remote), first);
      }
    });
  });

  group('other lists are atomic', () {
    test('scalar lists: one side changed takes it, both changed takes local', () {
      expect(merge3([1, 2], [1, 2, 3], [1, 2]), [1, 2, 3]);
      expect(merge3([1, 2], [1, 2], [2]), [2]);
      expect(merge3([1, 2], [1], [2]), [1]);
    });
    test('objects without ids, or with repeated ids, are atomic', () {
      expect(
        merge3(
          [
            {'x': 1},
          ],
          [
            {'x': 2},
          ],
          [
            {'x': 3},
          ],
        ),
        [
          {'x': 2},
        ],
      );
      final dup = [
        {'id': 'a', 'v': 1},
        {'id': 'a', 'v': 2},
      ];
      expect(
        merge3(
          dup,
          [
            {'id': 'a', 'v': 1},
          ],
          [
            ...dup,
            {'id': 'b'},
          ],
        ),
        [
          {'id': 'a', 'v': 1},
        ],
      );
    });
    test('mixed lists are atomic', () {
      expect(
        merge3(
          [1],
          [
            1,
            {'id': 'a'},
          ],
          [2],
        ),
        [
          1,
          {'id': 'a'},
        ],
      );
    });
  });

  group('review round 2: additions on both sides, sets and counters', () {
    test('a list both sides only added to keeps every addition (snacks, prompt history)', () {
      Map<String, Object?> item(String n) => {'name': n, 'picture': n, 'time': '10:00'};
      expect(merge3(<Object?>[], [item('iaurt')], [item('mar')]), [item('iaurt'), item('mar')]);
      expect(merge3([item('ou')], [item('ou'), item('iaurt')], [item('ou'), item('mar')]), [
        item('ou'),
        item('iaurt'),
        item('mar'),
      ]);
      // Two phones each logging the same snack: two snacks.
      expect(merge3(<Object?>[], [item('mar')], [item('mar')]), [item('mar')], reason: 'equal sides are one value');
      // One apple added here, two there: three apples.
      expect(merge3([item('ou')], [item('ou'), item('mar')], [item('mar'), item('ou'), item('mar')]), [
        item('ou'),
        item('mar'),
        item('mar'),
        item('mar'),
      ]);
      // Scalars already on the local side are not added twice.
      expect(merge3(['a'], ['a', 'b'], ['a', 'b', 'c']), ['a', 'b', 'c']);
      // A removal on either side: atomic as before (local).
      expect(merge3([item('ou')], [item('iaurt')], [item('ou'), item('mar')]), [item('iaurt')]);
    });
    test('sets: what either side added or removed', () {
      const rules = MergeRules(sets: {'inBasket'});
      expect(
        merge3(
          {'inBasket': <Object?>[]},
          {
            'inBasket': ['rosii'],
          },
          {
            'inBasket': ['lapte'],
          },
          rules,
        ),
        {
          'inBasket': ['rosii', 'lapte'],
        },
      );
      expect(
        merge3(
          {
            'inBasket': ['rosii', 'oua'],
          },
          {
            'inBasket': ['oua', 'paine'],
          },
          {
            'inBasket': ['rosii', 'lapte'],
          },
          rules,
        ),
        {
          'inBasket': ['paine', 'lapte'],
        },
      );
      // No base yet.
      expect(
        merge3(
          absent,
          {
            'inBasket': ['a'],
          },
          {
            'inBasket': ['b'],
          },
          rules,
        ),
        {
          'inBasket': ['a', 'b'],
        },
      );
    });
    test('counters: both changes count, even when both totals are equal', () {
      const rules = MergeRules(counters: {'days'});
      Map<String, Object?> water(Map<String, Object?> days) => {'size': 'glass', 'days': days};
      expect(merge3(water({'d1': 250}), water({'d1': 500}), water({'d1': 500}), rules), water({'d1': 750}));
      expect(merge3(water({'d1': 250}), water({'d1': 500}), water({'d1': 250}), rules), water({'d1': 500}));
      expect(merge3(water({'d1': 250}), water({'d1': 750}), water({'d1': 0}), rules), water({'d1': 500}));
      expect(merge3(water({'d1': 250}), water({'d1': 0}), water({'d1': 0}), rules), water({'d1': 0}));
      // A new day on both sides (no base for it): both glasses count.
      expect(merge3(water({}), water({'d2': 250}), water({'d2': 250}), rules), water({'d2': 500}));
      // An old day pruned on one side, unchanged on the other: gone.
      expect(merge3(water({'d0': 1000, 'd1': 250}), water({'d1': 250}), water({'d0': 1000, 'd1': 500}), rules), {
        'size': 'glass',
        'days': {'d1': 500},
      });
    });

    test('counters without a common base: totals are not added (review round 4)', () {
      const rules = MergeRules(counters: {'days'});
      Map<String, Object?> water(Map<String, Object?> days) => {'size': 'glass', 'days': days};
      // Sync switched off and on again: both sides hold the same totals.
      expect(merge3(absent, water({'d1': 750, 'd0': 1000}), water({'d1': 750, 'd0': 1000}), rules), {
        'size': 'glass',
        'days': {'d1': 750, 'd0': 1000},
      });
      // A first sync that keeps this phone's answers: this phone's total, days only the other side has are kept.
      expect(merge3(absent, water({'d1': 250}), water({'d1': 500, 'd0': 250}), rules), {
        'size': 'glass',
        'days': {'d1': 250, 'd0': 250},
      });
    });
  });

  test('a realistic record: different fields on two devices, same field on both', () {
    final base = {
      'name': 'Ana',
      'city': 'Cluj',
      'goals': ['energy'],
      'meals': [
        {'id': 'm1', 'name': 'ciorbă', 'portion': 1},
      ],
    };
    final phone = {
      'name': 'Ana',
      'city': 'Iași',
      'goals': ['energy', 'sleep'],
      'meals': [
        {'id': 'm1', 'name': 'ciorbă', 'portion': 1.5},
        {'id': 'm2', 'name': 'măr', 'portion': 1},
      ],
    };
    final laptop = {
      'name': 'Ana M.',
      'city': 'Brașov',
      'goals': ['energy'],
      'meals': [
        {'id': 'm1', 'name': 'ciorbă de legume', 'portion': 1},
        {'id': 'm3', 'name': 'iaurt', 'portion': 1},
      ],
    };
    expect(merge3(base, phone, laptop), {
      'name': 'Ana M.',
      'city': 'Iași',
      'goals': ['energy', 'sleep'],
      'meals': [
        {'id': 'm1', 'name': 'ciorbă de legume', 'portion': 1.5},
        {'id': 'm2', 'name': 'măr', 'portion': 1},
        {'id': 'm3', 'name': 'iaurt', 'portion': 1},
      ],
    });
  });

  group('properties over random JSON (seeded)', () {
    final rnd = Random(20261216);
    Object? value(int depth) {
      final pick = rnd.nextInt(depth <= 0 ? 4 : 7);
      return switch (pick) {
        0 => null,
        1 => rnd.nextBool(),
        2 => rnd.nextInt(4),
        3 => ['a', 'b', 'c'][rnd.nextInt(3)],
        4 => {for (var i = 0; i < rnd.nextInt(4); i++) 'k${rnd.nextInt(5)}': value(depth - 1)},
        5 => [for (var i = 0; i < rnd.nextInt(3); i++) value(depth - 1)],
        _ => [
          for (final id in {for (var i = 0; i < rnd.nextInt(4); i++) 'i${rnd.nextInt(5)}'})
            {'id': id, 'v': value(depth - 1)},
        ],
      };
    }

    test('one side unchanged takes the other; equal sides stay; same inputs same output', () {
      for (var i = 0; i < 2000; i++) {
        final b = value(3), x = value(3), y = value(3);
        expect(jsonEquals(merge3(b, x, b), x), isTrue, reason: 'local only: $b $x');
        expect(jsonEquals(merge3(b, b, x), x), isTrue, reason: 'remote only: $b $x');
        expect(jsonEquals(merge3(b, x, x), x), isTrue, reason: 'same change: $b $x');
        expect(jsonEquals(merge3(b, x, y), merge3(b, x, y)), isTrue);
        expect(identical(merge3(b, x, y), absent), isFalse, reason: 'a present value never merges to absent');
      }
    });

    test('maps changed on disjoint keys keep both sides changes', () {
      for (var i = 0; i < 1000; i++) {
        final base = {'l': value(2), 'r': value(2), 's': value(2)};
        final lv = value(2), rv = value(2);
        final merged = merge3(base, {...base, 'l': lv}, {...base, 'r': rv}) as Map;
        expect(jsonEquals(merged['l'], lv), isTrue);
        expect(jsonEquals(merged['r'], rv), isTrue);
        expect(jsonEquals(merged['s'], base['s']), isTrue);
      }
    });
  });

  group('review round 3: profile lists merge as sets', () {
    final rules = nouriKeyRules['profile']!.merge;
    Map<String, Object?> p(List<Object?> conditions) => {'conditions': conditions};

    test('one phone removes, the other adds: both changes survive', () {
      expect(merge3(p(['diabetes2']), p([]), p(['diabetes2', 'bingeEating']), rules), p(['bingeEating']));
      expect(
        merge3(p(['diabetes2', 'celiac']), p(['celiac']), p(['diabetes2', 'celiac', 'bingeEating']), rules),
        p(['celiac', 'bingeEating']),
      );
      // The other order: a condition the person removed does not come back.
      expect(merge3(p(['diabetes2']), p(['diabetes2', 'bingeEating']), p([]), rules), p(['bingeEating']));
    });

    test('a reported binge-eating disorder is dropped only where a side removed it', () {
      expect(merge3(p(['bingeEating']), p(['bingeEating', 'celiac']), p([]), rules), p(['celiac']));
      expect(merge3(p(['celiac']), p([]), p(['celiac', 'bingeEating']), rules), p(['bingeEating']));
    });

    test('limits (maps) merge as sets of values', () {
      final low = {'kind': 'salt', 'note': ''};
      final sugar = {'kind': 'sugar', 'note': 'GP'};
      expect(
        merge3(
          {
            'limits': [low],
          },
          {'limits': <Object?>[]},
          {
            'limits': [low, sugar],
          },
          rules,
        ),
        {
          'limits': [sugar],
        },
      );
    });

    test('the profile rule names every list of distinct answers', () {
      expect(rules.sets, containsAll(['conditions', 'medicines', 'limits', 'goals', 'whys']));
    });
  });
}
