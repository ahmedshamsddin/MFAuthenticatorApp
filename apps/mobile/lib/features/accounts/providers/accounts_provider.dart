import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_service.dart';
import '../models/account.dart';

/// In-memory account list, pre-seeded from encrypted secure storage in [main()].
///
/// Every mutation immediately persists the new list back to storage.
class AccountsNotifier extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() async {
    final json = ref.read(preloadedAccountsJsonProvider);
    if (json == null || json.isEmpty) return [];
    return _fromJson(json);
  }

  void add(Account account) {
    final current = state.asData?.value ?? [];
    final updated = [
      ...current,
      account.copyWith(sortOrder: current.length),
    ];
    state = AsyncData(updated);
    _persist(updated);
  }

  void remove(String id) {
    final current = state.asData?.value ?? [];
    final updated = current.where((a) => a.id != id).toList();
    state = AsyncData(updated);
    _persist(updated);
  }

  void updateAccount(Account updated) {
    final current = state.asData?.value ?? [];
    final newList = [
      for (final a in current) (a.id == updated.id ? updated : a),
    ];
    state = AsyncData(newList);
    _persist(newList);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _persist(List<Account> accounts) {
    // Fire-and-forget — failures are non-fatal for the in-memory state.
    StorageService.saveAccounts(
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  static List<Account> _fromJson(String json) {
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => Account.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final accountsProvider =
    AsyncNotifierProvider<AccountsNotifier, List<Account>>(
        AccountsNotifier.new);
