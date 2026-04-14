import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLockStatus { locked, unlocked }

class AppLockNotifier extends Notifier<AppLockStatus> {
  @override
  AppLockStatus build() => AppLockStatus.locked;

  void unlock() => state = AppLockStatus.unlocked;
  void lock() => state = AppLockStatus.locked;
}

final appLockProvider =
    NotifierProvider<AppLockNotifier, AppLockStatus>(AppLockNotifier.new);
