import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raveno/auth/auth_service.dart';
import 'package:raveno/main.dart';
import 'package:raveno/screens/login.dart';
import 'package:raveno/screens/onboarding.dart';
import 'package:raveno/screens/profile.dart';
import 'package:raveno/screens/splash.dart';
import 'package:raveno/state/app_state.dart';

Widget _wrap(Widget child, AuthService auth) => AppScope(
  state: AppState(auth),
  child: MaterialApp(home: child),
);

void main() {
  testWidgets('cold start without a session shows login after the splash', (
    tester,
  ) async {
    await tester.pumpWidget(RavenoApp());
    await tester.pump();
    expect(find.text('FOR THOSE WHO KNOW.'), findsOneWidget);
    await tester.pump(splashDuration);
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('login validates email and signs in with valid details', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    var signedIn = false;
    await tester.pumpWidget(
      _wrap(
        LoginScreen(auth: auth, onSignedIn: (_) => signedIn = true),
        auth,
      ),
    );

    expect(find.text('R'), findsOneWidget);
    expect(find.text('RAVENO'), findsOneWidget);
    expect(find.text('Welcome back.'), findsNothing);
    expect(find.text('FOR THOSE WHO KNOW.'), findsNothing);
    expect(
      find.text('Prototype only · credentials are accepted locally'),
      findsNothing,
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'not-an-email');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(signedIn, isFalse);

    await tester.enterText(fields.at(0), 'alex@example.com');
    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(signedIn, isTrue);
    expect(auth.isSignedIn, isTrue);
  });

  testWidgets('skip persists onboarding flag and enters the shell', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    // The mock sign-in waits 600ms; advance fake time before awaiting it.
    final signIn = auth.signIn('alex@example.com', 'password123');
    await tester.pump(const Duration(milliseconds: 600));
    await signIn;
    await tester.pumpWidget(_wrap(const OnboardingScreen(), auth));

    await tester.tap(find.text('Skip'));
    // Home runs a continuous entrance loop; settle would never complete.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(auth.hasSeenOnboarding, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('sign out then sign in again uses a live context', (tester) async {
    final auth = AuthService.inMemory();
    final signIn = auth.signIn('alex@example.com', 'password123');
    await tester.pump(const Duration(milliseconds: 600));
    await signIn;
    await auth.completeOnboarding();

    await tester.pumpWidget(
      _wrap(const Scaffold(body: ProfileScreen()), auth),
    );
    await tester.scrollUntilVisible(
      find.text('Sign out'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'alex@example.com');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(auth.isSignedIn, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('debug replay restarts the onboarding chapters', (tester) async {
    final auth = AuthService.inMemory();
    final signIn = auth.signIn('alex@example.com', 'password123');
    await tester.pump(const Duration(milliseconds: 600));
    await signIn;
    await auth.completeOnboarding();

    await tester.pumpWidget(
      _wrap(const Scaffold(body: ProfileScreen()), auth),
    );
    await tester.scrollUntilVisible(
      find.text('Replay onboarding'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Replay onboarding'));
    await tester.pumpAndSettle();

    expect(auth.hasSeenOnboarding, isFalse);
    expect(find.text('Every house begins with an obsession.'), findsOneWidget);
  });

  testWidgets('background glides from left to centre across slides', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    final signIn = auth.signIn('alex@example.com', 'password123');
    await tester.pump(const Duration(milliseconds: 600));
    await signIn;

    await tester.pumpWidget(_wrap(const OnboardingScreen(), auth));
    expect(
      tester.widget<Image>(find.byType(Image)).alignment,
      Alignment(-1, 0),
    );

    // No AI-style chrome: no counter, no dots, no Continue on early slides.
    expect(find.text('01 / 03'), findsNothing);
    expect(find.text('Continue'), findsNothing);
    final page = tester.getRect(find.byType(PageView));
    final skip = tester.getRect(find.text('Skip'));
    expect(skip.center.dx, greaterThan(page.center.dx));
    expect(skip.center.dy, lessThan(page.top + 100));

    await tester.fling(
      find.byType(PageView),
      const Offset(-400, 0),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(tester.widget<Image>(find.byType(Image)).alignment, Alignment(0, 0));
    expect(find.text('Enter RAVENO'), findsNothing);

    await tester.fling(
      find.byType(PageView),
      const Offset(-400, 0),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(tester.widget<Image>(find.byType(Image)).alignment, Alignment(1, 0));
    expect(find.text('Enter RAVENO'), findsOneWidget);
  });
}
