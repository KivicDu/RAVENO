import 'package:material_ui/material_ui.dart';

import 'auth/auth_service.dart';
import 'screens/login.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'screens/splash.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';

/// Top-level gate: splash, then login, then onboarding on first sign-in.
class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  void _enter(AuthService auth, BuildContext context) {
    if (!auth.hasSeenOnboarding) {
      replaceScreen(context, const OnboardingScreen());
    } else {
      replaceScreen(context, const Shell());
    }
  }

  void _onSplashDone() {
    final auth = AppScope.read(context).auth;
    if (!auth.isSignedIn) {
      replaceScreen(
        context,
        LoginScreen(
          auth: auth,
          onSignedIn: (context) => _enter(auth, context),
        ),
      );
    } else {
      _enter(auth, context);
    }
  }

  @override
  Widget build(BuildContext context) => SplashScreen(onDone: _onSplashDone);
}
