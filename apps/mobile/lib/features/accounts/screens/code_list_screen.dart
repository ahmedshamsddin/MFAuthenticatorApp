import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../providers/accounts_provider.dart';
import '../widgets/account_code_card.dart';
import '../widgets/empty_state.dart';

class CodeListScreen extends ConsumerWidget {
  const CodeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Authenticator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add account',
            onPressed: () => context.push(Routes.addAccount),
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: AppSpacing.base),
                Text('Failed to load accounts: $err',
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return EmptyState(
              onAddTapped: () => context.push(Routes.addAccount),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(accountsProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                return AccountCodeCard(account: accounts[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
