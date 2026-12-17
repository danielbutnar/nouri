/// The planner's seed hash, written in the engine (0013 Q14; research/planning/03 §4.5).
///
/// Dart's `hashCode` is not stable across platforms or runs, and bitwise
/// operators work on 32 bits in the web build but 64 bits on the VM. This hash
/// uses only `+`, `*` and `%` on non-negative integers below [seedPrime], so
/// every intermediate stays below 2^40 and the result is the same on the VM,
/// in JavaScript and on every device.
library;

/// The modulus: the Mersenne prime 2^31 − 1.
const seedPrime = 2147483647;

/// The multiplier of the polynomial hash (a prime below 2^8).
const _base = 131;

/// [value] reduced into `0 .. seedPrime-1` (negative inputs included).
int seedMod(int value) => ((value % seedPrime) + seedPrime) % seedPrime;

/// A stable hash of [text] mixed with [seed], in `0 .. seedPrime-1`.
///
/// Polynomial over UTF-16 code units: `h = (h * 131 + unit + 1) mod p`. The
/// largest intermediate is `(p - 1) * 131 + 65536 < 2^39`.
int seedHash(int seed, String text) {
  var h = seedMod(seed);
  for (var i = 0; i < text.length; i++) {
    h = (h * _base + text.codeUnitAt(i) + 1) % seedPrime;
  }
  return h;
}

/// A stable hash of [seed] and the integer [n] (for iteration and day choices).
int seedHashInt(int seed, int n) {
  final h = (seedMod(seed) * _base + seedMod(n) + 1) % seedPrime;
  // A second round spreads consecutive n apart.
  return (h * _base + 7) % seedPrime;
}
