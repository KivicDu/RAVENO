# Design language

RAVENO should feel like a private gallery that happens to be an app, not an app
with a dark theme. Every decision below protects that impression.

## Principles

1. **The photograph is the object.** Interface chrome recedes; the image is
   never cropped in the viewing room and never framed by a card.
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
(65% ivory). Ferrari's only accent is the oxblood rule `#3A1114`.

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
used sparingly. No drop shadows.

## The collection house

Seventeen marques hang in three tiers on one ground: Supercars 6, Hypercars 5,
Boutique 6. Boutique carries `BY INVITATION` on its door; this UI build opens it,
and the backend will decide who may enter. Do not add a client toggle.

| Tier | Marques | Note |
|---|---|---|
| Supercars | Ferrari, Lamborghini, Porsche, McLaren, Aston Martin, Maserati | The road car, distilled. |
| Hypercars | Bugatti, Koenigsegg, Pagani, Rimac, Gordon Murray Automotive | Engineering as sculpture. |
| Boutique | Apollo Automobil, Czinger, De Tomaso, Hennessey, Pininfarina, Zenvo | Held for a small circle. |

## The four room grammars

Each marque hangs its work differently. That difference is the point; do not
normalise the rooms into one grid.

| Room | Grammar | Hanging | Labels | Accent | Reveal |
|---|---|---|---|---|---|
| Ferrari | The Grid | Landscape works, left offset, stepping 24 px on alternate rows | Left | Oxblood vertical hairline `#3A1114` at the gutter | Wipe from left, 340 ms |
| Lamborghini | The Wedge | Portrait blades, 48–58% width, stepping right | Right | None | Diagonal from right, 380 ms |
| Porsche | The Archive | Small centred prints, ~62% width, 40 px hairline between studies | Centre | None | Slow fade, 520 ms |
| Fourteen crest-only marques | The Waiting Room | One large crest, marque name and one honest line | Centre | None | None |

A photographed marque gets a 180 px full-width door with a bottom scrim, a small
emblem, the name and one line. A crest-only marque gets a 140 px door: its own
crest, name and nothing borrowed from another marque. The Index is a small glyph,
not a search field on the face of the collection.

## Content rules

- A work label is **model + year**. Nothing else.
- One curatorial line per room entrance. It is a sentence, not marketing copy.
- One `Enquire privately` per room, at the end.
- The viewing room has no specification, price, mileage, counter or CTA.
- The Index returns works and marque doors, not category chips or marketplace
  filters.
- A crest-only room says the archive is in preparation. It does not borrow a
  photograph, invent a model, or imply a work that is not there.
- Do not invent data to fill a layout. If the archive does not hold a value,
  omit the row.

## Home

- The film frame and the gallery fill the visible viewport exactly: screen
  minus `SafeArea` minus the navigation strip. No crop, no gap.
- Four loops, in order: `Car_sideface.mp4`, `Car_behindlightface.mp4`,
  `Car_backface.mp4`, `Car_highface.mp4`.
- A single static `R` sits bottom-left. No title over the film.
- Gallery labels are model + year in a neutral sans, bottom-right. No marque,
  colour, price or CTA.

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
