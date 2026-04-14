/// A single tick of the TOTP clock.
class TotpTick {
  const TotpTick({
    required this.now,
    required this.secondsRemaining,
    required this.period,
  });

  final DateTime now;
  final int secondsRemaining;
  final int period;

  /// True when the current window expires in 5 seconds or fewer.
  bool get isExpiring => secondsRemaining <= 5;

  /// Fraction of the current window remaining (1.0 → full, 0.0 → expired).
  double get fraction => secondsRemaining / period;

  factory TotpTick.now({int period = 30}) {
    final now = DateTime.now();
    final unixSeconds = now.millisecondsSinceEpoch ~/ 1000;
    final secondsRemaining = period - (unixSeconds % period);
    return TotpTick(now: now, secondsRemaining: secondsRemaining, period: period);
  }
}

/// Emits a [TotpTick] immediately and then once every second.
///
/// [secondsRemaining] is always derived from wall-clock time to prevent drift.
Stream<TotpTick> totpTickStream({int period = 30}) async* {
  yield TotpTick.now(period: period);
  yield* Stream.periodic(const Duration(seconds: 1), (_) {
    return TotpTick.now(period: period);
  });
}
