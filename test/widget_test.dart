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
    expect(find.text('R'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-Collection')));
    await tester.pump(const Duration(milliseconds: 120));

    // Halfway through, the new room is rising over the old one; both are
    // still on screen, so the page is pulled up rather than swapped.
    expect(find.byKey(const Key('vestibule')), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    expect(find.text('Collection'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('vestibule')), findsOneWidget);
    expect(find.text('R'), findsNothing);
    expect(find.text('Home'), findsNothing);

    // The first landing is visible; the rest of the house is reached by
    // scrolling. None of the inventory furniture is on the walls.
    expect(find.text('SUPERCARS'), findsOneWidget);
    expect(find.byKey(const Key('door-Ferrari')), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('door-Ferrari')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Ferrari is hung on its own grammar, with only the object and its year.
    expect(find.byKey(const Key('room-ferrari')), findsOneWidget);
    expect(
      find.text('Maranello builds its road cars from the racetrack outward.'),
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

  testWidgets('the vestibule hangs three tiers of seventeen doors', (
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

    for (final marque in marques) {
      await tester.dragUntilVisible(
        find.byKey(Key('door-${marque.name}')),
        find.byKey(const Key('vestibule')),
        const Offset(0, -240),
      );
      expect(find.byKey(Key('door-${marque.name}')), findsOneWidget);
      if (marque.name == marquesIn(marque.tier).first.name) {
        final heading = find.text(marque.tierLabel);
        if (heading.evaluate().isEmpty) {
          await tester.dragUntilVisible(
            heading,
            find.byKey(const Key('vestibule')),
            const Offset(0, 240),
          );
        }
        expect(heading, findsOneWidget);
      }
    }
    expect(marques, hasLength(17));
    expect(marquesIn(MarqueTier.supercar), hasLength(6));
    expect(marquesIn(MarqueTier.hypercar), hasLength(5));
    expect(marquesIn(MarqueTier.boutique), hasLength(6));
  });

  testWidgets('a crest-only marque waits without borrowing a photograph', (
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

    await enterDoor(tester, 'McLaren');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('room-mclaren')), findsOneWidget);
    expect(marqueAsset(tester, 'mclaren-logo-2018.png'), isTrue);
    expect(
      find.text('The archive for this marque is in preparation.'),
      findsOneWidget,
    );
    expect(find.text('12Cilindri'), findsNothing);
    expect(find.byKey(const Key('viewing-room')), findsNothing);
    expect(find.text('Price'), findsNothing);
  });

  testWidgets('the boutique doors open here; access is a backend decision', (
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

  testWidgets('home reads as an automobile gallery, not a pitch', (
    tester,
  ) async {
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
      find.byKey(const Key('gallery-threshold')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('gallery-threshold')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('12Cilindri'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    // A gallery, not a market: no heading, no marque, no colour, no CTA.
    expect(find.text('The automobiles'), findsNothing);
    expect(find.text('THE LEDGER'), findsNothing);
    expect(find.text('12Cilindri'), findsOneWidget);
    expect(find.text('296 GTS'), findsOneWidget);
    expect(find.text('Daytona SP3'), findsOneWidget);
    expect(find.text('SF90 Stradale'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('2022'), findsNWidgets(2));
    expect(find.text('2019'), findsOneWidget);

    // The four exact stills from the owner's Ferrari archive are the only
    // images on the wall; no inventory data is invented for this prototype.
    expect(
      hasAsset(
        'assets/cars/Ferrari/Ferrari 12cilindri/imgs/ferrari-12cilindri-interior-cockpit-desk.png',
      ),
      isTrue,
    );
    expect(
      hasAsset(
        'assets/cars/Ferrari/Ferrari 296 GTS/imgs/ferrari-296-gts-intro-mob.jpeg',
      ),
      isTrue,
    );
    expect(
      hasAsset(
        'assets/cars/Ferrari/Ferrari Daytona SP3/imgs/ferrari-daytona-sp3-design-focus-1.jpeg',
      ),
      isTrue,
    );
    expect(
      hasAsset(
        'assets/cars/Ferrari/Ferrari SF90 Stradale/imgs/5ceb99a880b248729778dd84-m-01-intro.jpeg',
      ),
      isTrue,
    );

    // Wall-card type: neutral sans, 15/12, regular weight, no italic curves,
    // no retail tracking. The register hands over through a dark threshold.
    final model = tester.widget<Text>(find.text('12Cilindri'));
    expect(model.style?.fontFamily, 'Inter');
    expect(model.style?.fontSize, 15);
    expect(model.style?.fontWeight, FontWeight.w500);
    expect(model.style?.fontStyle, isNot(FontStyle.italic));
    final year = tester.widget<Text>(find.text('2024'));
    expect(year.style?.fontFamily, 'Inter');
    expect(year.style?.fontSize, 12);
    expect(year.style?.letterSpacing, isNull);

    // Twelve pixels of wall between works. The label coordinate is identical
    // on every wall, while each photograph is hung differently.
    for (final index in [1, 3, 5]) {
      final gap = tester.widget<SizedBox>(
        find.byKey(Key('exhibit-gap-$index')),
      );
      expect(gap.height, Gap.m);
    }

    const names = ['12Cilindri', '296 GTS', 'Daytona SP3', 'SF90 Stradale'];
    final hangings = <Size>[];
    for (final name in names) {
      final frame = find.ancestor(
        of: find.byKey(Key('exhibit-label-$name')),
        matching: find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 520,
        ),
      );
      expect(frame, findsOneWidget);
      final wall = tester.getRect(frame);
      final label = tester.getRect(find.byKey(Key('exhibit-label-$name')));
      expect(label.right, closeTo(wall.right - Gap.gutter, 0.5));
      expect(wall.bottom - label.bottom, closeTo(Gap.xxl, 0.5));
      hangings.add(tester.getRect(find.byKey(Key('exhibit-image-$name'))).size);
    }
    expect(hangings.toSet().length, 4);

    expect(find.text('GT Silver Metallic'), findsNothing);
    expect(find.text('Porsche'), findsNothing);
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
