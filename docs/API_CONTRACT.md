# Frontend ↔ backend contract

**Status:** draft `0.1.0`. The normative definition is
[`openapi.yaml`](openapi.yaml). This document explains intent, the screen
mapping and the migration order. If the two disagree, the YAML wins and this
file is wrong.

The backend is a separate repository. This client owns the contract because it
describes what the interface needs; both sides review changes together.

## Conventions

- Base URL: `https://<host>/v1`. The client must read it from
  `--dart-define=API_BASE_URL=...`; never hard-code a host.
- JSON, UTF-8, `camelCase` keys.
- Timestamps: ISO-8601 UTC, e.g. `2026-12-01T09:30:00Z`.
- IDs are opaque strings. Never parse them.
- Authenticated requests send `Authorization: Bearer <accessToken>`.
- Lists return `{ "items": [...] }`. Pagination is cursor-based when a list can
  grow; today only works might.
- `POST /enquiries` accepts an `Idempotency-Key` header so a retry does not
  create a duplicate request.

### Errors

Every non-2xx response uses one envelope:

```json
{
  "error": {
    "code": "validation_failed",
    "message": "Enter a valid email address.",
    "details": { "field": "email" }
  }
}
```

| Status | `code` | Meaning |
|---|---|---|
| 400 | `bad_request` | Malformed body or query |
| 401 | `unauthorized` | Missing, expired or invalid token |
| 403 | `forbidden` | Authenticated but not allowed |
| 404 | `not_found` | No such wing, work or saved entry |
| 409 | `conflict` | Duplicate or state conflict |
| 422 | `validation_failed` | Field-level validation |
| 429 | `rate_limited` | Retry later; include `Retry-After` |
| 500 | `internal` | Unexpected server failure |

The client shows `error.message` when it is safe to display, and falls back to
a quiet local sentence otherwise.

## Resources

### Collector

The signed-in person. No preferences or addresses are needed for the first
release.

```json
{
  "id": "col_01J...",
  "displayName": "Alex Morgan",
  "email": "alex@example.com",
  "createdAt": "2026-12-01T09:30:00Z"
}
```

### Wing

One marque room. The collection hangs seventeen of them in three API tiers:
`supercar` (6), `hypercar` (5), `boutique` (6). `grammar` tells the client which
hanging to use; the client falls back to `grid` for an unknown value. The client
presents the open tiers as one alphabetical collection and keeps the Boutique
tier under its own `PRIVATE` heading; `tier` remains available for filtering and
access.

```json
{
  "slug": "ferrari",
  "name": "Ferrari",
  "country": "Italy",
  "tier": "supercar",
  "logoUrl": "https://cdn.example.com/marques/ferrari.png",
  "logoHasColour": true,
  "doorImageUrl": "https://cdn.example.com/rooms/ferrari-door.jpg",
  "line": "Maranello builds its road cars from the racetrack outward.",
  "grammar": "grid",
  "workCount": 4
}
```

A marque whose archive holds only a crest returns `doorImageUrl: null`,
`grammar: "crest"` and `workCount: 0`. The client shows a waiting room; it never
borrows another marque's photograph to fill the gap. `country` is the marque's
home country, kept on the record for future filters and detail pages; the
current collection UI does not print it.

```json
{
  "slug": "mclaren",
  "name": "McLaren",
  "country": "United Kingdom",
  "tier": "supercar",
  "logoUrl": "https://cdn.example.com/marques/mclaren.png",
  "logoHasColour": false,
  "doorImageUrl": null,
  "line": "The archive for this marque is in preparation.",
  "grammar": "crest",
  "workCount": 0
}
```

`logoHasColour: false` means the mark is monochrome and the client tints it
ivory. Do not pre-tint it server-side. `tier: "boutique"` is invitation-only;
the API enforces access and remains the authority. The current UI mirrors a
local `privateAccess` prototype flag so the invited state can be reviewed; when
it is off, the private landing is absent from Collection and Index. It is not a
production grant. When the contract gains the collector's access claim, the client reads
that claim and removes the preview toggle.

### Work

One object on a wall. There is deliberately no price, mileage, colour or
specification here.

```json
{
  "id": "wrk_01J...",
  "wingSlug": "ferrari",
  "model": "12Cilindri",
  "year": 2024,
  "imageUrl": "https://cdn.example.com/works/12cilindri-underbody.jpg",
  "imageWidth": 1600,
  "imageHeight": 900,
  "alt": "Ferrari 12Cilindri, aerodynamics from below",
  "position": 1
}
```

`imageWidth` and `imageHeight` are required so the client can reserve the
correct space before the bytes arrive. `position` orders the wall; ties fall
back to the id.

If the archive later holds a real specification, it is added as a **new**
contract change with design review. The client must not invent it, and the
backend must not return placeholder strings such as `"Not supplied"` for a
field the UI does not show.

### Saved entry

Saved is per collector. It is a work, not a legacy `Vehicle`.

```json
{ "workId": "wrk_01J...", "savedAt": "2026-12-01T09:30:00Z" }
```

### Enquiry

```json
{
  "kind": "private_enquiry",
  "subject": "Ferrari",
  "workId": "wrk_01J...",
  "name": "Alex Morgan",
  "email": "alex@example.com",
  "message": "I would like to discuss this automobile.",
  "preferredTiming": "Weekday afternoons"
}
```

`kind` is `private_viewing`, `private_enquiry` or `bespoke_sourcing`. `workId`
and `preferredTiming` are optional. The response is a receipt, not the stored
record:

```json
{ "id": "enq_01J...", "status": "received", "createdAt": "2026-12-01T09:30:00Z" }
```

## Screen mapping

| Screen | Current source | Endpoint |
|---|---|---|
| Login | `AuthService` mock | `POST /auth/session` |
| Profile | static | `GET /collector` |
| Sign out | `AuthService` | `DELETE /auth/session` |
| Vestibule | `const marques` | `GET /wings` |
| Room | `const marques` | `GET /wings/{slug}` + `GET /wings/{slug}/works` |
| Viewing room | the room payload | `GET /works/{id}` only if the list is stale |
| Index | local search | `GET /works?q=&wing=` (local fallback allowed) |
| Home desk | local `lib/data/news.dart` stories | A reviewed editorial feed (endpoint not yet defined) |
| Saved | in-memory `Vehicle` ids | `GET /saved`, `PUT /saved/{workId}`, `DELETE /saved/{workId}` |
| Enquiry / concierge / room CTA | local validation only | `POST /enquiries` |

Home film and register, onboarding, society and the editorial copy have no
backend dependency in this release. The Home desk uses local stories until a
reviewed feed exists. Reservation, configurator and 3D are prototypes and stay
local until their product rules are agreed.

## Migration order

Do this in order; each step keeps the app runnable.

1. **Session.** Implement `AuthService` against `/auth/session`; persist the
   token and refresh it on 401. Login and sign-out screens do not change.
2. **Read-only collection.** Add a repository that maps `/wings` and
   `/wings/{slug}/works` into the existing `Marque`/`Work` classes. Remove
   `const marques` only when the repository is stable. Enforce Boutique access
   here, not in the client.
3. **Saved.** Add `/saved`; migrate the saved screen from `Vehicle` to `Work`.
   Keep the legacy vehicle shortlist working until the migration is complete.
4. **Enquiries.** Submit the existing form. Show a real failure state; do not
   show the confirmation screen unless the receipt arrived.
5. **Search.** Move Index to `/works?q=`; keep a local filter over the last
   fetched list for offline use.
6. **Retire legacy data.** Delete `vehicle.dart` and `AppState.Filters` only
   after Home, Saved and reservation no longer read them.

## Rules on both sides

- The client never hard-codes an absolute media URL; the server returns one.
- The client never sends a field the contract does not define.
- The server never renames a field without a version bump or a deprecation
  window.
- Any change to `Wing.grammar` needs a design review; it changes how a room
  hangs. `crest` is a real hanging for a room with no works yet.
- Private-landing access is a server decision. The client may label the door,
  but must not own the unlock.
- Media lives behind a CDN with long-lived cache headers. Public collection
  images may be public; anything collector-specific uses a signed URL.
- No secrets in the repository. Backend credentials stay in the backend
  deployment; the app only holds a short-lived session token.

## Open decisions

These are not settled and must be agreed before implementation:

- Session lifetime and refresh strategy.
- Whether the vestibule fetches all works or only summaries.
- Real image dimensions and CDN naming.
- Enquiry routing, ownership and notification.
- Whether saved works are private to the collector or shared with a concierge.
- Region and currency, if a price ever enters the product.
