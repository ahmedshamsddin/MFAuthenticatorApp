import 'dart:typed_data';
import 'package:base32/base32.dart';
import 'package:pointycastle/export.dart';

/// Pure Dart implementation of RFC 6238 TOTP.
///
/// Supports SHA-1, SHA-256, and SHA-512 as the underlying HMAC digest.
/// No Flutter dependencies — fully unit-testable in isolation.
abstract final class TotpEngine {
  /// Generates a TOTP code.
  ///
  /// [base32Secret] is the shared secret encoded in Base32 (RFC 4648).
  ///   Padding characters ('=') and lowercase are accepted.
  /// [digits] is the number of output digits (6 or 8).
  /// [period] is the time step in seconds (30 or 60).
  /// [algorithm] is the HMAC digest: 'SHA1', 'SHA256', or 'SHA512'.
  /// [at] overrides the current time — useful for unit tests.
  static String generate({
    required String base32Secret,
    int digits = 6,
    int period = 30,
    String algorithm = 'SHA1',
    DateTime? at,
  }) {
    final now = at ?? DateTime.now();
    final unixSeconds = now.millisecondsSinceEpoch ~/ 1000;
    final counter = unixSeconds ~/ period;

    final keyBytes = _decodeBase32(base32Secret);
    final counterBytes = _encodeCounter(counter);
    final hmacBytes = _hmac(algorithm, keyBytes, counterBytes);
    return _truncate(hmacBytes, digits);
  }

  static Uint8List _decodeBase32(String secret) {
    final normalised = secret.toUpperCase().replaceAll('=', '').trim();
    return base32.decode(normalised);
  }

  static Uint8List _encodeCounter(int counter) {
    final buf = Uint8List(8);
    var value = counter;
    for (int i = 7; i >= 0; i--) {
      buf[i] = value & 0xff;
      value >>= 8;
    }
    return buf;
  }

  static Uint8List _hmac(
      String algorithm, Uint8List key, Uint8List message) {
    final (digest, blockSize) = _resolveDigest(algorithm);
    final mac = HMac(digest, blockSize);
    mac.init(KeyParameter(key));
    mac.update(message, 0, message.length);
    final result = Uint8List(mac.macSize);
    mac.doFinal(result, 0);
    return result;
  }

  static (Digest, int) _resolveDigest(String algorithm) {
    return switch (algorithm.toUpperCase()) {
      'SHA256' => (SHA256Digest(), 64),
      'SHA512' => (SHA512Digest(), 128),
      _ => (SHA1Digest(), 64), // SHA1 default
    };
  }

  static String _truncate(Uint8List hmacBytes, int digits) {
    final offset = hmacBytes.last & 0x0f;
    final code = ((hmacBytes[offset] & 0x7f) << 24) |
        ((hmacBytes[offset + 1] & 0xff) << 16) |
        ((hmacBytes[offset + 2] & 0xff) << 8) |
        (hmacBytes[offset + 3] & 0xff);
    final otp = code % _pow10(digits);
    return otp.toString().padLeft(digits, '0');
  }

  static int _pow10(int exp) {
    int result = 1;
    for (int i = 0; i < exp; i++) {
      result *= 10;
    }
    return result;
  }
}
