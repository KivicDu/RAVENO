# Architecture

The client is deliberately small. There is no router package, no state package
and no code generation. Read this before adding one.

## Startup

```text
main.dart
  └─ RavenoApp
      └─ app_entry.dart
          ├─ SplashScreen        while auth is read
          ├─ OnboardingScreen    first launch
          ├─ LoginScreen         no session
          └─ Shell               signed in
```

`AuthService` is the only persistence boundary. `AuthService.inMemory()` is
used by tests; the real instance reads `shared_preferences`. When the backend
arrives, `AuthService.signIn` becomes an HTTP call and no screen changes.

## Shell and navigation

`lib/screens/shell.dart`

- `Tabs` holds the five tab indexes: Home `0`, Collection `1`, Saved `2`,
  Concierge `3`, Profile `4`.
- `_TabStage` keeps every tab alive and animates only the incoming page. The
  page rises from the x-position of the selected tab over 460 ms. The outgoing
  page stays still underneath, so the motion reads as a page being pulled up,
  not a cross-fade.
- `RavenoNavBar` is a full-width strip on the shared ground. Labels reveal only
  after a tap; the Collection icon rotates through marque marks.
- Pushed screens (rooms, viewing room, forms) cover the shell and hide the nav.

Two ways to navigate:

| Intent | Use |
|---|---|
| Switch a bottom tab | `AppScope.read(context).selectTab(...)` |
| Return to a tab from a pushed screen | `goToTab(context, Tabs.x)` |
| Open a detail / form / room | `openScreen(context, page)` |
| Open a room with the shared-ground fade | `openRoom(context, page)` in `wing.dart` |

`openScreen` uses the standard Material route. `openRoom` uses a 320 ms fade so
one gallery dissolves into the next; it is intentionally not a slide.

## Screens

| File | Surface | Notes |
|---|---|---|
| `home.dart` | Home film and gallery | Video loops, four stills, gallery threshold |
| `collection.dart` | Vestibule | Three tier headings, seventeen doors and the Index glyph |
| `wing.dart` | Four grammars and the viewing room | One file because the rooms share labels and motion |
| `index_room.dart` | Search | Searches all `marques` and their works |
| `saved.dart` | Shortlist | Uses legacy `Vehicle` inventory |
| `concierge.dart`, `profile.dart`, `society.dart` | Editorial surfaces | Static |
| `forms.dart` | Viewing / enquiry / sourcing | Validates locally; no submit |
| `reservation.dart`, `experience_3d.dart`, `collector.dart` | Reservation and configuration prototypes | Sample data |
| `vehicle_detail.dart` | Legacy vehicle detail | Uses `vehicle.dart` |
| `login.dart`, `onboarding.dart`, `splash.dart` | Entry | Login is mocked |

## Data

There are two inventories, on purpose:

1. **`lib/data/exhibition.dart` — the new collection.**
   `Marque` (name, slug, tier, emblem, optional door image, curatorial line,
   `RoomGrammar`, works) and `Work` (model, year, image). `const marques` holds
   all seventeen marques: six Supercars, five Hypercars and six Boutique.
   This is what Collection, the rooms, the viewing room and Index use.

2. **`lib/data/vehicle.dart` — the legacy stock.**
   `Vehicle` (id, colour, mileage, transmission, gallery, categories) and
   `const vehicles` (Porsche 911 GT3 Touring, Ferrari 550 Maranello). Home,
   Saved, reservation and the collector screen still use it.

Do not merge them by force. The backend contract models rooms and works; Saved
must migrate to work ids before `vehicle.dart` can retire. `AppState.Filters` is
kept for the legacy inventory and is no longer used by the Collection UI.

## State

`lib/state/app_state.dart`

- `AppState` is a `ChangeNotifier` exposed through `AppScope`, an
  `InheritedNotifier`.
- It owns: the selected tab, the in-memory saved set, the configurator choices
  and the legacy filters.
- `AppScope.of(context)` subscribes to rebuilds. `AppScope.read(context)` is for
  callbacks and does not subscribe.
- Nothing except the auth token and the onboarding flag is persisted. Every
  other value resets on a cold start.

## Theme and shared widgets

- `lib/theme/raveno_theme.dart`: `RavenoColors`, `Gap`, `RavenoText`,
  `buildRavenoTheme()`.
- `lib/widgets/common.dart`: `openScreen`, `Gutter`, `Photo`, `ScreenTitle`,
  buttons, rows, `DetailScaffold`.
- `lib/widgets/icons.dart`: `RIcon` and `RIconType`. One hairline icon set, no
  Material icons in the shell.
- `lib/widgets/fluid_field.dart`: the entry animation field.

Colour tokens are the source of truth. Do not introduce a second black, a
second ivory or a marketplace accent in a screen file.

## Motion

| Transition | Duration | Curve |
|---|---|---|
| Tab page rise | 460 ms | `easeOutCubic` |
| Vestibule → room | 320 ms fade | route default |
| Room → viewing room | 320 ms fade | route default |
| Ferrari work reveal | 340 ms wipe from left | `easeOutCubic` |
| Lamborghini work reveal | 380 ms diagonal from right | `easeOutCubic` |
| Porsche work reveal | 520 ms fade | `easeInOutSine` |
| Crest room | No reveal | The crest is already hanging |

Reveals use one-shot `TweenAnimationBuilder`, never a repeating controller.
A screen with a continuous animation cannot be driven by `pumpAndSettle`; tests
advance a fixed duration with `pump`.

## Testing

- `test/entry_flow_test.dart`: splash → onboarding → login → shell, sign-out.
- `test/widget_test.dart`: wordmark, gallery, tab rise, vestibule, rooms,
  viewing room, Index.

Conventions:

- Home runs video and a fluid field. Use `pump(const Duration(...))`, not
  `pumpAndSettle`.
- After `tester.tap`, pump one frame before the transition duration, otherwise
  the route has not been inserted yet.
- Rooms expose `Key('room-<slug>')` for all seventeen marques; works expose
  `Key('work-<Marque>-<index>')`. Vestibule doors expose
  `Key('door-<marque name>')`.
- Asset names are asserted by suffix through the `marqueAsset` helper.

## Extension points

When the backend is ready, keep the UI still:

1. Add `lib/data/api_client.dart` with the base URL from
   `String.fromEnvironment('API_BASE_URL')`.
2. Replace `const marques` with a repository that returns the same
   `Marque`/`Work` shape. The rooms do not change. Boutique gating stays in the
   API.
3. Replace `AuthService` internals with the session endpoints.
4. Add a `SavedRepository` and migrate Saved from `Vehicle.id` to `Work.id`.
5. Submit `EnquiryFormScreen` to `POST /v1/enquiries`.

## Known debt

- `vehicle.dart` and `exhibition.dart` describe overlapping ideas.
- Saved is in-memory and vehicle-based.
- `Filters` is unused by the new Collection.
- Login accepts any valid-looking email and an 8-character password.
- No image caching, pagination, offline state or retry policy.
- `components/` and `.originkit/` are local design references, not app code.
