import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Renders a TOTP code with monospace styling.
///
/// Turns red when [isExpiring] is true (final 5 seconds of the window).
class CodeDisplay extends StatelessWidget {
  const CodeDisplay({
    super.key,
    required this.code,
    required this.isExpiring,
  });

  final String code;
  final bool isExpiring;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      style: AppTextStyles.totpCode.copyWith(
        color: isExpiring ? AppColors.codeExpiring : AppColors.codeActive,
      ),
      child: Text(
        code,
        textAlign: TextAlign.center,
        semanticsLabel: _spokenCode(code),
      ),
    );
  }

  /// Converts '123456' → '1 2 3 4 5 6' for screen readers.
  String _spokenCode(String raw) =>
      raw.replaceAll(' ', '').split('').join(' ');
}
