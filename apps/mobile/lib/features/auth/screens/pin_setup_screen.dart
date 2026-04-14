import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_lock_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../providers/pin_provider.dart';
import '../widgets/pin_dots.dart';
import '../widgets/pin_pad.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  /// Step 0: enter new PIN. Step 1: confirm it.
  int _step = 0;
  String _firstPin = '';
  String _input = '';
  bool _shake = false;
  String? _errorMessage;

  void _onDigit(String digit) {
    if (_input.length >= 6) return;
    setState(() => _input += digit);

    if (_input.length == 6) {
      if (_step == 0) {
        _advanceToConfirm();
      } else {
        _confirmPin();
      }
    }
  }

  void _onDelete() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _advanceToConfirm() {
    setState(() {
      _firstPin = _input;
      _input = '';
      _step = 1;
      _errorMessage = null;
    });
  }

  void _confirmPin() {
    if (_input == _firstPin) {
      ref.read(pinProvider.notifier).setPin(_input);
      ref.read(appLockProvider.notifier).unlock();
      context.go(Routes.codes);
    } else {
      setState(() {
        _shake = true;
        _errorMessage = "PINs don't match — try again";
        _input = '';
        _step = 0;
        _firstPin = '';
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _shake = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = _step == 0 ? 'Create a PIN' : 'Confirm your PIN';
    final subtitle = _step == 0
        ? 'Choose a 6-digit PIN to lock your authenticator'
        : 'Enter the same PIN again to confirm';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: _step == 1,
        leading: _step == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() {
                  _step = 0;
                  _input = '';
                  _firstPin = '';
                  _errorMessage = null;
                }),
              )
            : null,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _step == 0 ? Icons.lock_open_outlined : Icons.lock_outline,
                  size: 56,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PinDots(
                  filledCount: _input.length,
                  shake: _shake,
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedOpacity(
                  opacity: _errorMessage != null ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _errorMessage ?? '',
                    style: const TextStyle(
                        color: AppColors.error, fontSize: 13),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PinPad(
                  onDigit: _onDigit,
                  onDelete: _onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
