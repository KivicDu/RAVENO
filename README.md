# RAVENO

> A private world of exceptional automobiles.

RAVENO is a Flutter client for a private collector's showroom. It is not a
marketplace: the app is built like a gallery. A film at the entrance, a register
of marques, one work at a time, and very few words.

**Status: frontend prototype.** Authentication, inventory, saved works and
enquiries are still local mocks. The backend contract is drafted in
[`docs/openapi.yaml`](docs/openapi.yaml) and explained in
[`docs/API_CONTRACT.md`](docs/API_CONTRACT.md).

---

## Stack

| | |
|---|---|
| Framework | Flutter 3.50 · Dart 3.13 |
| UI | `material_ui`, custom tokens in `lib/theme/` |
| Media | `video_player` for the Home film |
| Storage | `shared_preferences` for the auth token, onboarding flag and mirrored private-access flag |
| State | `AppState` + `AppScope` (`InheritedNotifier`), no state package |

## Run it

```bash
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test --timeout 60s
flutter build apk --debug
```

> After adding an asset to `pubspec.yaml`, stop and start the app again.
> A hot reload does not rebuild the asset bundle.

With the backend in `backend/` running (see `backend/README.md`), point the app
at it. Without `API_BASE_URL` the app runs on its bundled data.

```bash
# iOS Simulator or Chrome on the same Mac
flutter run --dart-define=API_BASE_URL=http://localhost:3000/v1
# Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1
```

## What is in the app

| Surface | File | State |
|---|---|---|
| Splash, onboarding, login | `lib/screens/splash.dart`, `onboarding.dart`, `login.dart` | Login is mocked |
| Home film + register + desk | `lib/screens/home.dart` | Working; local media and editorial copy |
| Collection vestibule | `lib/screens/collection.dart` | Working; open doors, grid view, invited Boutique |
| Marque rooms + viewing room | `lib/screens/wing.dart` | Working; local data; three rooms hold works |
| Index (search) | `lib/screens/index_room.dart` | Working; local data |
| Saved shortlist | `lib/screens/saved.dart` | In-memory |
| Concierge, profile, society | `lib/screens/concierge.dart`, `profile.dart`, `society.dart` | Static |
| Enquiry forms | `lib/screens/forms.dart` | Validates, does not send |
| Reservation, configurator, 3D | `lib/screens/reservation.dart`, `experience_3d.dart`, `collector.dart` | Prototype |

Full breakdown: [`docs/STATUS.md`](docs/STATUS.md).

## Repository map

```text
lib/
  app_entry.dart        startup decision: splash → onboarding / login / shell
  auth/                 AuthService boundary (mock today, API later)
  data/                 exhibition.dart (rooms), news.dart (desk), vehicle.dart (legacy stock)
  screens/              one file per surface
  state/                AppState, tab, saved, configuration
  theme/                colour, spacing, type tokens
  widgets/              shared controls, icons, film field
assets/
  cars/                 selected archive plates referenced by the rooms
  collections/          full-bleed doors and the Raveno Desk plates
  images/  videos/      Home and editorial media
  fonts/  logos/        bundled typography and marques
docs/                   architecture, design, contract, status
test/                   widget and entry-flow tests
```

## Branches

- `main` — stable and demo-ready. Pull requests only; `develop` is promoted
  with a merge commit so history stays connected.
- `develop` — integration branch. Feature branches land here first by squash
  merge.
- `feat/*`, `fix/*`, `docs/*`, `chore/*` — short-lived, one UI area each.

The full workflow is in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Ground rules

1. **One UI area per pull request.** Home, nav, Collection, Index and docs do
   not travel together.
2. **The wall carries the object, not the pitch.** A work label is model and
   year. No invented price, mileage or specification.
3. **One ground.** `#050607` runs from film to gallery to navigation. No cards,
   no marketplace chrome. The Boutique frame carries the only deliberate shadow.
4. **No secrets in git.** Use `--dart-define` for configuration.
5. **Assets must be referenced.** Add the file to `pubspec.yaml` and to code in
   the same change; do not commit the whole media archive.
6. **`components/` and `.originkit/` are local design references.** They are not
   part of the Flutter app and must never be committed.

## Documentation

- [`CONTRIBUTING.md`](CONTRIBUTING.md) — branches, commits, reviews, data safety
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — how the client is put together
- [`docs/DESIGN.md`](docs/DESIGN.md) — the visual grammar and content rules
- [`docs/MARQUES.md`](docs/MARQUES.md) — the brand-by-brand room and detail brief
- [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) — what the backend must provide
- [`docs/openapi.yaml`](docs/openapi.yaml) — the same contract as OpenAPI 3.1
- [`docs/STATUS.md`](docs/STATUS.md) — what is real, what is mocked, what is next

---

© 2026 Kivic. All rights reserved. Published publicly for collaboration; this
is not an open-source release.
