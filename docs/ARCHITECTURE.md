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
`AuthService` also mirrors the server-owned `privateAccess` flag; the prototype
toggle in Profile writes it so the invited Boutique state can be reviewed
without pretending the client grants access. Public accounts see no Boutique at
all.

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
| `home.dart` | Home film, marque register and news desk | Video loops, four stills, then `NewsDesk` |
| `collection.dart` | Vestibule | Open collection A–Z, framed Boutique landing, large-door/grid switch and search launcher |
| `wing.dart` | Five grammars and the detail room | One file because the rooms share labels and motion |
| `index_room.dart` | Search | Searches the marques the account may see; hides Boutique until access is granted |
| `saved.dart` | Shortlist | Uses legacy `Vehicle` inventory |
| `concierge.dart`, `profile.dart`, `society.dart` | Editorial surfaces | Static |
| `forms.dart` | Viewing / enquiry / sourcing | Validates locally; no submit |
| `reservation.dart`, `experience_3d.dart`, `collector.dart` | Reservation and configuration prototypes | Sample data |
| `vehicle_detail.dart` | Legacy vehicle detail | Uses `vehicle.dart` |
| `login.dart`, `onboarding.dart`, `splash.dart` | Entry | Login is mocked |

## Data

There are two inventories, on purpose:

1. **`lib/data/exhibition.dart` — the new collection.**
   `Marque` (name, slug, country, tier, emblem, optional door image, curatorial
   line, `RoomGrammar`, `accent`, works) and `Work` (model, year, slug, optional
   supplied `note`; `cover` and `plate` resolve to the curated JPEGs in
   `assets/collections/cars/`). `const marques` holds all seventeen marques:
   six Supercars, five Hypercars and six Boutique. Twelve marques carry 39 real
   works; five Boutique marques wait with a crest. Tier stays on the record, but
   Collection and Index order the open collection A–Z and keep Boutique
   separate. This is what Collection, the rooms, the detail room and Index use.

2. **`lib/data/vehicle.dart` — the legacy stock.**
   `Vehicle` (id, colour, mileage, transmission, gallery, categories) and
   `const vehicles` (Porsche 911 GT3 Touring, Ferrari 550 Maranello). Home,
   Saved, reservation and the collector screen still use it.

3. **`lib/data/news.dart` — the editorial desk.**
   `DeskStory` carries a marque label, headline, optional date and image.
`deskStories` holds the current lead and three briefs; images
   come from `assets/collections/` as representative plates. `NewsDesk` renders
   the lead and briefs, or an honest empty structure if the list is cleared.

Do not merge them by force. The backend contract models rooms and works; Saved
must migrate to work ids before `vehicle.dart` can retire. `AppState.Filters` is
kept for the legacy inventory and is no longer used by the Collection UI.

## State

`lib/state/app_state.dart`

- `AppState` is a `ChangeNotifier` exposed through `AppScope`, an
  `InheritedNotifier`.
- It owns: the selected tab, the in-memory saved set, the configurator choices,
  the legacy filters and the mirrored `privateAccess` flag.
- `setPrivateAccess` updates the flag, notifies listeners and writes through
  `AuthService`. The Collection, Index and Profile read it through
  `AppScope.of(context)`.
- `AppScope.of(context)` subscribes to rebuilds. `AppScope.read(context)` is for
  callbacks and does not subscribe.
- Only the auth token, the onboarding flag and the mirrored private-access flag
  are persisted. Every other value resets on a cold start.

## Theme and shared widgets

- `lib/theme/raveno_theme.dart`: `RavenoColors`, `Gap`, `RavenoText`,
  `buildRavenoTheme()`.
- `lib/widgets/common.dart`: `openScreen`, `Gutter`, `Photo`, `ScreenTitle`,
  buttons, rows, `DetailScaffold`.
- `lib/widgets/icons.dart`: `RIcon` and `RIconType`. One hairline icon set, no
  Material icons in the shell.
- `lib/widgets/fluid_field.dart`: the entry animation field.
- `lib/widgets/ornament.dart`: `RavenoMonogram`, the R monogram from the
  opening title with its slow light sweep, used alone above `PRIVATE`.
- `lib/widgets/news_desk.dart`: the Home editorial desk, rendering one
  image-led lead and three image-backed briefs, or an honest empty structure.

Colour tokens are the source of truth. Do not introduce a second black, a
second ivory or a marketplace accent in a screen file.

## Motion

| Transition | Duration | Curve |
|---|---|---|
| Tab page rise | 460 ms | `easeOutCubic` |
| Vestibule → room | 320 ms fade | route default |
| Room → detail room | 320 ms fade | route default |
| Ferrari work reveal | 340 ms wipe from left | `easeOutCubic` |
| Lamborghini work reveal | 380 ms diagonal from right | `easeOutCubic` |
| Porsche work reveal | 520 ms fade | `easeInOutSine` |
| Salon work | No reveal | The wall is already hung |
| Detail → another automobile | 320 ms dissolve, scroll returns to 0 | `AnimatedSwitcher` |
| Crest room | No reveal | The crest is already hanging |

Reveals use one-shot `TweenAnimationBuilder`, never a repeating controller.
A screen with a continuous animation cannot be driven by `pumpAndSettle`; tests
advance a fixed duration with `pump`.

## Testing

- `test/entry_flow_test.dart`: splash → onboarding → login → shell, sign-out.
- `test/widget_test.dart`: wordmark, Home film and desk, tab rise, vestibule,
  both views, hidden/invited Boutique, rooms, viewing room, Index access.
- `test/asset_paths_test.dart`: every static `assets/...` path referenced in
  `lib`, plus both curated plates for every `Work`.
  Run this before `flutter run` when renaming collection photography.

- The suite is 31 tests. `NewsDesk`, the marque country data, the Boutique
  states and the detail page are covered by widget tests; the server-owned
  access decision is not simulated beyond the local flag.

Conventions:

- Home runs video and a fluid field. Use `pump(const Duration(...))`, not
  `pumpAndSettle`.
- After `tester.tap`, pump one frame before the transition duration, otherwise
  the route has not been inserted yet.
- Rooms expose `Key('room-<slug>')` for all seventeen marques; works expose
  `Key('work-<Marque>-<index>')`; the detail room exposes
  `Key('viewing-room')` and each `ALSO IN THIS ROOM` row exposes
  `Key('detail-<marque slug>-<work slug>')`. Vestibule doors expose
  `Key('door-<marque name>')`.
- Asset names are asserted by suffix through the `marqueAsset` helper.

## Extension points

When the backend is ready, keep the UI still:

1. Add `lib/data/api_client.dart` with the base URL from
   `String.fromEnvironment('API_BASE_URL')`.
2. Replace `const marques` with a repository that returns the same
   `Marque`/`Work` shape. The rooms do not change. Boutique gating stays in the
   API; map its access decision into `AppState.privateAccess` and remove the
   prototype toggle.
3. Replace `AuthService` internals with the session endpoints.
4. Replace the empty `deskStories` with the reviewed editorial feed, keeping the
   lead + three briefs structure and the no-invention rule.
5. Add a `SavedRepository` and migrate Saved from `Vehicle.id` to `Work.id`.
6. Submit `EnquiryFormScreen` to `POST /v1/enquiries`.

## Known debt

- `vehicle.dart` and `exhibition.dart` describe overlapping ideas.
- Saved is in-memory and vehicle-based.
- `Filters` is unused by the new Collection.
- Login accepts any valid-looking email and an 8-character password.
- Boutique access is a persisted prototype flag, not a server response.
- The Home desk stories are local editorial copy backed by representative
  archive images; they are not yet a reviewed server feed.
- No image caching, pagination, offline state or retry policy.
- `components/` and `.originkit/` are local design references, not app code.
