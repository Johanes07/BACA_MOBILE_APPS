import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';

class LoginFormSheet extends StatefulWidget {
  const LoginFormSheet({
    super.key,
    required this.isIndonesian,
    required this.onLoginSuccess,
  });

  final bool isIndonesian;
  final ValueChanged<String> onLoginSuccess;

  @override
  State<LoginFormSheet> createState() => _LoginFormSheetState();
}

class _LoginFormSheetState extends State<LoginFormSheet> {
  final GlobalKey<ShadFormState> _formKey = GlobalKey<ShadFormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      widget.onLoginSuccess(_idController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return ShadSheet(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      title: Text(
        widget.isIndonesian ? 'Masuk ke BACA mobile' : 'Log in to BACA mobile',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      description: Text(
        widget.isIndonesian
            ? 'Masukkan BACA ID dan password Anda.'
            : 'Enter your BACA ID and password.',
      ),
      child: ShadForm(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            ShadInputFormField(
              id: 'baca_id',
              controller: _idController,
              label: const Text('BACA ID'),
              placeholder: Text(
                widget.isIndonesian
                    ? 'Masukkan BACA ID Anda'
                    : 'Enter your BACA ID',
              ),
              leading: const Padding(
                padding: EdgeInsets.all(6),
                child: PhosphorIcon(
                  PhosphorIconsRegular.user,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
              validator: (value) {
                if (value.trim().isEmpty) {
                  return widget.isIndonesian
                      ? 'BACA ID wajib diisi'
                      : 'BACA ID is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            ShadInputFormField(
              id: 'password',
              controller: _passwordController,
              obscureText: _obscurePassword,
              label: const Text('Password'),
              placeholder: Text(
                widget.isIndonesian
                    ? 'Masukkan password Anda'
                    : 'Enter your password',
              ),
              leading: const Padding(
                padding: EdgeInsets.all(6),
                child: PhosphorIcon(
                  PhosphorIconsRegular.lock,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
              trailing: GestureDetector(
                onTap: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: PhosphorIcon(
                    _obscurePassword
                        ? PhosphorIconsRegular.eyeSlash
                        : PhosphorIconsRegular.eye,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              validator: (value) {
                if (value.isEmpty) {
                  return widget.isIndonesian
                      ? 'Password wajib diisi'
                      : 'Password is required';
                }
                if (value.length < 6) {
                  return widget.isIndonesian
                      ? 'Password minimal 6 karakter'
                      : 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ShadButton.link(
                padding: EdgeInsets.zero,
                onPressed: () {
                  Navigator.of(context).pop();
                  ShadToaster.of(context).show(
                    ShadToast(
                      description: Text(
                        widget.isIndonesian
                            ? 'Silakan hubungi CS untuk reset password.'
                            : 'Please contact support to reset your password.',
                      ),
                    ),
                  );
                },
                child: Text(
                  widget.isIndonesian ? 'Lupa Password?' : 'Forgot Password?',
                  style: const TextStyle(color: AppColors.primaryBlue),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ShadButton(
                    height: 48,
                    onPressed: _submit,
                    child: Text(
                      widget.isIndonesian ? 'Masuk' : 'Log In',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ShadButton.outline(
                  height: 48,
                  width: 48,
                  padding: EdgeInsets.zero,
                  onPressed: () => widget.onLoginSuccess('BACA User'),
                  child: const PhosphorIcon(
                    PhosphorIconsDuotone.fingerprint,
                    color: AppColors.primaryBlue,
                    duotoneSecondaryColor: Color(0xFF00A896),
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
