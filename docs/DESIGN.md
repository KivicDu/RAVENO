# Design language

RAVENO should feel like a private gallery that happens to be an app, not an app
with a dark theme. Every decision below protects that impression.

## Principles

1. **The photograph is the object.** Interface chrome recedes. A detail cover
   may bleed to the edge and crop to hold its frame; the second study is shown
   whole. Nothing sits inside a card.
2. **One ground.** `#050607` runs from the film to the gallery wall to the
   navigation strip. There is no seam between chapters.
3. **Few words.** A wall label carries model and year. The room entrance
   carries one sentence. Nothing repeats the same idea twice.
4. **Motion is architectural.** Pages rise, walls dissolve, works wipe in.
   Nothing bounces, nothing floats, nothing pulses.
5. **Silence is a feature.** Empty space, thin rules and small type are the
   layout, not an unfinished state.

## Tokens

`lib/theme/raveno_theme.dart` is authoritative.

| Token | Value | Use |
|---|---|---|
| `ground` | `#050607` | Every full-screen surface |
| `midnight` | `#0B0E10` | Default scaffold |
| `graphite` | `#171B1E` | Rare filled panel |
| `ivory` | `#F1EDE4` | Primary text |
| `muted` | `#AFB0AB` | Secondary text |
| `gold` | `#C8B28B` | Action, quiet emphasis |
| `line` | `#363C3E` | Rules |
| `error` | `#E7A596` | Validation |

Room hairline: `#1FF1EDE4` (12% ivory). Room secondary text: `#A6F1EDE4`
(65% ivory). Each marque carries at most one accent hairline on its detail
page; the value lives in `Marque.accent`. Ferrari's oxblood `#3A1114` is the
only accent that also runs through a room.

| Type | Face | Use |
|---|---|---|
| Wordmark | Cormorant, 28, tracking 4 | `RAVENO` |
| Display | Cormorant, 38 | One short editorial statement |
| Headline | Cormorant, 32 | Screen heading |
| Title | Cormorant, 26 | Card title |
| Body | Inter, 15 | Paragraphs |
| Label | Inter, 14 / 500 | Controls |
| Caption | Inter, 13 | Secondary copy |
| Eyebrow | Inter, 12, gold | Small context line |
| Room label | Inter, 15 / 500 / `#F2F1EDE4` | Model |
| Room detail | Inter, 12 / 400 / `#A6F1EDE4` | Year |

Spacing: 4 · 8 · 12 · 16 · 24 · 32 · 40. Horizontal gutter: 24. Radius: 2,
used sparingly; collection panes, the search bar, the view control, salon
plates and the editorial lead frame use 10. No drop shadows anywhere; the
Boutique landing is unboxed and the detail page has no frame at all.

## The collection house

Seventeen marques share one ground. The eleven open marques (Supercars and
Hypercars) are ordered A–Z without tier headings. Boutique is a separate,
framed landing under a `PRIVATE` heading. Tier stays on the record for
filtering and access, but it does not label the open collection. The only
switch on the landing changes the view, never the tier or access.

| Landing | Marques | Note |
|---|---|---|
| Open A–Z | Aston Martin, Bugatti, Ferrari, Gordon Murray Automotive, Koenigsegg, Lamborghini, Maserati, McLaren, Pagani, Porsche, Rimac | No tier heading. |
| Boutique | Apollo Automobil, Czinger, De Tomaso, Hennessey, Pininfarina, Zenvo | Its own frame; `PRIVATE` heading when access is granted. |

### Boutique

Boutique is the only part of the collection that is not public, so it is the
only part announced rather than simply listed. It is not a seventh landing; it
is a quiet, unboxed section at the foot of the vestibule.

- **Without access.** Boutique does not appear at all. There is no locked frame,
  no blurred mosaic, no lock glyph and no request button. A public account sees
  only the eleven open doors. The Index also omits Boutique and does not mention
  it.
- **With access.** A single top hairline, the R monogram at 44 px with its slow
  light sweep, then `PRIVATE` in Cormorant 34 with 5 px tracking, then the six
  doors in the selected view. No ground, glow, double hairline, corner ticks,
  diamond rule or closing label. The monogram is the only motion, so it reads as
  a reflection on engraved metal rather than an animated banner.
- Keep the section this spare. Do not add crowns, crests, stars, rules, stacked
  gold ornaments or a second heading. `RavenoMonogram` lives in
  `lib/widgets/ornament.dart`.
- Access is invitation-only and the server owns it. The client mirrors a
  `privateAccess` flag so the invited state can be reviewed; the prototype
  switch lives in Profile under `PROTOTYPE`. Do not let the client grant access
  in production.

## The five room grammars

Each marque hangs its work differently. That difference is the point; do not
normalise the rooms into one grid.

| Room | Grammar | Hanging | Labels | Accent | Reveal |
|---|---|---|---|---|---|
| Ferrari | The Grid | Landscape works, left offset, stepping 24 px on alternate rows | Left | Oxblood vertical hairline `#3A1114` at the gutter | Wipe from left, 340 ms |
| Lamborghini | The Wedge | Portrait blades, 48–58% width, stepping right | Right | None | Diagonal from right, 380 ms |
| Porsche | The Archive | Small centred prints, ~62% width, 40 px hairline between studies | Centre | None | Slow fade, 520 ms |
| Nine hung rooms | The Salon | Full-width landscape plates at the gutter, 10 px radius, a hairline label row, 44 px of air | Row | Detail accent only | Route fade |
| Five waiting rooms | The Waiting Room | One large crest, marque name and one honest line | Centre | None | None |

The Salon is the shared hanging for marques that have real photography but not
yet a grammar of their own: McLaren, Aston Martin, Maserati, Bugatti,
Koenigsegg, Pagani, Rimac, Gordon Murray Automotive and Apollo. It is a floor,
not a destination. The five waiting rooms are Czinger, De Tomaso, Hennessey,
Pininfarina and Zenvo.

`docs/MARQUES.md` carries the full brand-by-brand brief: visual code, palette,
type, room grammar, detail-page layout, motion and guardrails for all seventeen
marques. Implement a room from that brief and the data in `exhibition.dart`;
never from a marketing campaign.

The landing has two views. **Large doors** are 180 px high, inset 16 px from the
screen and separated from the next door by 12 px; the mark and name sit as one
centred lock-up. **Grid** is two square columns with the same inset and gap; the
mark sits alone, without the marque name. Both views keep the photograph: it is
blurred at 6 px (large doors) or 8 px (grid) behind a 50% dark scrim, then
covered edge to edge by one glass sheet at 10 px radius — `BackdropFilter`, a
faint ivory wash, a 1 px hairline border, a brighter top edge, no shadow, no
inset panel. There is no curatorial line on either. A crest-only marque uses the
same frame over a dark ground; nothing is borrowed from another marque.

The top of the landing is one search bar with its magnifier at the far right,
inside the same rounded frame, and the view switch beside it. Tapping anywhere
on the search bar opens the Index, which owns the live query field; the landing
never carries a separate search button.

## The detail page

The detail page is the private room for one automobile. It is reached from a
work on the wall or from an Index result and it uses `ground` throughout. It is
one shared layout with a per-marque accent; the room grammar belongs to the wall
behind it.

1. **Cover.** A full-bleed landscape plate, 68% of the viewport height (clamped
   to 400–640), cropped to fill. A top scrim protects the back mark; a deep
   bottom scrim carries the title. No frame, no radius, no shadow.
2. **Cover label.** A gold `OFFERED FOR SALE` kicker beside the marque name,
   then the model in Cormorant 42, then year · country in Inter 12. The marque
   name and year are the only facts on the cover.
3. **Acquisition.** Below the image, a 44 px hairline in the marque accent, the
   `ACQUISITION` kicker, `Offered for sale` in Cormorant 28 and one house line:
   `Enquiries are handled privately, one client at a time.`
4. **The note.** If the archive supplies a real sentence about the automobile,
   it is set in Cormorant 23 beneath the acquisition block. If it does not, the
   block ends. No sentence is written to fill the gap.
5. **The second study.** The curated plate, full-bleed, uncropped, on the same
   ground. No caption.
6. **The invitation.** One gold `Enquire privately` button, one quiet
   `Request a private viewing` link, and the prototype line. No price, no
   specification, no mileage, no counter and no badge.
7. **Also in this room.** A hairline row per other automobile in the marque:
   model left, year right, a small chevron. Selecting one dissolves the page to
   that automobile and returns the scroll to the top. The current automobile is
   never repeated.

## Content rules

- A work label is **model + year**. Nothing else.
- A large door carries only the mark and the marque name. A grid pane carries
  only the mark. Neither carries a curatorial line.
- One line per room entrance. Use the marque's own supplied line where it
  exists; do not invent marketing copy.
- One `Enquire privately` per room, at the end.
- The detail page says `Offered for sale` and carries one enquiry action. It
  has no specification table, price, mileage, counter or badge. A price appears
  only when a real price is in the archive; the archive currently holds none.
- A `note` on a `Work` is supplied marque copy, quoted as written. If no note
  exists, the page omits it rather than inventing a description.
- The Index returns works and marque doors, not category chips or marketplace
  filters.
- A crest-only room says the archive is in preparation. It does not borrow a
  photograph, invent a model, or imply a work that is not there.
- Do not invent data to fill a layout. If the archive does not hold a value,
  omit the row.
- The news desk obeys the same rule. A story needs verified copy and a real
  image; an empty desk is honest, a filled desk with fiction is not.

## Home

- The film frame and the marque register fill the visible viewport exactly:
  screen minus `SafeArea` minus the navigation strip. No crop, no gap.
- Four loops, in order: `Car_sideface.mp4`, `Car_behindlightface.mp4`,
  `Car_backface.mp4`, `Car_highface.mp4`.
- A single static `R` sits bottom-left. No title over the film.
- The register is a horizontal run of marque cards: the supplied mark on its
  own Fluid Field, no model, year, price or CTA.
- Home closes on **The Raveno Desk**, not a second gallery. The masthead in
  Cormorant 27, then one large lead image and three image-backed briefs. Each
  story carries a headline, the marque in normal case and a date. There are no
  eyebrows, `01`, `02`, `03` slots, taxonomy labels or ornamental rules.
- The desk is automotive news: cars due at the showroom, cars just arrived and
  notable market stories. A story is a headline and nothing more; no standfirst,
  description or summary. Do not invent a model, specification, price or market
  figure to fill it. Dates stay; source names and section labels do not appear
  in the UI.
- `lib/data/news.dart` carries the current desk stories and `assets/collections/`
  supplies representative archive imagery. The image is a plate, not a claim
  that the pictured car is the subject of the story.
- When `deskStories` gains real stories, the first becomes the lead and the next
  three become the briefs; the structure does not change.

## Navigation

- Full-width `#050607` strip, five hairline icons, fixed height.
- Labels appear only after a tap; default is icon-only.
- The Collection icon rotates bronze-tinted marque marks every 2.8 s:
  Ferrari → Porsche → Lamborghini → Aston Martin.
- The selected page rises from the tab that opened it.

## Accessibility

- Minimum tap target: 44 × 44.
- Every icon-only control has a `Semantics` label.
- Images that carry meaning have a `semanticLabel`; decorative images exclude
  themselves from semantics.
- Body text keeps at least 4.5:1 against the ground. Muted text is for
  secondary copy, never for the only label of a control.
- Motion is short and one-shot; avoid adding anything that loops behind text.
- Do not encode meaning in colour alone; the rooms also differ by layout.

## Review checklist

- [ ] Does this look like a gallery, not a storefront?
- [ ] Is any card, shadow, badge, chip or count newly introduced?
- [ ] Is every label limited to what the archive actually knows?
- [ ] Does the room keep its own grammar?
- [ ] Does the motion complete, and does it respect the 240–520 ms range?
- [ ] Is there a second black, ivory or accent colour in the diff?
- [ ] Does it still work with the nav strip visible and with `SafeArea` on a
      notched device?
