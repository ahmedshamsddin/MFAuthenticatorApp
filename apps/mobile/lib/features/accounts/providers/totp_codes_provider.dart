import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/totp/totp_engine.dart';
import '../../../core/totp/totp_timer.dart';
import 'accounts_provider.dart';

/// The shared 1-second ticker. All account cards subscribe to this one stream.
final totpTickProvider = StreamProvider<TotpTick>((ref) {
  return totpTickStream(period: 30);
});

/// Result of computing a TOTP code for a given tick.
class TotpResult {
  const TotpResult({required this.code, required this.tick});

  final String code;
  final TotpTick tick;

  String get formattedCode {
    if (code.length == 6) {
      return '${code.substring(0, 3)} ${code.substring(3)}';
    }
    return code;
  }
}

/// Computed TOTP result for a single account, refreshed every second.
///
/// This is a plain `Provider.family` — it recomputes synchronously whenever
/// [totpTickProvider] or [accountsProvider] emits a new value.
final accountCodeProvider =
    Provider.family<TotpResult?, String>((ref, accountId) {
  final tick = ref.watch(totpTickProvider).asData?.value;
  final accounts = ref.watch(accountsProvider).asData?.value;

  if (tick == null || accounts == null) return null;

  final account = accounts.where((a) => a.id == accountId).firstOrNull;
  if (account == null) return null;

  try {
    final code = TotpEngine.generate(
      base32Secret: account.secret,
      digits: account.digits,
      period: account.period,
      algorithm: account.algorithm,
      at: tick.now,
    );
    return TotpResult(code: code, tick: tick);
  } catch (_) {
    // Invalid secret — return dashes so the card still renders.
    return TotpResult(
      code: List.filled(account.digits, '-').join(),
      tick: tick,
    );
  }
});
