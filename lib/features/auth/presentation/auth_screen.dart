import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import 'auth_controller.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Log in and sign up on one screen with a mode toggle. No navigation on
/// success: AppGate swaps to the task list when the auth stream emits.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  var _isSignUp = false;
  var _obscure = true;
  // The email field's own key lets "Forgot password?" validate it alone.
  // Both keys are replaced on mode toggle, which clears stale validation messages
  // while the controllers keep what was typed.
  var _formKey = GlobalKey<FormState>();
  var _emailFieldKey = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    if (_isSignUp) setState(() {});
  }

  static String? _validateEmail(String? value) =>
      _emailPattern.hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a valid email address';

  static String? _validatePassword(String? value) =>
      (value ?? '').length >= 6 ? null : 'Password needs at least 6 characters';

  void _toggleMode() {
    setState(() {
      _isSignUp = !_isSignUp;
      _formKey = GlobalKey<FormState>();
      _emailFieldKey = GlobalKey<FormFieldState<String>>();
    });
    ref.invalidate(authControllerProvider);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final controller = ref.read(authControllerProvider.notifier);
    if (_isSignUp) {
      await controller.signUp(_email.text, _password.text);
    } else {
      await controller.signIn(_email.text, _password.text);
    }
  }

  Future<void> _forgotPassword() async {
    if (!(_emailFieldKey.currentState?.validate() ?? false)) return;
    final email = _email.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email);
    if (ok) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('Password reset email sent to $email')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = ref.watch(authControllerProvider);
    final failure = auth.hasError && !auth.isLoading ? auth.error : null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(isSignUp: _isSignUp),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _Label('Email'),
                          KeyedSubtree(
                            key: const ValueKey('auth-email'),
                            child: TextFormField(
                              key: _emailFieldKey,
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              style: AppText.body(context),
                              decoration: const InputDecoration(
                                hintText: 'you@example.com',
                              ),
                              validator: _validateEmail,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const _Label('Password'),
                          TextFormField(
                            key: const ValueKey('auth-password'),
                            controller: _password,
                            obscureText: _obscure,
                            autofillHints: [
                              _isSignUp
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            textInputAction: TextInputAction.done,
                            style: AppText.body(context),
                            onFieldSubmitted: (_) => _submit(),
                            validator: _validatePassword,
                            decoration: InputDecoration(
                              hintText: _isSignUp
                                  ? 'Choose a password'
                                  : 'Your password',
                              suffixIcon: IconButton(
                                key: const ValueKey('auth-toggle-visibility'),
                                tooltip: _obscure
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          if (_isSignUp)
                            _PasswordHint(met: _password.text.length >= 6)
                          else
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                key: const ValueKey('auth-forgot'),
                                onPressed: auth.isLoading
                                    ? null
                                    : _forgotPassword,
                                child: const Text('Forgot password?'),
                              ),
                            ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            child: failure is AppFailure
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: _ErrorRow(message: failure.message),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                          SizedBox(height: _isSignUp ? 28 : 16),
                          FilledButton(
                            key: const ValueKey('auth-submit'),
                            onPressed: auth.isLoading ? null : _submit,
                            child: auth.isLoading
                                ? SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: p.onAccent,
                                    ),
                                  )
                                : Text(_isSignUp ? 'Create account' : 'Log in'),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              key: const ValueKey('auth-toggle-mode'),
                              onPressed: _toggleMode,
                              child: Text(
                                _isSignUp
                                    ? 'Already have an account? Log in'
                                    : 'New here? Create an account',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isSignUp});

  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark ? p.surface : p.ink;
    final onPanel = dark ? p.ink : p.background;

    return Container(
      decoration: BoxDecoration(
        color: panel,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(size: 56),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...previous, ?current],
                ),
                child: Column(
                  key: ValueKey(isSignUp),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSignUp ? "Let's get started!" : 'Welcome back!',
                      style: AppText.headline(context).copyWith(color: onPanel),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isSignUp
                          ? 'Create an account to keep your tasks in sync.'
                          : 'Log in to pick up where you left off.',
                      style: AppText.body(context)
                          .copyWith(color: onPanel.withValues(alpha: 0.72)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Text(text, style: AppText.label(context)),
  );
}

class _PasswordHint extends StatelessWidget {
  const _PasswordHint({required this.met});

  final bool met;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = met ? p.ink : p.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 2),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: Icon(
              met ? Icons.check_circle_rounded : Icons.circle_outlined,
              key: ValueKey(met),
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'At least 6 characters',
            style: AppText.meta(context).copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('auth-error'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.high.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 20, color: p.highText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppText.body(context).copyWith(color: p.highText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
