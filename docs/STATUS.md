# Status

Last updated: 2026-12-14

This is the honest map of what is real and what is theatre. Update it when a
surface changes state.

## Working

| Surface | Notes |
|---|---|
| Splash → onboarding → login → shell | Session persists through `shared_preferences` |
| Home film and register | Four local loops, four stills, and a compact marque register |
| Home news desk | Image-led automotive desk: one lead and three briefs, each with a headline, its marque and a date; representative archive images |
| Collection vestibule | Eleven open marques A–Z plus, for an invited account, a framed PRIVATE landing — large glass doors or a two-column mark grid, with unified search bar and view switch; no inventory chrome |
| Private Boutique | Hidden entirely for a public account; for an invited account, a spare section with the animated R monogram, `PRIVATE` heading and six doors; access mirrored from a server-owned flag |
| Ferrari / Lamborghini / Porsche rooms | Local `const marques`, a distinct grammar per room |
| Nine salon rooms | McLaren, Aston Martin, Maserati, Bugatti, Koenigsegg, Pagani, Rimac, Gordon Murray Automotive and Apollo hang real plates on the shared Salon grammar |
| Five waiting rooms | Czinger, De Tomaso, Hennessey, Pininfarina and Zenvo show a crest and one honest line; no borrowed photographs |
| Detail room | Full-bleed cover, `OFFERED FOR SALE`, model and year, supplied note when real, a second plate, private enquiry and the rest of the room; no price or specification |
| Index | Local search over the marques the account may see; Boutique hidden without access |
| Navigation | Five tabs, label on tap, page rise, rotating marque mark |
| Theme and shared widgets | Tokens, `GIcon` set, common controls |
| Tests | `flutter test --timeout 60s` — 32 passing |
| Asset bundle | `flutter build bundle` succeeds; 78 curated plates in `assets/collections/cars/` |

## Mocked or local-only

| Surface | What is fake | What replaces it |
|---|---|---|
| Login | Any valid email and an 8-character password is accepted | `POST /auth/session` |
| Session token | `mock:<timestamp>` stored locally | Access + refresh token |
| Collection data | `lib/data/exhibition.dart` constants | `GET /wings` and works; Boutique gated server-side |
| Boutique access | Local prototype flag, persisted in `shared_preferences`, toggled in Profile | An `access` claim from the session or wings response |
| Home news | Local `lib/data/news.dart` stories with representative archive images | A reviewed editorial feed |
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

- The Salon is a shared hanging, not yet a grammar of its own; a marque may
  earn a bespoke room grammar later without changing its data.
- The curated plates were chosen by filename and manifest category, then
  reviewed at the group level, not on a physical device. Open every room and
  replace any plate with site chrome, a wrong car or an awkward crop.
- The archive's `Rimac/Nevera R` folder is a byte-identical copy of the
  `Rimac/Nevera` photography, so the room offers the Nevera only. Do not hang
  the same car twice under two names; wait for real Nevera R plates.
- Five Boutique marques have no works in the archive. Their rooms are
  deliberately empty until real works arrive; do not fill them with another
  marque's car.
- Boutique access is a local prototype flag. The invited state is real UI, but
  the client must not be the production authority; the backend will return the
  access decision. Public accounts never see the landing.
- The Home desk stories are local editorial copy backed by representative
  archive images. Treat them as a prototype until a reviewed feed exists; do
  not add invented model specifications, prices or market figures.
- The vestibule uses live `BackdropFilter` glass over blurred photography in both
  views; check scroll performance and logo legibility on a low-end device.
- The per-marque detail-page briefs in `docs/MARQUES.md` are still ahead of the
  archive. The implemented detail page is one shared private-club layout with a
  marque accent hairline; the brand-by-brand layouts are directions, not claims.
- The large-door/grid choice lasts for the session and resets on a cold start;
  persist it once the settings boundary exists.
- `assets/collections/` is resized to a 1440 px long edge and JPEG quality 82;
  `assets/collections/cars/` is a curated set of 78 plates at up to 1800 px and
  quality 82 (about 25 MB). The archive originals are not in the bundle.
- `assets/cars/` is a 1.6 GB archive and is not bundled. Only the curated
  `assets/collections/cars/` plates are tracked in `pubspec.yaml`.
- No price data exists in the archive. The detail page says `Offered for sale`
  and never prints a price. Add a reviewed price field before showing one.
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
