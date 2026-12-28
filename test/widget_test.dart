import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raveno/auth/auth_service.dart';
import 'package:raveno/data/exhibition.dart';
import 'package:raveno/data/vehicle.dart';
import 'package:raveno/main.dart';
import 'package:raveno/screens/home.dart';
import 'package:raveno/screens/reservation.dart';
import 'package:raveno/screens/shell.dart';
import 'package:raveno/screens/splash.dart';
import 'package:raveno/screens/wing.dart';
import 'package:raveno/state/app_state.dart';
import 'package:raveno/theme/raveno_theme.dart';
import 'package:raveno/widgets/fluid_field.dart';
import 'package:raveno/widgets/icons.dart';

bool marqueAsset(WidgetTester tester, String name) => find
    .byWidgetPredicate((widget) {
      if (widget is! Image || widget.image is! AssetImage) return false;
      return (widget.image as AssetImage).assetName.endsWith('/$name');
    })
    .evaluate()
    .isNotEmpty;

/// Seventeen doors cannot all sit inside one viewport. Bring a door into view
/// the way a visitor would walk down the landing, then enter it.
Future<void> enterDoor(WidgetTester tester, String name) async {
  final door = find.byKey(Key('door-$name'));
  if (door.evaluate().isEmpty) {
    await tester.dragUntilVisible(
      door,
      find.byKey(const Key('vestibule')),
      const Offset(0, -240),
    );
    await tester.pump();
  }
  await tester.ensureVisible(door);
  await tester.pump();
  await tester.tap(door);
}

void main() {
  testWidgets('home screen shows the wordmark', (tester) async {
    await tester.pumpWidget(RavenoApp());
    expect(find.text('RAVENO'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('RAVENO'), matching: find.byType(FittedBox)),
      findsOneWidget,
    );
  });

  testWidgets('bottom strip keeps five silent marks and names one room', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: RavenoNavBar(
            selected: Tabs.home,
            onSelect: (_) {},
          ),
        ),
      ),
    );

    // At rest: five marks, no words. Only the room in use is named.
    expect(find.text('Home'), findsOneWidget);
    for (final quiet in ['Collection', 'Saved', 'Concierge', 'Profile']) {
      expect(find.text(quiet), findsNothing);
    }
    for (final gone in ['ENTRANCE', 'REGISTER', 'KEPT', 'MEMBER', '01']) {
      expect(find.text(gone), findsNothing);
    }

    final active = tester.widget<Text>(find.text('Home'));
    expect(active.style?.fontFamily, 'Inter');
    expect(active.style?.fontSize, 9.5);
    expect(active.style?.letterSpacing, 0.3);
    expect(active.style?.fontWeight, FontWeight.w500);
    expect(active.style?.color, const Color(0xFFF1EDE4));

    // Four line marks plus the rotating marque crest.
    final icons = tester.widgetList<RIcon>(find.byType(RIcon)).toList();
    expect(icons, hasLength(4));
    expect(icons.first.type, RIconType.home);
    expect(icons.first.color, RavenoColors.gold);
    expect(icons[1].color, const Color(0x61F1EDE4));

    // The Collection mark is the owner's archive: Ferrari first, then the
    // next marque after the slow rotation.
    expect(marqueAsset(tester, 'ferrari-logo-2002.png'), isTrue);
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 700));
    expect(marqueAsset(tester, 'porsche-logo-2014.png'), isTrue);

    // One full-width black strip with a hairline, not a floating card.
    final strip = tester.widget<DecoratedBox>(
      find.byKey(const Key('nav-strip')),
    );
    final decoration = strip.decoration as BoxDecoration;
    expect(decoration.color, RavenoColors.ground);
    expect(
      decoration.border,
      const Border(top: BorderSide(color: Color(0x14F1EDE4))),
    );
  });

  testWidgets('a tab change pulls the vestibule up from the strip', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.byKey(const Key('vestibule')), findsNothing);

    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 120));

    // Halfway through, the new room is rising over the old one; both are
    // still on screen, so the page is pulled up rather than swapped.
    expect(find.byKey(const Key('vestibule')), findsOneWidget);
    expect(find.text('Collection'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('vestibule')), findsOneWidget);
    expect(find.text('R'), findsNothing);
    expect(find.text('Home'), findsNothing);

    // The open collection begins alphabetically; the private landing sits
    // below. None of the inventory furniture is on the walls.
    expect(find.text('SUPERCARS'), findsNothing);
    expect(find.text('HYPERCARS'), findsNothing);
    expect(find.byKey(const Key('door-Aston Martin')), findsOneWidget);
    expect(marques, hasLength(17));
    expect(find.text('Search marque or model'), findsNothing);
    expect(find.text('THE CURATED VAULT'), findsNothing);
    expect(find.text('Selected for distinction'), findsNothing);
    expect(find.text('Design preview · illustrative inventory'), findsNothing);
  });

  testWidgets('a door opens its own room and a work opens the viewing room', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));

    await enterDoor(tester, 'Ferrari');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Ferrari is hung on its own grammar, with only the object and its year.
    expect(find.byKey(const Key('room-ferrari')), findsOneWidget);
    expect(
      find.text(marques.firstWhere((marque) => marque.name == 'Ferrari').line),
      findsOneWidget,
    );
    expect(find.text('12Cilindri'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Enquire privately'), findsOneWidget);
    expect(find.text('Price'), findsNothing);
    expect(find.text('Mileage'), findsNothing);
    expect(find.text('Specifications'), findsNothing);

    await tester.tap(find.byKey(const Key('work-Ferrari-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Standing in front of one work: no crop, no specification, no counter.
    expect(find.byKey(const Key('viewing-room')), findsOneWidget);
    expect(find.text('12Cilindri'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('01 / 04'), findsNothing);

    await tester.tap(find.byType(QuietBack).last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('room-ferrari')), findsOneWidget);
  });

  testWidgets('the detail page offers the automobile privately, without a '
      'price', (tester) async {
    final ferrari = marques.firstWhere((marque) => marque.slug == 'ferrari');
    await tester.pumpWidget(MaterialApp(home: ViewingRoom(marque: ferrari)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('viewing-room')), findsOneWidget);
    expect(find.text('OFFERED FOR SALE'), findsOneWidget);
    expect(find.text('Offered for sale'), findsNothing);
    expect(find.text('FERRARI'), findsOneWidget);
    expect(find.text('12Cilindri'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Italy'), findsOneWidget);
    expect(find.text('Enquire privately'), findsOneWidget);
    expect(find.text('Request a private viewing'), findsOneWidget);
    expect(find.text('ALSO IN THIS ROOM'), findsOneWidget);

    // The house never invents a figure or a specification to fill the page.
    expect(find.text('Price'), findsNothing);
    expect(find.text('Mileage'), findsNothing);
    expect(find.text('Specifications'), findsNothing);
    expect(find.text('01 / 04'), findsNothing);
  });

  testWidgets('each door leads to a room with a different hanging', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));

    const rooms = {
      'Ferrari': 'room-ferrari',
      'Lamborghini': 'room-lamborghini',
      'Porsche': 'room-porsche',
    };
    for (final entry in rooms.entries) {
      await enterDoor(tester, entry.key);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(Key(entry.value)), findsOneWidget);
      await tester.tap(find.byType(QuietBack).last);
      await tester.pump(const Duration(milliseconds: 300));
    }
  });

  testWidgets('the index finds a work and opens it', (tester) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byKey(const Key('index-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('index-room')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Revuelto');
    await tester.pump();
    expect(find.byKey(const Key('index-result-Lamborghini-0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('index-result-Lamborghini-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('viewing-room')), findsOneWidget);
    expect(find.text('2023'), findsOneWidget);
  });

  testWidgets('the vestibule hangs the open collection and hides the private '
      'landing', (tester) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));

    final open = alphabeticalMarques();
    final boutique = alphabeticalMarques(boutique: true);

    expect(
      open.map((marque) => marque.name),
      orderedEquals([
        'Aston Martin',
        'Bugatti',
        'Ferrari',
        'Gordon Murray Automotive',
        'Koenigsegg',
        'Lamborghini',
        'Maserati',
        'McLaren',
        'Pagani',
        'Porsche',
        'Rimac',
      ]),
    );
    expect(
      boutique.map((marque) => marque.name),
      orderedEquals([
        'Apollo Automobil',
        'Czinger',
        'De Tomaso',
        'Hennessey',
        'Pininfarina',
        'Zenvo',
      ]),
    );

    for (final marque in open) {
      await tester.dragUntilVisible(
        find.byKey(Key('door-${marque.name}')),
        find.byKey(const Key('vestibule')),
        const Offset(0, -240),
      );
      expect(find.byKey(Key('door-${marque.name}')), findsOneWidget);
    }

    expect(find.text('SUPERCARS'), findsNothing);
    expect(find.text('HYPERCARS'), findsNothing);

    // The public account never sees the private landing — no locked frame and
    // no mention of its name.
    await tester.fling(
      find.byKey(const Key('vestibule')),
      const Offset(0, -1200),
      1200,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('boutique-section')), findsNothing);
    expect(find.text('PRIVATE'), findsNothing);
    expect(find.text('BOUTIQUE'), findsNothing);
    expect(find.textContaining('Boutique'), findsNothing);
    expect(find.byKey(const Key('door-Zenvo')), findsNothing);

    expect(marques, hasLength(17));
    expect(marquesIn(MarqueTier.supercar), hasLength(6));
    expect(marquesIn(MarqueTier.hypercar), hasLength(5));
    expect(marquesIn(MarqueTier.boutique), hasLength(6));
  });

  testWidgets('a photographed door softens its image behind a centred mark', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Each door is inset from the screen and separated from the next frame.
    final viewportWidth = tester
        .getSize(find.byKey(const Key('vestibule')))
        .width;
    final first = tester.getRect(find.byKey(const Key('door-Aston Martin')));
    final second = tester.getRect(find.byKey(const Key('door-Bugatti')));
    expect(first.left, closeTo(Gap.l, 0.01));
    expect(first.right, closeTo(viewportWidth - Gap.l, 0.01));
    expect(second.top - first.bottom, closeTo(Gap.m, 0.01));

    final ferrari = marques.firstWhere((marque) => marque.slug == 'ferrari');
    final door = find.byKey(const Key('door-Ferrari'));
    await tester.dragUntilVisible(
      door,
      find.byKey(const Key('vestibule')),
      const Offset(0, -240),
    );
    await tester.pump();

    // The photograph is a blurred texture under a dark scrim, then a glass
    // pane blurs it again behind the mark.
    expect(
      find.descendant(of: door, matching: find.byType(ImageFiltered)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: door, matching: find.byType(BackdropFilter)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: door,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == const Color(0x80050607),
        ),
      ),
      findsOneWidget,
    );

    // The door is one lock-up: the marque's own mark, then its name.
    final logo = find.descendant(
      of: door,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == ferrari.logo,
      ),
    );
    final name = find.descendant(of: door, matching: find.text('Ferrari'));
    expect(logo, findsOneWidget);
    expect(name, findsOneWidget);

    final centre = tester.getCenter(door).dx;
    expect(tester.getCenter(logo).dx, closeTo(centre, 0.5));
    expect(tester.getCenter(name).dx, closeTo(centre, 0.5));
    expect(
      find.descendant(of: door, matching: find.text(ferrari.line)),
      findsNothing,
    );
  });

  testWidgets('the landing switches to a two-column grid of square marks', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Large doors are the default. The toggle changes the landing without
    // changing the alphabetical order.
    expect(find.text('Aston Martin'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collection-view-toggle')));
    await tester.pump();

    final viewportWidth = tester
        .getSize(find.byKey(const Key('vestibule')))
        .width;
    final first = find.byKey(const Key('door-Aston Martin'));
    final second = find.byKey(const Key('door-Bugatti'));
    final firstRect = tester.getRect(first);
    final secondRect = tester.getRect(second);
    final expectedCell = (viewportWidth - Gap.l * 2 - Gap.m) / 2;

    expect(firstRect.left, closeTo(Gap.l, 0.01));
    expect(firstRect.width, closeTo(expectedCell, 0.01));
    expect(firstRect.height, closeTo(expectedCell, 0.01));
    expect(secondRect.left, closeTo(firstRect.right + Gap.m, 0.01));
    expect(secondRect.top, closeTo(firstRect.top, 0.01));

    // A grid pane is a mark only: no marque name, and the photograph still
    // sits under a full-cell glass sheet.
    expect(
      find.descendant(of: first, matching: find.text('Aston Martin')),
      findsNothing,
    );
    expect(
      find.descendant(of: first, matching: find.byType(BackdropFilter)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.byType(ImageFiltered)),
      findsOneWidget,
    );
    final aston = marques.firstWhere((marque) => marque.slug == 'aston-martin');
    expect(
      find.descendant(
        of: first,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == aston.logo,
        ),
      ),
      findsOneWidget,
    );

    // The same control returns to the large doors.
    await tester.tap(find.byKey(const Key('collection-view-toggle')));
    await tester.pump();
    final door = tester.getRect(find.byKey(const Key('door-Aston Martin')));
    expect(door.width, closeTo(viewportWidth - Gap.l * 2, 0.01));
    expect(door.height, 180);
    expect(find.text('Aston Martin'), findsOneWidget);
  });

  testWidgets('one search bar opens the index when tapped', (tester) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // The field and its magnifier are one control, not a field plus a button.
    final searchBar = find.byKey(const Key('index-open'));
    expect(searchBar, findsOneWidget);
    final magnifier = tester.widget<RIcon>(
      find.descendant(of: searchBar, matching: find.byType(RIcon)),
    );
    expect(magnifier.type, RIconType.search);

    await tester.tap(searchBar);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byKey(const Key('index-room')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('index-search'))).autofocus,
      isTrue,
    );
  });

  testWidgets('the index mirrors the vestibule order with one private label', (
    tester,
  ) async {
    final auth = AuthService.inMemory(privateAccess: true);
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('index-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final aston = find.byKey(const Key('index-marque-aston-martin'));
    expect(aston, findsOneWidget);
    expect(
      find.descendant(of: aston, matching: find.text('Aston Martin')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: aston,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  marques
                      .firstWhere((marque) => marque.slug == 'aston-martin')
                      .logo,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('SUPERCARS'), findsNothing);
    expect(find.text('HYPERCARS'), findsNothing);

    await tester.dragUntilVisible(
      find.text('PRIVATE'),
      find.byKey(const Key('index-list')),
      const Offset(0, -240),
    );
    expect(find.text('PRIVATE'), findsOneWidget);
    await tester.dragUntilVisible(
      find.byKey(const Key('index-marque-zenvo')),
      find.byKey(const Key('index-list')),
      const Offset(0, -240),
    );
    expect(find.byKey(const Key('index-marque-zenvo')), findsOneWidget);
  });

  testWidgets('the index keeps the private landing out of a public search', (
    tester,
  ) async {
    final auth = AuthService.inMemory();
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('index-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byKey(const Key('index-marque-zenvo')), findsNothing);
    expect(find.textContaining('Boutique'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Zenvo');
    await tester.pump();
    expect(find.byKey(const Key('index-marque-zenvo')), findsNothing);
    expect(
      find.text('Nothing on these walls matches that search.'),
      findsOneWidget,
    );
  });

  testWidgets('a crest-only marque waits without borrowing a photograph', (
    tester,
  ) async {
    final czinger = marques.firstWhere((marque) => marque.slug == 'czinger');
    expect(czinger.hasWorks, isFalse);

    await tester.pumpWidget(MaterialApp(home: MarqueScreen(marque: czinger)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('room-czinger')), findsOneWidget);
    expect(marqueAsset(tester, 'czinger-logo-2019.png'), isTrue);
    expect(find.text(czinger.line), findsOneWidget);
    expect(find.byKey(const Key('viewing-room')), findsNothing);
    expect(find.text('Price'), findsNothing);
  });

  testWidgets('an invited account opens the private boutique', (tester) async {
    final auth = AuthService.inMemory(privateAccess: true);
    await tester.pumpWidget(
      AppScope(
        state: AppState(auth),
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.dragUntilVisible(
      find.byKey(const Key('boutique-section')),
      find.byKey(const Key('vestibule')),
      const Offset(0, -240),
    );
    expect(find.byKey(const Key('boutique-section')), findsOneWidget);
    expect(find.text('PRIVATE'), findsOneWidget);
    expect(find.text('THE PRIVATE COLLECTION'), findsNothing);
    expect(find.text('BOUTIQUE'), findsNothing);
    expect(find.text('VIP ENTRANCE'), findsNothing);

    await enterDoor(tester, 'Zenvo');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('room-zenvo')), findsOneWidget);
    expect(find.text('Zenvo'), findsOneWidget);
    expect(find.text('Locked'), findsNothing);
  });

  testWidgets('crests keep their own palette instead of turning ivory', (
    tester,
  ) async {
    const names = [
      'Aston Martin',
      'Gordon Murray Automotive',
      'Apollo Automobil',
      'Czinger',
      'De Tomaso',
      'Hennessey',
      'Zenvo',
    ];
    for (final name in names) {
      final marque = marques.firstWhere((marque) => marque.name == name);
      expect(marque.preserveLogoColor, isTrue, reason: name);

      await tester.pumpWidget(MaterialApp(home: MarqueScreen(marque: marque)));
      await tester.pump();

      final logo = tester.widget<Image>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == marque.logo,
        ),
      );
      expect(logo.color, isNull, reason: name);
      expect(logo.colorBlendMode, isNull, reason: name);
    }
  });

  test('every marque records its home country', () {
    expect(marques, hasLength(17));
    for (final marque in marques) {
      expect(marque.country, isNotEmpty, reason: marque.name);
    }

    final bySlug = {for (final marque in marques) marque.slug: marque.country};
    expect(bySlug['ferrari'], 'Italy');
    expect(bySlug['porsche'], 'Germany');
    expect(bySlug['mclaren'], 'United Kingdom');
    expect(bySlug['bugatti'], 'France');
    expect(bySlug['koenigsegg'], 'Sweden');
    expect(bySlug['rimac'], 'Croatia');
    expect(bySlug['czinger'], 'United States');
    expect(bySlug['zenvo'], 'Denmark');
  });

  testWidgets('splash wordmark stays inside a narrow viewport', (tester) async {
    const width = 240.0;
    await tester.binding.setSurfaceSize(const Size(width, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(RavenoApp());
    await tester.pump(splashDuration * 0.7);

    final wordmark = tester.getRect(find.text('RAVENO'));
    expect(wordmark.left, greaterThanOrEqualTo(0));
    expect(wordmark.right, lessThanOrEqualTo(width));
  });

  testWidgets('home closes on an editorial desk, not a pitch', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    // Continuous motion is intentional; advance it rather than settling it.
    await tester.pump(const Duration(milliseconds: 1600));

    expect(find.text('R'), findsOneWidget);
    expect(find.text('RAVENO'), findsNothing);
    expect(find.text('View the collection'), findsNothing);

    final view = tester.view.physicalSize;
    final deviceRatio = view.width / view.height;
    final hero = tester.getRect(find.byKey(const Key('hero-frame')));
    expect(hero.width / hero.height, closeTo(deviceRatio, 0.01));
    expect(hero.contains(tester.getCenter(find.text('R'))), isTrue);

    bool hasAsset(String asset) => find
        .byWidgetPredicate((widget) {
          if (widget is! Image || widget.image is! AssetImage) return false;
          return (widget.image as AssetImage).assetName == asset;
        })
        .evaluate()
        .isNotEmpty;

    expect(hasAsset('assets/images/hero_poster.png'), isTrue);

    await tester.scrollUntilVisible(
      find.byKey(const Key('collection-frame')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('COLLECTION'), findsNothing);
    expect(find.text('COLLECTOR'), findsNothing);
    final collection = tester.getRect(
      find.byKey(const Key('collection-frame')),
    );
    expect(collection.width / collection.height, closeTo(deviceRatio, 0.01));
    expect(
      hasAsset('assets/logos/SuperCar/Porsche/porsche-logo-2014-full.png'),
      isTrue,
    );

    // Coloured crests keep their supplied palette; only black wordmarks are
    // tinted ivory. The field must also breathe without a swipe.
    Image marqueLogo(String asset) {
      final finder = find.byWidgetPredicate((widget) {
        if (widget is! Image || widget.image is! AssetImage) return false;
        return (widget.image as AssetImage).assetName == asset;
      });
      return tester.widget<Image>(finder);
    }

    expect(
      marqueLogo('assets/logos/SuperCar/Porsche/porsche-logo-2014-full.png')
          .color,
      isNull,
    );

    final field = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is FluidFieldPainter,
    );
    final painter =
        tester.widget<CustomPaint>(field).painter as FluidFieldPainter;
    expect(painter.time, greaterThan(0.5));

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(
      hasAsset('assets/logos/SuperCar/Ferrari/ferrari-logo-2002-wordmark.png'),
      isTrue,
    );
    expect(
      marqueLogo('assets/logos/SuperCar/Ferrari/ferrari-logo-2002-wordmark.png')
          .color,
      const Color(0xFFF1EDE4),
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('home-desk')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Home closes on a photograph-led editorial desk: one lead and three
    // briefs, with no numbered slots and no placeholder copy.
    expect(find.byKey(const Key('home-desk')), findsOneWidget);
    expect(find.text('The Raveno Desk'), findsOneWidget);
    expect(find.text('ARRIVALS'), findsNothing);
    expect(find.text('FORTHCOMING'), findsNothing);
    expect(find.text('MARKET NOTES'), findsNothing);
    expect(find.text('JOURNAL'), findsNothing);
    expect(find.text('Autocar'), findsNothing);
    expect(find.textContaining('Autocar'), findsNothing);
    expect(find.text('McLaren'), findsOneWidget);
    expect(find.text('Jaguar'), findsOneWidget);
    expect(find.text('Porsche'), findsOneWidget);
    expect(find.text('Ferrari'), findsOneWidget);
    expect(find.byKey(const Key('desk-lead')), findsOneWidget);
    expect(find.byKey(const Key('desk-brief-0')), findsOneWidget);
    expect(find.byKey(const Key('desk-brief-1')), findsOneWidget);
    expect(find.byKey(const Key('desk-brief-2')), findsOneWidget);
    expect(find.text('A lighter hybrid successor takes shape'), findsOneWidget);
    expect(
      find.text('The Type 02 points to an electric grand tourer'),
      findsOneWidget,
    );
    expect(find.text('2 December 2026'), findsWidgets);
    expect(find.text('01'), findsNothing);
    expect(find.text('02'), findsNothing);
    expect(find.text('03'), findsNothing);
    expect(find.textContaining('first dispatch'), findsNothing);
    expect(hasAsset('assets/collections/mclaren.jpg'), isTrue);

    // No invented story, model, price or market figure fills the page.
    expect(find.text('The automobiles'), findsNothing);
    expect(find.text('THE LEDGER'), findsNothing);
    expect(find.text('12Cilindri'), findsNothing);
    expect(find.text('GT Silver Metallic'), findsNothing);
    expect(find.text('A private automotive society.'), findsNothing);
    expect(find.text('Request Private Viewing'), findsNothing);
    expect(find.text('SUPERCAR'), findsNothing);
    expect(find.text('By request'), findsNothing);
  });

  testWidgets('home frames fit the visible viewport below the navigation', (
    tester,
  ) async {
    const navHeight = 64.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const SafeArea(bottom: false, child: HomeScreen()),
          bottomNavigationBar: const SizedBox(height: navHeight),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1600));

    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final bodyHeight = size.height - navHeight;
    final hero = tester.getRect(find.byKey(const Key('hero-frame')));

    // The film ends exactly at the navigation, so the monogram stays above
    // the fold.
    expect(hero.height, closeTo(bodyHeight, 1));
    expect(hero.bottom, lessThanOrEqualTo(bodyHeight + 1));
    final markBefore = tester.getRect(find.text('R'));
    expect(hero.contains(tester.getCenter(find.text('R'))), isTrue);

    // One viewport later the collection starts on the exact same pixel —
    // no empty runway, no dark seam between chapters.
    await tester.scrollUntilVisible(
      find.byKey(const Key('collection-frame')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    final collection = tester.getRect(
      find.byKey(const Key('collection-frame')),
    );
    expect(collection.top, closeTo(0, 1));

    // The mark has no parallax and no fade: it belongs to the film frame and
    // only comes back when that frame is back in view.
    expect(find.text('R'), findsNothing);

    // Scrolling back returns it to the exact starting pixel.
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump(const Duration(milliseconds: 300));
    final markBack = tester.getRect(find.text('R'));
    expect(markBack.top, closeTo(markBefore.top, 0.5));
    expect(markBack.left, closeTo(markBefore.left, 0.5));
  });

  testWidgets('reservation distinguishes a hold from a purchase deposit', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildRavenoTheme(),
        home: const ReserveScreen(vehicle: porsche),
      ),
    );

    expect(find.text('Hold while you decide'), findsOneWidget);
    expect(find.text('30% of the agreed vehicle price'), findsOneWidget);
    expect(find.textContaining('held for 15 days'), findsOneWidget);
    expect(find.text('Confirm your purchase'), findsOneWidget);
    expect(find.text('50–70% of the agreed vehicle price'), findsOneWidget);
    expect(
      find.textContaining('decided to proceed with a purchase'),
      findsOneWidget,
    );
  });

  testWidgets('appointment choice leads to the selected hold payment step', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildRavenoTheme(),
        home: const ReserveScreen(vehicle: porsche),
      ),
    );

    await tester.tap(find.text('Choose a Viewing Time'));
    await tester.pumpAndSettle();

    expect(find.text('PRIVATE VIEWING'), findsOneWidget);
    expect(find.text('DEPOSIT STEP COMPLETE · EXAMPLE'), findsNothing);
    expect(
      find.text(
        'Showroom details will be shared after your viewing is confirmed.',
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byType(TextField),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(find.byType(TextField), 'client@example.com');
    await tester.tap(find.text('Continue to Deposit Options'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Hold while I decide'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('How would you like to proceed?'), findsOneWidget);
    expect(find.text('30% of the agreed vehicle price'), findsOneWidget);
    await tester.tap(find.text('Hold while I decide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to Payment'));
    await tester.pumpAndSettle();

    expect(find.text('VEHICLE HOLD'), findsOneWidget);
    expect(find.text('30% of the agreed vehicle price'), findsOneWidget);
    expect(find.textContaining('15-day vehicle hold'), findsOneWidget);
    expect(find.text('Wed 2 December 2026 · 10:00'), findsOneWidget);
    expect(find.text('Continue to Secure Payment'), findsOneWidget);
    expect(find.textContaining('payment is not available yet'), findsOneWidget);
  });

  testWidgets('purchase deposit option keeps its separate terms', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildRavenoTheme(),
        home: const DepositChoiceScreen(
          vehicle: porsche,
          requestedDate: 'Wed 2 December 2026',
          requestedTime: '10:00',
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('I have decided to buy'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('I have decided to buy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to Payment'));
    await tester.pumpAndSettle();

    expect(find.text('PURCHASE DEPOSIT'), findsOneWidget);
    expect(find.text('50–70% of the agreed vehicle price'), findsOneWidget);
    expect(find.textContaining('exact percentage is defined'), findsOneWidget);
    expect(find.text('VEHICLE HOLD'), findsNothing);
  });
}
