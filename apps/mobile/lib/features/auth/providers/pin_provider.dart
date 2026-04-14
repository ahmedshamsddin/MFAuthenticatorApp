import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/storage_service.dart';

/// Holds the current PIN, pre-seeded from secure storage in [main()].
///
/// `null` means no PIN has been set (first-launch state).
class PinNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(preloadedPinProvider);

  bool get hasPinSet => state != null;

  Future<void> setPin(String pin) async {
    await StorageService.savePin(pin);
    state = pin;
  }

  bool verifyPin(String pin) => state != null && state == pin;

  Future<void> clearPin() async {
    await StorageService.deletePin();
    state = null;
  }
}

final pinProvider = NotifierProvider<PinNotifier, String?>(PinNotifier.new);
