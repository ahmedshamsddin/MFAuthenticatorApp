import 'package:base32/base32.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../models/account.dart';
import '../providers/accounts_provider.dart';

class ManualEntryScreen extends ConsumerStatefulWidget {
  const ManualEntryScreen({super.key});

  @override
  ConsumerState<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends ConsumerState<ManualEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _issuerController = TextEditingController();
  final _labelController = TextEditingController();
  final _secretController = TextEditingController();

  String _algorithm = 'SHA1';
  int _digits = 6;
  int _period = 30;
  bool _saving = false;

  @override
  void dispose() {
    _issuerController.dispose();
    _labelController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  String? _validateSecret(String? value) {
    if (value == null || value.trim().isEmpty) return 'Secret is required';
    final normalized = value.trim().toUpperCase().replaceAll('=', '');
    try {
      final bytes = base32.decode(normalized);
      if (bytes.isEmpty) return 'Secret must not be empty';
    } catch (_) {
      return 'Invalid Base32 secret';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final account = Account(
      id: Account.generateId(),
      issuer: _issuerController.text.trim(),
      label: _labelController.text.trim(),
      secret: _secretController.text.trim().toUpperCase().replaceAll('=', ''),
      algorithm: _algorithm,
      digits: _digits,
      period: _period,
      addedAt: DateTime.now(),
    );

    ref.read(accountsProvider.notifier).add(account);

    if (mounted) {
      // Pop back to the code list (pop twice: manual → add → codes)
      context.go('/codes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter manually')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.base),
          children: [
            _Field(
              controller: _issuerController,
              label: 'Issuer',
              hint: 'e.g., GitHub',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Issuer is required' : null,
              maxLength: 64,
            ),
            const SizedBox(height: AppSpacing.md),
            _Field(
              controller: _labelController,
              label: 'Account / Label',
              hint: 'e.g., user@example.com',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Label is required' : null,
              maxLength: 64,
            ),
            const SizedBox(height: AppSpacing.md),
            _Field(
              controller: _secretController,
              label: 'Secret key',
              hint: 'Base32-encoded secret',
              validator: _validateSecret,
              keyboardType: TextInputType.visiblePassword,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(label: 'Algorithm'),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'SHA1', label: Text('SHA-1')),
                ButtonSegment(value: 'SHA256', label: Text('SHA-256')),
                ButtonSegment(value: 'SHA512', label: Text('SHA-512')),
              ],
              selected: {_algorithm},
              onSelectionChanged: (s) => setState(() => _algorithm = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(label: 'Digits'),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 6, label: Text('6 digits')),
                ButtonSegment(value: 8, label: Text('8 digits')),
              ],
              selected: {_digits},
              onSelectionChanged: (s) => setState(() => _digits = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(label: 'Refresh period'),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 30, label: Text('30 seconds')),
                ButtonSegment(value: 60, label: Text('60 seconds')),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Add account'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color:
            isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
      ),
    );
  }
}
