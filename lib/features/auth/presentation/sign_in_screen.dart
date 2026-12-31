import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/core/widgets/legal_links_note.dart';
import 'package:terrava/core/widgets/terrava_logo.dart';
import 'package:terrava/features/auth/data/social_auth.dart';
import 'package:terrava/features/auth/presentation/social_profile_sheet.dart';
import 'package:terrava/features/auth/providers/auth_session_provider.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

@RoutePage()
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, @QueryParam('intent') this.intent});

  /// Why the account is needed: `save`, `inquire`, `list`, or `roommate`.
  final String? intent;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _registering = false;
  var _submitting = false;
  var _obscurePassword = true;
  var _emailTaken = false;
  String? _purpose;
  String? _listerRole;
  String? _formError;

  @override
  void initState() {
    super.initState();
    if (widget.intent == 'list') {
      _purpose = 'LIST';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _needsListerRole => _purpose == 'LIST' || _purpose == 'BOTH';

  String _headline() {
    if (!_registering) return 'Welcome back';
    return switch (widget.intent) {
      'save' => 'Save this listing',
      'inquire' => 'Message the lister',
      'list' => 'List a property',
      'roommate' => 'Find a roommate',
      'report' => 'Report a problem',
      _ => 'Create your account',
    };
  }

  String _leadCopy() {
    if (_registering) {
      return switch (widget.intent) {
        'save' => 'Create an account to keep this beacon on your saved list.',
        'inquire' =>
          'Create an account to message the lister about this property.',
        'list' =>
          'Create an account to pin a property and set your agency fee.',
        'roommate' =>
          'Create an account to publish a roommate profile and message people.',
        'report' =>
          'Create an account so our team can follow up on your report.',
        _ =>
          'Join Terra to save listings, message listers, or list a property.',
      };
    }
    return switch (widget.intent) {
      'save' => 'Sign in to save this listing to your account.',
      'inquire' => 'Sign in to message the lister.',
      'list' => 'Sign in to list a property on the map.',
      'roommate' => 'Sign in to publish a roommate profile or message someone.',
      'report' => 'Sign in so our team can follow up on your report.',
      _ => 'Sign in to continue buyer and lister conversations.',
    };
  }

  String? _buttonLabel() {
    if (_emailTaken && _registering) return 'Sign in instead';
    if (!_registering) return 'Sign in';
    return 'Create account';
  }

  Future<void> _submit() async {
    if (_emailTaken && _registering) {
      setState(() {
        _registering = false;
        _emailTaken = false;
        _formError = null;
        _submitting = true;
      });
      try {
        await ref
            .read(authSessionProvider.notifier)
            .login(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
        if (mounted) context.router.maybePop(true);
      } catch (error) {
        final message = error is ApiException
            ? error.message
            : error.toString();
        if (mounted) setState(() => _formError = message);
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_registering && _purpose == null) {
      setState(() => _formError = 'Choose how you will use Terra.');
      return;
    }
    if (_registering && _needsListerRole && _listerRole == null) {
      setState(() => _formError = 'Choose how you list property.');
      return;
    }

    setState(() {
      _submitting = true;
      _formError = null;
      _emailTaken = false;
    });
    try {
      final notifier = ref.read(authSessionProvider.notifier);
      if (_registering) {
        await notifier.register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          accountPurpose: _purpose!,
          listerRole: _needsListerRole ? _listerRole : null,
        );
      } else {
        await notifier.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
      if (mounted) context.router.maybePop(true);
    } catch (error) {
      final message = error is ApiException ? error.message : error.toString();
      final taken =
          error is ApiException &&
          error.statusCode == 409 &&
          message.toLowerCase().contains('email');
      setState(() {
        _emailTaken = taken;
        _formError = taken ? null : message;
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _forgotPassword() async {
    final reset = await context.router.push<bool>(
      ForgotPasswordRoute(email: _emailController.text.trim()),
    );
    if (reset == true && mounted) context.router.maybePop(true);
  }

  Future<void> _continueWith({required bool google}) async {
    setState(() {
      _submitting = true;
      _formError = null;
    });
    try {
      final credential = google
          ? await signInWithGoogle()
          : await signInWithApple();
      final notifier = ref.read(authSessionProvider.notifier);
      final signedIn = google
          ? await notifier.loginWithGoogle(
              idToken: credential.idToken,
              name: credential.name,
            )
          : await notifier.loginWithApple(
              idToken: credential.idToken,
              name: credential.name,
            );
      if (!mounted) return;
      if (signedIn.accountPurpose == null) {
        final finished = await showSocialProfileSheet(context, ref);
        if (!finished) {
          await ref.read(authSessionProvider.notifier).logout();
          return;
        }
      }
      if (mounted) context.router.maybePop(true);
    } on SocialAuthException catch (error) {
      if (error.message.contains('cancelled')) return;
      setState(() => _formError = error.message);
    } catch (error) {
      final message = error.toString();
      if (message.contains('canceled') || message.contains('cancelled')) {
        return;
      }
      setState(() {
        _formError = error is ApiException ? error.message : message;
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showReviewNote =
        _registering && (widget.intent == 'list' || _needsListerRole);

    return Scaffold(
      backgroundColor: TerravaColors.surface,
      appBar: AppBar(
        backgroundColor: TerravaColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: AutofillGroup(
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
                  _headline(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _leadCopy(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: TerravaColors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                if (googleSignInConfigured) ...[
                  _SocialButton(
                    label: 'Continue with Google',
                    onPressed: _submitting
                        ? null
                        : () => _continueWith(google: true),
                  ),
                  const SizedBox(height: 8),
                ],
                if (appleSignInConfigured) ...[
                  _SocialButton(
                    label: 'Continue with Apple',
                    onPressed: _submitting
                        ? null
                        : () => _continueWith(google: false),
                  ),
                  const SizedBox(height: 8),
                ],
                if (googleSignInConfigured || appleSignInConfigured) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: TextStyle(
                            color: TerravaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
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
                        if (_registering) ...[
                          const _FieldLabel('I want to'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _Choice(
                                label: 'Find a property',
                                selected: _purpose == 'BROWSE',
                                onTap: () => setState(() {
                                  _purpose = 'BROWSE';
                                  _listerRole = null;
                                  _formError = null;
                                }),
                              ),
                              _Choice(
                                label: 'List a property',
                                selected: _purpose == 'LIST',
                                onTap: () => setState(() {
                                  _purpose = 'LIST';
                                  _formError = null;
                                }),
                              ),
                              _Choice(
                                label: 'Both',
                                selected: _purpose == 'BOTH',
                                onTap: () => setState(() {
                                  _purpose = 'BOTH';
                                  _formError = null;
                                }),
                              ),
                            ],
                          ),
                          if (_needsListerRole) ...[
                            const SizedBox(height: 16),
                            const _FieldLabel('I list as'),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final option in const [
                                  ('OWNER', 'Owner'),
                                  ('AGENT', 'Agent'),
                                  ('ESTATE_MANAGER', 'Estate manager'),
                                  ('TENANT', 'Tenant'),
                                ])
                                  _Choice(
                                    label: option.$2,
                                    selected: _listerRole == option.$1,
                                    onTap: () => setState(() {
                                      _listerRole = option.$1;
                                      _formError = null;
                                    }),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            decoration: _fieldDecoration('Full name'),
                            validator: (value) {
                              if (value == null || value.trim().length < 2) {
                                return 'Enter your name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            decoration: _fieldDecoration(
                              'Phone',
                              helper:
                                  'WhatsApp number for reset codes and listing questions.',
                            ),
                            validator: (value) {
                              final digits = (value ?? '').replaceAll(
                                RegExp(r'\D'),
                                '',
                              );
                              if (digits.length < 10 || digits.length > 15) {
                                return 'Enter a phone number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          decoration: _fieldDecoration(
                            'Email',
                            errorText: _emailTaken
                                ? 'This email already has an account.'
                                : null,
                          ),
                          onChanged: (_) {
                            if (_emailTaken || _formError != null) {
                              setState(() {
                                _emailTaken = false;
                                _formError = null;
                              });
                            }
                          },
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (!_emailPattern.hasMatch(email)) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: [
                            _registering
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          onFieldSubmitted: (_) => _submit(),
                          decoration:
                              _fieldDecoration(
                                'Password',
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
                        if (!_registering)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _submitting ? null : _forgotPassword,
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: TerravaColors.onSurfaceVariant,
                              ),
                              child: const Text('Forgot password?'),
                            ),
                          ),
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
                if (showReviewNote) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Review usually comes before your first listing. Browsing starts now.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TerravaColors.onSurfaceVariant,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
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
                      : Text(_buttonLabel()!),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() {
                          _registering = !_registering;
                          _emailTaken = false;
                          _formError = null;
                        }),
                  child: Text(
                    _registering
                        ? 'Already have an account? Sign in'
                        : 'New to Terra? Create an account',
                  ),
                ),
                const SizedBox(height: 4),
                const LegalLinksNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: TerravaColors.onSurface,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: TerravaColors.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(label),
    );
  }
}

InputDecoration _fieldDecoration(
  String label, {
  String? helper,
  String? errorText,
}) {
  return InputDecoration(
    labelText: label,
    helperText: helper,
    errorText: errorText,
    filled: true,
    fillColor: TerravaColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? TerravaColors.primary : TerravaColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? TerravaColors.onPrimary
                  : TerravaColors.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
