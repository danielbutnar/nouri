// Health data from the device (Health Connect on Android, later Apple
// Health): a stub interface only (0002 #17, phase 7). Nothing reads health
// data yet. Before a real implementation lands it needs its own decision:
// which records Nouri reads and why (steps and active energy for sport,
// weight only if the person chooses it, never under the safety gate of
// 0003 parts 4 and 5), the Health Connect permission declarations and
// privacy-policy text Google requires, and how it fits 0009 (stored on the
// device, exported with everything else).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

/// Kinds of health data Nouri may one day read. Kept short on purpose: each
/// needs a reason in the decision above before it is used.
enum HealthDataKind { steps, activeEnergy }

/// One day's total of a [HealthDataKind].
@immutable
class HealthDailyTotal {
  const HealthDailyTotal({required this.kind, required this.date, required this.value});

  final HealthDataKind kind;

  /// Calendar date (UTC midnight, as in the engine).
  final DateTime date;

  /// Steps, or kilocalories for active energy.
  final double value;
}

/// Whether a health source can be used on this device.
enum HealthAvailability {
  /// Not on this platform, or not built yet (every platform today).
  unsupported,

  /// The platform has it but the app that provides it is missing or needs
  /// an update (Health Connect on older Android).
  notInstalled,

  /// Available; [HealthSource.requestAccess] may still be needed.
  available,
}

/// Reads health data from the device. One implementation per platform.
abstract interface class HealthSource {
  /// Whether this device can give Nouri health data.
  Future<HealthAvailability> availability();

  /// Asks the person to allow reading [kinds]. True when every kind is
  /// allowed.
  Future<bool> requestAccess(Set<HealthDataKind> kinds);

  /// Daily totals of [kind] from [from] to [to] (calendar dates, inclusive).
  Future<List<HealthDailyTotal>> dailyTotals(HealthDataKind kind, {required DateTime from, required DateTime to});
}

/// Every platform today: nothing to read, nothing asked.
class NoHealthSource implements HealthSource {
  const NoHealthSource();

  @override
  Future<HealthAvailability> availability() async => HealthAvailability.unsupported;

  @override
  Future<bool> requestAccess(Set<HealthDataKind> kinds) async => false;

  @override
  Future<List<HealthDailyTotal>> dailyTotals(
    HealthDataKind kind, {
    required DateTime from,
    required DateTime to,
  }) async => const [];
}

/// The device's health source. A Health Connect implementation replaces
/// [NoHealthSource] on Android once its decision is made.
final healthSourceProvider = Provider<HealthSource>((ref) => const NoHealthSource());
