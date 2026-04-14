import '../../features/accounts/models/account.dart';

/// Parses an `otpauth://totp/...` URI into an [Account].
///
/// Spec: https://github.com/google/google-authenticator/wiki/Key-Uri-Format
abstract final class OtpAuthParser {
  static Account? parse(String uri) {
    try {
      final parsed = Uri.parse(uri.trim());

      if (parsed.scheme != 'otpauth') return null;
      if (parsed.host != 'totp') return null; // HOTP not supported yet

      final params = parsed.queryParameters;
      final secret = params['secret'];
      if (secret == null || secret.isEmpty) return null;

      // Path is "/<label>" — may be URL-encoded and contain ":"
      final rawLabel =
          Uri.decodeComponent(parsed.path.replaceFirst('/', '')).trim();

      final String issuer;
      final String label;

      if (params['issuer'] != null && params['issuer']!.isNotEmpty) {
        issuer = params['issuer']!.trim();
        // Label may still carry the "Issuer:account" prefix
        label = rawLabel.contains(':')
            ? rawLabel.substring(rawLabel.indexOf(':') + 1).trim()
            : rawLabel;
      } else if (rawLabel.contains(':')) {
        final colonIdx = rawLabel.indexOf(':');
        issuer = rawLabel.substring(0, colonIdx).trim();
        label = rawLabel.substring(colonIdx + 1).trim();
      } else {
        issuer = rawLabel;
        label = rawLabel;
      }

      final algorithm =
          _normalizeAlgorithm(params['algorithm']?.toUpperCase() ?? 'SHA1');
      final digits = (int.tryParse(params['digits'] ?? '') ?? 6).clamp(6, 8);
      final period = (int.tryParse(params['period'] ?? '') ?? 30).clamp(30, 60);

      return Account(
        id: Account.generateId(),
        issuer: issuer.isNotEmpty ? issuer : label,
        label: label.isNotEmpty ? label : issuer,
        secret: secret.toUpperCase().replaceAll(RegExp(r'[\s=]'), ''),
        algorithm: algorithm,
        digits: digits,
        period: period,
        addedAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  static String _normalizeAlgorithm(String raw) => switch (raw) {
        'SHA256' || 'SHA-256' => 'SHA256',
        'SHA512' || 'SHA-512' => 'SHA512',
        _ => 'SHA1',
      };
}
