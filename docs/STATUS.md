# Status

Last updated: 2026-12-01

This is the honest map of what is real and what is theatre. Update it when a
surface changes state.

## Working

| Surface | Notes |
|---|---|
| Splash → onboarding → login → shell | Session persists through `shared_preferences` |
| Home film and gallery | Four local loops, stills, gallery threshold |
| Collection vestibule | Three tiers — Supercars 6, Hypercars 5, Boutique 6 — seventeen doors on one ground, no inventory chrome |
| Ferrari / Lamborghini / Porsche rooms | Local `const marques`, distinct grammar per room |
| Fourteen crest rooms | Logo-only marques wait with a crest and one honest line; no borrowed photographs |
| Viewing room | `BoxFit.contain`, swipe between works, drag down to leave |
| Index | Local search over all seventeen marques and their works |
| Navigation | Five tabs, label on tap, page rise, rotating marque mark |
| Theme and shared widgets | Tokens, `GIcon` set, common controls |
| Tests | `flutter test --timeout 60s` — 21 passing |
| Debug APK | `flutter build apk --debug` succeeds |

## Mocked or local-only

| Surface | What is fake | What replaces it |
|---|---|---|
| Login | Any valid email and an 8-character password is accepted | `POST /auth/session` |
| Session token | `mock:<timestamp>` stored locally | Access + refresh token |
| Collection data | `lib/data/exhibition.dart` constants | `GET /wings` and works; Boutique gated server-side |
| Index | In-memory filter | `GET /works?q=` |
| Saved | In-memory set of legacy `Vehicle` ids; resets on cold start | `GET/PUT/DELETE /saved` with work ids |
| Enquiry forms | Validation and a confirmation screen; no network | `POST /enquiries` |
| Collector profile | Static name and copy | `GET /collector` |
| Concierge, society | Editorial copy | Product decision |
| Configurator | Four sample groups, one locked option | Fitment rules and a real catalogue |
| 3D view | A still photograph, no rotation | A 3D pipeline or an honest static label |
| Reservation | Screens and sample review; no payment or hold | Product and payment provider decision |
| Condition report | Three sample pins on a Ferrari still | Inspection data from operations |

## Not started

- Backend integration and environment configuration.
- Real inventory, media dimensions and CDN.
- Saved migration from `Vehicle` to `Work`.
- Failure, empty, loading and retry states for network screens.
- Offline behaviour and image caching.
- Push notifications and concierge messaging.
- Analytics, crash reporting and performance budgets.
- Accessibility audit on a physical device.
- Tablet and landscape layouts.
- Localisation (English copy only).
- App-store signing and release pipeline.

## Known gaps in the current UI

- Porsche hangs three studies of the same 911 with identical labels; decide
  whether to keep one, or add a study number to the year line.
- Some archive plates were chosen by file name, not by eye. Review each room on
  a device and replace any plate that contains site chrome or the wrong car.
- Fourteen marques have a crest but no photography. Their rooms are deliberately
  empty until real works arrive; do not fill them with another marque's car.
- Boutique doors are open in this UI build. Invitation enforcement belongs to
  the backend and is not simulated in the client.
- The vestibule images are cropped by the doorway by design; check that the
  subject still reads at 180 px.
- `assets/cars/` contains a larger archive than the app bundles. Only the
  referenced plates are tracked.
- `AppState.Filters` is retained for the legacy inventory and is not used by
  the new Collection.

## Next milestones

### M1 — Read-only backend

Session, wings, works and Index against staging. No visual redesign. Boutique
access is enforced by the API, not by a client toggle.
Exit: the app cold-starts against the API and every current screen still works.

### M2 — Collector actions

Saved works and enquiry submission, with real loading, failure and confirmation
states. Exit: a collector can save a work and send an enquiry from a room.

### M3 — Design and release hardening

Device review of the photographed rooms and the crest grammar, image pipeline,
accessibility, reduced motion, then a signed internal build.
