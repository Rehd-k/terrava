import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/core/widgets/terrava_logo.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

@RoutePage()
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email});

  final String? email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _codeSent = false;
  var _submitting = false;
  var _obscurePassword = true;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_codeSent && !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _formError = null;
    });
    try {
      await ref
          .read(authSessionProvider.notifier)
          .requestPasswordReset(email: _emailController.text.trim());
      if (!mounted) return;
      setState(() => _codeSent = true);
    } catch (error) {
      final message = error is ApiException ? error.message : error.toString();
      if (mounted) setState(() => _formError = message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _formError = null;
    });
    try {
      await ref
          .read(authSessionProvider.notifier)
          .resetPassword(
            email: _emailController.text.trim(),
            code: _codeController.text.trim(),
            password: _passwordController.text,
          );
      if (mounted) context.router.maybePop(true);
    } catch (error) {
      final message = error is ApiException ? error.message : error.toString();
      if (mounted) setState(() => _formError = message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              const Center(
                child: TerravaLogo(
                  variant: TerravaLogoVariant.colored,
                  height: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _codeSent ? 'Check WhatsApp' : 'Forgot password',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _codeSent
                    ? 'Enter the 6-digit code sent to the WhatsApp number on your account, then choose a new password.'
                    : 'We will send a 6-digit code to the WhatsApp number saved on your account.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: TerravaColors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: TerravaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _emailController,
                        enabled: !_codeSent && !_submitting,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: _codeSent
                            ? TextInputAction.next
                            : TextInputAction.done,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        decoration: _fieldDecoration('Email'),
                        onFieldSubmitted: (_) {
                          if (!_codeSent) _sendCode();
                        },
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (!_emailPattern.hasMatch(email)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      if (_codeSent) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: _fieldDecoration('Reset code'),
                          validator: (value) {
                            if (!RegExp(r'^\d{6}$').hasMatch(value ?? '')) {
                              return 'Enter the 6-digit code';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration:
                              _fieldDecoration(
                                'New password',
                                helper: 'At least 8 characters',
                              ).copyWith(
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                          validator: (value) {
                            if (value == null || value.length < 8) {
                              return 'Use at least 8 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _reset(),
                          decoration: _fieldDecoration('Confirm password'),
                          validator: (value) {
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_formError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _formError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TerravaColors.error),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submitting
                    ? null
                    : (_codeSent ? _reset : _sendCode),
                style: FilledButton.styleFrom(
                  backgroundColor: TerravaColors.primary,
                  foregroundColor: TerravaColors.onPrimary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _submitting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: TerravaColors.onPrimary,
                        ),
                      )
                    : Text(_codeSent ? 'Update password' : 'Send code'),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _submitting ? null : _sendCode,
                  child: const Text('Send a new code'),
                ),
                TextButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() {
                          _codeSent = false;
                          _formError = null;
                          _codeController.clear();
                        }),
                  child: const Text('Use a different email'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String label, {String? helper}) {
  return InputDecoration(
    labelText: label,
    helperText: helper,
    filled: true,
    fillColor: TerravaColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}
