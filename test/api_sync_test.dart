import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raveno/api/api_client.dart';
import 'package:raveno/auth/auth_service.dart';
import 'package:raveno/data/collection_repository.dart';
import 'package:raveno/data/exhibition.dart';
import 'package:raveno/screens/forms.dart';
import 'package:raveno/screens/wing.dart';
import 'package:raveno/state/app_state.dart';

const _base = 'http://api.test/v1';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _session({bool privateAccess = false}) => {
  'accessToken': 'access-1',
  'refreshToken': 'refresh-1',
  'expiresIn': 900,
  'collector': {
    'id': 'col_1',
    'displayName': 'Alex Morgan',
    'email': 'alex@example.com',
    'privateAccess': privateAccess,
    'createdAt': '2026-12-01T09:30:00Z',
  },
};

const _ferrariWing = <String, Object?>{
  'slug': 'ferrari',
  'name': 'Ferrari',
  'country': 'Italy',
  'tier': 'supercar',
  'logoUrl': 'http://api.test/assets/logos/ferrari.png',
  'logoHasColour': true,
  'doorImageUrl': 'http://api.test/assets/collections/ferrari-door.jpg',
  'line': 'The best Ferrari ever made is the next one.',
  'grammar': 'grid',
  'accent': '#3A1114',
  'workCount': 1,
};

const _ferrariWork = <String, Object?>{
  'id': 'wrk_ferrari-12cilindri',
  'slug': 'ferrari-12cilindri',
  'wingSlug': 'ferrari',
  'model': '12Cilindri',
  'year': 2024,
  'imageUrl': 'http://api.test/assets/collections/cars/ferrari-12cilindri-1.jpg',
  'imageWidth': 1600,
  'imageHeight': 900,
  'plateUrl': 'http://api.test/assets/collections/cars/ferrari-12cilindri-2.jpg',
  'plateWidth': 1600,
  'plateHeight': 1067,
  'note': null,
  'alt': 'Ferrari 12Cilindri',
  'position': 1,
};

void main() {
  group('reading the API into rooms', () {
    test('a wing and its works keep every field the rooms draw', () {
      final marque = marqueFromJson(_ferrariWing, [_ferrariWork]);

      expect(marque.name, 'Ferrari');
      expect(marque.country, 'Italy');
      expect(marque.tier, MarqueTier.supercar);
      expect(marque.grammar, RoomGrammar.grid);
      expect(marque.preserveLogoColor, isTrue);
      expect(marque.accent, 0xFF3A1114);
      expect(marque.logo, startsWith('http://'));

      final work = marque.works.single;
      expect(work.id, 'wrk_ferrari-12cilindri');
      expect(work.key, 'wrk_ferrari-12cilindri');
      expect(work.slug, 'ferrari-12cilindri');
      expect(work.year, '2024');
      expect(work.cover, endsWith('ferrari-12cilindri-1.jpg'));
      expect(work.plate, endsWith('ferrari-12cilindri-2.jpg'));
      expect(work.note, isNull);
    });

    test('unknown values fall back quietly', () {
      final marque = marqueFromJson({
        ..._ferrariWing,
        'grammar': 'cathedral',
        'accent': null,
        'tier': 'mystery',
      }, const []);

      expect(marque.grammar, RoomGrammar.salon);
      expect(marque.accent, houseAccent);
      // An unknown tier is kept private rather than shown openly.
      expect(marque.tier, MarqueTier.boutique);
    });

    test('bundled works are keyed by their slug', () {
      final work = marques.first.works.first;
      expect(work.id, isNull);
      expect(work.key, work.slug);
      expect(work.cover, startsWith('assets/'));
    });

    test('every marque hairline is opaque', () {
      for (final marque in marques) {
        expect(marque.accent >> 24, isNonZero, reason: marque.name);
      }
    });

    test('the repository groups works by wing in wall order', () async {
      final api = ApiClient(
        _base,
        httpClient: MockClient((request) async {
          return switch (request.url.path) {
            '/v1/wings' => _json({
              'items': [_ferrariWing],
            }),
            '/v1/works' => _json({
              'items': [
                {..._ferrariWork, 'id': 'wrk_b', 'slug': 'b', 'position': 2},
                {..._ferrariWork, 'id': 'wrk_a', 'slug': 'a', 'position': 1},
              ],
              'nextCursor': null,
            }),
            _ => _json({}, 404),
          };
        }),
      );

      final collection = await CollectionRepository(api).load();
      expect(collection.single.works.map((work) => work.slug), ['a', 'b']);
    });
  });

  group('session', () {
    test('signing in stores the tokens and the server access', () async {
      final requests = <http.Request>[];
      final api = ApiClient(
        _base,
        httpClient: MockClient((request) async {
          requests.add(request);
          return _json(_session(privateAccess: true));
        }),
      );
      final auth = AuthService.inMemory(api: api);

      await auth.signIn('alex@example.com', 'raveno2026');

      expect(auth.isSignedIn, isTrue);
      expect(auth.hasPrivateAccess, isTrue);
      expect(api.accessToken, 'access-1');
      expect(requests.single.url.path, '/v1/auth/session');
      expect(jsonDecode(requests.single.body), {
        'email': 'alex@example.com',
        'password': 'raveno2026',
      });
    });

    test('a refused password reads as unrecognised details', () async {
      final auth = AuthService.inMemory(
        api: ApiClient(
          _base,
          httpClient: MockClient(
            (request) async => _json({
              'error': {
                'code': 'unauthorized',
                'message': 'Those details were not recognised.',
              },
            }, 401),
          ),
        ),
      );

      expect(
        () => auth.signIn('alex@example.com', 'wrongpass'),
        throwsArgumentError,
      );
    });

    test('an unreachable server reads as a sentence, not a crash', () async {
      final auth = AuthService.inMemory(
        api: ApiClient(
          _base,
          httpClient: MockClient(
            (request) async => throw http.ClientException('offline'),
          ),
        ),
      );

      expect(
        () => auth.signIn('alex@example.com', 'raveno2026'),
        throwsA(isA<SignInFailure>()),
      );
    });

    test('a 401 refreshes once and retries the request', () async {
      var calls = 0;
      final api = ApiClient(
        _base,
        httpClient: MockClient((request) async {
          calls += 1;
          if (request.url.path == '/v1/auth/refresh') {
            return _json({..._session(), 'accessToken': 'access-2'});
          }
          if (request.headers['Authorization'] == 'Bearer access-2') {
            return _json({'items': <Object>[]});
          }
          return _json({
            'error': {'code': 'unauthorized', 'message': ''},
          }, 401);
        }),
      )
        ..accessToken = 'access-1'
        ..refreshToken = 'refresh-1';

      final body = await api.get('/saved');
      expect(body, {'items': <Object>[]});
      expect(api.accessToken, 'access-2');
      expect(calls, 3);
    });

    test('sign out forgets the last account', () async {
      final auth = AuthService.inMemory(privateAccess: true);
      await auth.signIn('alex@example.com', 'raveno2026');
      final state = AppState(auth)..selectTab(4);
      final work = marques.first.works.first;
      await state.toggleWorkSaved(work);
      expect(state.privateAccess, isTrue);
      expect(state.isWorkSaved(work), isTrue);

      await state.signOut();

      expect(auth.isSignedIn, isFalse);
      expect(state.privateAccess, isFalse);
      expect(state.tab, 0);
      expect(state.isWorkSaved(work), isFalse);
      expect(state.collection.any((m) => m.tier == MarqueTier.boutique), false);
    });
  });

  group('saved works', () {
    test('newest first, and only what the account can see', () async {
      final state = AppState(AuthService.inMemory());
      final ferrari = marques.firstWhere((marque) => marque.slug == 'ferrari');
      final porsche = marques.firstWhere((marque) => marque.slug == 'porsche');

      await state.toggleWorkSaved(ferrari.works[1]);
      await state.toggleWorkSaved(porsche.works[0]);

      expect(state.savedWorks.map((entry) => entry.work.slug), [
        porsche.works[0].slug,
        ferrari.works[1].slug,
      ]);
      expect(state.savedWorks.last.index, 1);

      await state.toggleWorkSaved(porsche.works[0]);
      expect(state.savedWorks.map((entry) => entry.work.slug), [
        ferrari.works[1].slug,
      ]);
    });

    test('a refused save is put back', () async {
      final auth = AuthService.inMemory(
        api: ApiClient(
          _base,
          httpClient: MockClient(
            (request) async => throw http.ClientException('offline'),
          ),
        ),
      );
      final state = AppState(auth);
      final work = workFromJson(_ferrariWork);

      await state.toggleWorkSaved(work);

      expect(state.isWorkSaved(work), isFalse);
      expect(state.savedFailed, isTrue);
    });

    testWidgets('the detail page saves the automobile', (tester) async {
      final state = AppState(AuthService.inMemory());
      final ferrari = marques.firstWhere((marque) => marque.slug == 'ferrari');
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(home: ViewingRoom(marque: ferrari)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      final save = find.byKey(Key('save-${ferrari.works.first.slug}'));
      await tester.scrollUntilVisible(
        save,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Save'), findsOneWidget);
      await tester.tap(save);
      await tester.pump();

      expect(state.isWorkSaved(ferrari.works.first), isTrue);
      expect(find.text('Saved'), findsOneWidget);
    });
  });

  group('enquiry forms send what their fields hold', () {
    Future<http.Request> send(
      WidgetTester tester, {
      required FormKind kind,
      required List<String> values,
      required String action,
      String? workId,
    }) async {
      await tester.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late http.Request sent;
      final auth = AuthService.inMemory(
        api: ApiClient(
          _base,
          httpClient: MockClient((request) async {
            sent = request;
            return _json({
              'id': 'enq_1',
              'status': 'received',
              'createdAt': '2026-12-01T09:30:00Z',
            }, 201);
          }),
        ),
      );
      await tester.pumpWidget(
        AppScope(
          state: AppState(auth),
          child: MaterialApp(
            home: EnquiryFormScreen(
              kind: kind,
              subject: values.first,
              workId: workId,
            ),
          ),
        ),
      );

      final fields = find.byType(TextFormField);
      for (var i = 1; i < values.length; i++) {
        await tester.enterText(fields.at(i), values[i]);
      }
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();

      expect(find.text('Request received'), findsOneWidget);
      expect(find.textContaining('No request has been sent'), findsNothing);
      return sent;
    }

    testWidgets('a viewing sends its timing, not a message', (tester) async {
      final request = await send(
        tester,
        kind: FormKind.viewing,
        values: [
          'Ferrari 12Cilindri',
          'Alex Morgan',
          'alex@example.com',
          'Weekday afternoons',
        ],
        action: 'Request Private Viewing',
        workId: 'wrk_ferrari-12cilindri',
      );

      expect(request.url.path, '/v1/enquiries');
      expect(request.headers['Idempotency-Key'], hasLength(32));
      expect(jsonDecode(request.body), {
        'kind': 'private_viewing',
        'subject': 'Ferrari 12Cilindri',
        'name': 'Alex Morgan',
        'email': 'alex@example.com',
        'workId': 'wrk_ferrari-12cilindri',
        'preferredTiming': 'Weekday afternoons',
      });
    });

    testWidgets('sourcing sends its preferences as the message', (
      tester,
    ) async {
      final request = await send(
        tester,
        kind: FormKind.sourcing,
        values: [
          'Porsche 911',
          'Manual, silver',
          'Alex Morgan',
          'alex@example.com',
        ],
        action: 'Request Bespoke Sourcing',
      );

      expect(jsonDecode(request.body), {
        'kind': 'bespoke_sourcing',
        'subject': 'Porsche 911',
        'name': 'Alex Morgan',
        'email': 'alex@example.com',
        'message': 'Manual, silver',
      });
    });
  });
}
