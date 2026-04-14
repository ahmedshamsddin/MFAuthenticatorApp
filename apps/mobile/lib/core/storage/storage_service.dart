import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ---------------------------------------------------------------------------
// Seed providers — overridden in main() with values read from storage BEFORE
// runApp(), so all notifiers start synchronously without a loading state.
// ---------------------------------------------------------------------------
final preloadedPinProvider = Provider<String?>((ref) => null);
final preloadedAccountsJsonProvider = Provider<String?>((ref) => null);

// ---------------------------------------------------------------------------
// StorageService — thin wrapper around FlutterSecureStorage.
// ---------------------------------------------------------------------------
abstract final class StorageService {
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _pinKey = 'mf_pin';
  static const String _accountsKey = 'mf_accounts';

  /// Reads PIN and accounts JSON in parallel. Call once in [main()] before
  /// [runApp()] to pre-seed providers.
  static Future<({String? pin, String? accountsJson})> loadAll() async {
    final results = await Future.wait([
      _storage.read(key: _pinKey),
      _storage.read(key: _accountsKey),
    ]);
    return (pin: results[0], accountsJson: results[1]);
  }

  static Future<void> savePin(String value) =>
      _storage.write(key: _pinKey, value: value);

  static Future<void> deletePin() => _storage.delete(key: _pinKey);

  static Future<void> saveAccounts(String json) =>
      _storage.write(key: _accountsKey, value: json);
}
