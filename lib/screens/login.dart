import 'package:material_ui/material_ui.dart';

import '../auth/auth_service.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.auth,
    required this.onSignedIn,
  });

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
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
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Gap.gutter,
              Gap.xxxl,
              Gap.gutter,
              Gap.xl,
            ),
            children: [
              Text('RAVENO', style: RavenoText.wordmark),
              const SizedBox(height: Gap.xxl),
              Text('PRIVATE ACCESS', style: RavenoText.eyebrow),
              const SizedBox(height: Gap.m),
              Text('Welcome back.', style: RavenoText.headline),
              const SizedBox(height: Gap.m),
              Text(
                'Sign in to continue to your private collection.',
                style: RavenoText.body,
              ),
              const SizedBox(height: Gap.xxxl),
              TextFormField(
                controller: _email,
                validator: _validEmail,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  hintText: 'alex@example.com',
                ),
              ),
              const SizedBox(height: Gap.l),
              TextFormField(
                controller: _password,
                validator: _required,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'At least 8 characters',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: Gap.m),
                Text(
                  _error!,
                  style: RavenoText.caption.copyWith(
                    color: RavenoColors.error,
                  ),
                ),
              ],
              const SizedBox(height: Gap.xl),
              PrimaryButton(
                _loading ? 'Signing in…' : 'Enter RAVENO',
                onPressed: _loading ? null : _submit,
              ),
              const SizedBox(height: Gap.l),
              Center(
                child: Text(
                  'Prototype only · credentials are accepted locally',
                  style: RavenoText.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Signs out and clears the stack back to the membership gate.
Future<void> signOutAndGoToLogin(BuildContext context) async {
  final auth = AppScope.read(context).auth;
  await auth.signOut();
  if (!context.mounted) return;
  resetToScreen(
    context,
    LoginScreen(
      auth: auth,
      onSignedIn: (context) => replaceScreen(context, const Shell()),
    ),
  );
}
