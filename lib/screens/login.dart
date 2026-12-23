import 'package:material_ui/material_ui.dart';

import '../auth/auth_service.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

const _warmIvory = Color(0xFFEADFCB);
const _bronze = Color(0xFFC8B28B);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.onSignedIn});

  final AuthService auth;

  /// Receives the live context of this screen, never a captured one from a
  /// screen that has already been disposed (e.g. after sign out).
  final void Function(BuildContext context) onSignedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? 'This field is required.'
      : null;

  String? _validEmail(String? value) {
    final email = value?.trim() ?? '';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address.';
  }

  InputDecoration _fieldDecoration(String label) => InputDecoration(
    labelText: label,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: Gap.m),
    labelStyle: RavenoText.caption.copyWith(
      color: _warmIvory.withValues(alpha: 0.55),
    ),
    floatingLabelStyle: const TextStyle(color: _bronze, fontSize: 13),
    hintStyle: RavenoText.caption.copyWith(
      color: _warmIvory.withValues(alpha: 0.3),
    ),
    errorStyle: RavenoText.caption.copyWith(color: RavenoColors.error),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: _bronze.withValues(alpha: 0.28)),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: _bronze),
    ),
    errorBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: RavenoColors.error),
    ),
    focusedErrorBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: RavenoColors.error),
    ),
  );

  Future<void> _submit() async {
    // Validate ourselves so the message uses the reserved slot instead of
    // pushing the entry point down the screen.
    final problem = _validEmail(_email.text) ?? _required(_password.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.auth.signIn(_email.text.trim(), _password.text);
      if (!mounted) return;
      widget.onSignedIn(context);
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _error = 'Those details were not recognised.');
    } on SignInFailure catch (failure) {
      if (!mounted) return;
      setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0B0E10),
                  Color(0xFF15110D),
                  Color(0xFF08090A),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.15),
                radius: 0.75,
                colors: [_bronze.withValues(alpha: 0.08), Color(0x00000000)],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tight = constraints.maxHeight < 700;
                final breath = (constraints.maxHeight * (tight ? 0.045 : 0.07))
                    .clamp(12.0, 56.0)
                    .toDouble();
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Gap.gutter,
                        Gap.xxl,
                        Gap.gutter,
                        Gap.xl,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _Monogram(dimension: tight ? 132 : 220),
                                  const SizedBox(height: Gap.l),
                                  Text(
                                    'RAVENO',
                                    style: RavenoText.wordmark.copyWith(
                                      fontSize: 18,
                                      letterSpacing: 8,
                                      color: _warmIvory.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: breath),
                            SizedBox(height: tight ? Gap.xxxl : 56),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() => _error = null),
                              decoration: _fieldDecoration('Email'),
                            ),
                            const SizedBox(height: Gap.xl),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.go,
                              // Enter on the keyboard signs in, like the link.
                              onFieldSubmitted: (_) {
                                if (!_loading) _submit();
                              },
                              onChanged: (_) => setState(() => _error = null),
                              decoration: _fieldDecoration('Password').copyWith(
                                suffixIcon: Semantics(
                                  button: true,
                                  label: _obscure
                                      ? 'Show password'
                                      : 'Hide password',
                                  onTap: () =>
                                      setState(() => _obscure = !_obscure),
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _obscure = !_obscure),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: Gap.s,
                                        vertical: Gap.m,
                                      ),
                                      child: Text(
                                        _obscure ? 'show' : 'hide',
                                        style: RavenoText.caption.copyWith(
                                          fontSize: 11,
                                          color: _bronze.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Reserved so a validation message never pushes
                            // the entry point off a short screen.
                            const SizedBox(height: Gap.s),
                            SizedBox(
                              height: 18,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _error == null
                                    ? const SizedBox.shrink()
                                    : Text(
                                        _error!,
                                        style: RavenoText.caption.copyWith(
                                          color: RavenoColors.error,
                                        ),
                                      ),
                              ),
                            ),
                            SizedBox(height: tight ? Gap.xl : Gap.xxxl),
                            Semantics(
                              button: true,
                              enabled: !_loading,
                              onTap: _loading ? null : _submit,
                              child: GestureDetector(
                                onTap: _loading ? null : _submit,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: Gap.m,
                                  ),
                                  child: Text(
                                    _loading ? 'Signing in…' : 'Sign in',
                                    style: TextStyle(
                                      fontFamily: 'Cormorant',
                                      fontSize: 22,
                                      letterSpacing: 2,
                                      color: _loading
                                          ? _warmIvory.withValues(alpha: 0.4)
                                          : _bronze,
                                      decoration: _loading
                                          ? null
                                          : TextDecoration.underline,
                                      decorationColor: _bronze.withValues(
                                        alpha: 0.35,
                                      ),
                                      decorationThickness: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The mark alone is the identity here — no car icon, no badge, no frame.
class _Monogram extends StatelessWidget {
  const _Monogram({required this.dimension});

  final double dimension;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x1FC8B28B), Color(0x00000000)],
        ),
      ),
      child: SizedBox.square(
        dimension: dimension,
        child: Center(
          child: Text(
            'R',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: dimension * 0.68,
              height: 1,
              color: _bronze.withValues(alpha: 0.82),
            ),
          ),
        ),
      ),
    );
  }
}

/// Signs out, forgets the last account's state and clears the stack back to
/// the membership gate.
Future<void> signOutAndGoToLogin(BuildContext context) async {
  final state = AppScope.read(context);
  final auth = state.auth;
  await state.signOut();
  if (!context.mounted) return;
  resetToScreen(
    context,
    LoginScreen(
      auth: auth,
      onSignedIn: (context) => replaceScreen(context, const Shell()),
    ),
  );
}
