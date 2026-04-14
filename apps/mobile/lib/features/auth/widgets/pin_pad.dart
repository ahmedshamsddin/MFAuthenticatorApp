import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';

/// A 3×4 numeric keypad for PIN entry.
///
/// Fires [onDigit] for digit presses, [onDelete] for backspace.
class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.enabled = true,
  });

  final void Function(String digit) onDigit;
  final VoidCallback onDelete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(context, ['1', '2', '3']),
        _buildRow(context, ['4', '5', '6']),
        _buildRow(context, ['7', '8', '9']),
        _buildBottomRow(context),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits.map((d) => _DigitButton(
            digit: d,
            onTap: enabled ? () {
              HapticFeedback.selectionClick();
              onDigit(d);
            } : null,
          )).toList(),
    );
  }

  Widget _buildBottomRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Empty space in bottom-left
        const SizedBox(width: _DigitButton.size + 16),
        _DigitButton(
          digit: '0',
          onTap: enabled ? () {
            HapticFeedback.selectionClick();
            onDigit('0');
          } : null,
        ),
        SizedBox(
          width: _DigitButton.size + 16,
          height: _DigitButton.size + 16,
          child: Center(
            child: IconButton(
              icon: const Icon(Icons.backspace_outlined, size: 24),
              color: AppColors.primary,
              onPressed: enabled ? () {
                HapticFeedback.selectionClick();
                onDelete();
              } : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({required this.digit, this.onTap});

  final String digit;
  final VoidCallback? onTap;

  static const double size = 72;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(size / 2),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF2A3045)
                  : const Color(0xFFE8EBF0),
            ),
            child: Center(
              child: Text(
                digit,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
