import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_lock_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../providers/pin_provider.dart';
import '../widgets/pin_dots.dart';
import '../widgets/pin_pad.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _input = '';
  bool _shake = false;
  int _failedAttempts = 0;
  String? _errorMessage;

  void _onDigit(String digit) {
    if (_input.length >= 6) return;
    setState(() => _input += digit);

    if (_input.length == 6) {
      _verify();
    }
  }

  void _onDelete() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _verify() {
    final isCorrect = ref.read(pinProvider.notifier).verifyPin(_input);
    if (isCorrect) {
      ref.read(appLockProvider.notifier).unlock();
    } else {
      _failedAttempts++;
      setState(() {
        _input = '';
        _shake = true;
        _errorMessage = _failedAttempts >= 3
            ? 'Too many attempts. Try again.'
            : 'Incorrect PIN';
      });
      // Reset shake flag after animation
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _shake = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 56,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Enter your PIN',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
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
