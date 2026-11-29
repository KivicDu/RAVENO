import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raveno/auth/auth_service.dart';
import 'package:raveno/main.dart';
import 'package:raveno/screens/login.dart';
import 'package:raveno/screens/onboarding.dart';
import 'package:raveno/screens/profile.dart';
import 'package:raveno/screens/splash.dart';
import 'package:raveno/state/app_state.dart';
import 'package:raveno/widgets/fluid_field.dart';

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
    // The new field breathes continuously; settle would never complete.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(auth.hasSeenOnboarding, isFalse);
    expect(find.text('Every house begins with an obsession.'), findsOneWidget);
  });

  testWidgets('background follows the finger during a slide drag', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    final signIn = auth.signIn('alex@example.com', 'password123');
    await tester.pump(const Duration(milliseconds: 600));
    await signIn;

    await tester.pumpWidget(_wrap(const OnboardingScreen(), auth));
    await tester.pump();

    final field = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is FluidFieldPainter,
    );

    double fieldPage() {
      final paint = tester.widget<CustomPaint>(field);
      return (paint.painter as FluidFieldPainter).page;
    }

    expect(fieldPage(), 0.0);
    expect(find.text('R'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    // No AI-style chrome: no counter, no dots, no Continue on early slides.
    expect(find.text('01 / 03'), findsNothing);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('swipe →'), findsNothing);
    final page = tester.getRect(find.byType(PageView));
    final skip = tester.getRect(find.text('Skip'));
    expect(skip.center.dx, greaterThan(page.center.dx));
    expect(skip.center.dy, lessThan(page.top + 100));

    // The important part: the field moves while the finger is still down,
    // not only after the PageView has chosen a destination.
    final gesture = await tester.startGesture(page.center);
    await gesture.moveBy(const Offset(-120, 0));
    await tester.pump();
    final duringDrag = fieldPage();
    expect(duringDrag, greaterThan(0.0));
    expect(duringDrag, lessThan(1.0));
    await gesture.up();
    await tester.pump();

    await tester.fling(
      find.byType(PageView),
      const Offset(-800, 0),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 5000));
    await tester.pump();

    expect(fieldPage().round(), 1);

    await tester.fling(
      find.byType(PageView),
      const Offset(-800, 0),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump();

    expect(fieldPage().round(), 2);
    expect(find.text('Enter RAVENO'), findsOneWidget);
  });
}
