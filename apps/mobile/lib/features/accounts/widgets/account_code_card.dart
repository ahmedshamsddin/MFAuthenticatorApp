import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/account.dart';
import '../providers/accounts_provider.dart';
import '../providers/totp_codes_provider.dart';
import 'code_display.dart';
import 'countdown_ring.dart';

class AccountCodeCard extends ConsumerStatefulWidget {
  const AccountCodeCard({super.key, required this.account});

  final Account account;

  @override
  ConsumerState<AccountCodeCard> createState() => _AccountCodeCardState();
}

class _AccountCodeCardState extends ConsumerState<AccountCodeCard> {
  bool _showCopied = false;

  Future<void> _copyCode(String code) async {
    final rawCode = code.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: rawCode));
    HapticFeedback.lightImpact();

    if (!mounted) return;
    setState(() => _showCopied = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _showCopied = false);
  }

  void _showOptions(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AccountOptionsSheet(
        account: widget.account,
        onDelete: () => _confirmDelete(context),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove account?'),
        content: Text(
          'This will permanently remove ${widget.account.issuer} '
          '(${widget.account.label}) from your authenticator.\n\n'
          'Make sure you have disabled 2FA on the service first, '
          'or you may be locked out.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ref.read(accountsProvider.notifier).remove(widget.account.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(accountCodeProvider(widget.account.id));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final code = result?.formattedCode ?? '--- ---';
    final tick = result?.tick;
    final isExpiring = tick?.isExpiring ?? false;
    final secondsRemaining = tick?.secondsRemaining ?? widget.account.period;

    return Semantics(
      label: '${widget.account.issuer} code: $code, '
          'expires in $secondsRemaining seconds. Long press for options.',
      child: Card(
        margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.xs),
        child: InkWell(
          onTap: () => _copyCode(code),
          onLongPress: () => _showOptions(context),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base, vertical: AppSpacing.md),
            child: Row(
              children: [
                _IssuerAvatar(issuer: widget.account.issuer),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.account.issuer,
                        style: AppTextStyles.issuerLabel.copyWith(
                          color: isDark
                              ? AppColors.textOnDark
                              : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.account.label,
                        style: AppTextStyles.accountLabel.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _showCopied
                      ? const _CopiedBadge()
                      : CodeDisplay(code: code, isExpiring: isExpiring),
                ),
                const SizedBox(width: AppSpacing.md),
                CountdownRing(
                  secondsRemaining: secondsRemaining,
                  period: widget.account.period,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Options bottom sheet
// ---------------------------------------------------------------------------

class _AccountOptionsSheet extends StatelessWidget {
  const _AccountOptionsSheet({
    required this.account,
    required this.onDelete,
  });

  final Account account;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.base),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkMuted : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Account header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        account.issuer.isNotEmpty
                            ? account.issuer[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.issuer,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(account.label,
                          style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: AppSpacing.lg),
            // Delete option
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text(
                'Remove account',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
            // Cancel
            ListTile(
              leading: Icon(Icons.close,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Supporting widgets
// ---------------------------------------------------------------------------

class _IssuerAvatar extends StatelessWidget {
  const _IssuerAvatar({required this.issuer});
  final String issuer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          issuer.isNotEmpty ? issuer[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _CopiedBadge extends StatelessWidget {
  const _CopiedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.success.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 14, color: AppColors.success),
          SizedBox(width: 4),
          Text(
            'Copied',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
