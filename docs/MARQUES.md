# The seventeen marques

This is the design brief for every room in the collection. It records how each
marque presents itself and how RAVENO translates that presentation into a room,
a wall and a detail page without turning the house into a storefront.

The document is deliberately separate from `lib/data/exhibition.dart`. Data says
what the archive actually holds. This file says how a room should feel when it
holds something. It never adds a work, a specification or a price.

## How to read this

- **Archive-ready** means the room already has works in the local archive:
  Ferrari, Lamborghini, Porsche, McLaren, Aston Martin, Maserati, Bugatti,
  Koenigsegg, Pagani, Rimac, Gordon Murray Automotive and Apollo. Twelve
  marques carry 39 automobiles between them.
- **Salon room** means the marque has photography but no bespoke grammar yet.
  It hangs on the shared Salon until its own grammar is earned.
- **Crest room** means the room exists, but the archive holds only the mark:
  Czinger, De Tomaso, Hennessey, Pininfarina and Zenvo. The waiting-room
  grammar is the honest state.
- **Detail page** means the private room reached from a work or from an Index
  result. Today it is one shared private-club layout with a marque accent
  hairline. The per-marque detail notes below are the direction for when a
  marque earns its own page; they are not a claim that the page already differs
  by brand.
- **Never** means a hard guardrail. These are the places where a marque's
  marketing habits would break the RAVENO room.

## The shared chassis

Every marque keeps the same quiet chassis. Only the hanging, palette accent and
motion change.

| Element | Rule |
|---|---|
| Ground | `#050607` for every room and detail page |
| Gutter | 24 px; photographs may bleed to the edge only in the viewing room |
| Wordmark | The supplied logo, centred, monochrome marks tinted ivory, coloured marks left untouched |
| Name | Inter 24–28 / 500, ivory, no tracking unless the marque's own wordmark already carries it |
| Curatorial line | One sentence at the entrance; never repeated on the wall |
| Label | Model + year, Inter 15 / 500 and 12 / 400; no colour, price, mileage or badge |
| Detail heading | Cormorant 28–42; Inter for every factual label |
| Rules | 1 px `#1FF1EDE4`; a brand accent is one hairline, never a filled panel |
| Radius | 10 px for collection panes, controls and editorial frames; 2 px elsewhere, sparingly |
| Shadow | None |
| CTA | One `Enquire privately` at the end of a room, never on a wall |

A brand accent is allowed in exactly three places: the entrance hairline, the
detail-page rule, and a single small state (focus, active, or the marque's
moving mark in the navigation). It is never a background wash behind a logo.

## Ferrari

**Visual code.** Rosso Corsa, the yellow shield, the Prancing Horse, Maranello,
the pit lane, engine bays and wind tunnels. Ferrari presents itself as a racing
team that happens to sell road cars: red is the field, yellow is the shield,
and the photography is close, mechanical and fast.

**Palette.** Ground `#050607`; oxblood `#3A1114`; Ferrari red `#B00016` only as
a hairline or a single small mark; ivory for type; no yellow fill.

**Type.** The supplied wordmark keeps its colour. Room title in Cormorant 34;
labels in Inter. Nothing else is red.

**Room grammar — The Grid.** A single pit-lane line runs down the left gutter.
Landscape works step down the page, alternating a 24 px left offset. The
oxblood hairline sits on the gutter, not around the image. This is the only
room where the works read as a sequence rather than a constellation.

**Detail page.** Full-width landscape image, uncropped, on the ground. The
model sits at the top left, the year below it, both against the image's dark
edge. A thin oxblood rule runs from the label to the right gutter. Under the
image: one curatorial line, then the next work in the grid. No specification
table, no badge wall, no configuration summary.

**Motion.** The work wipes in from the left over 340 ms, `easeOutCubic`. The
oxblood line draws with it. The room entrance is a 320 ms fade like every other
room; Ferrari does not get a faster route.

**Never.** Do not use the shield as a background, do not put a model name in
Ferrari red, and do not add a lap-time or performance figure unless the archive
actually holds it.

## Lamborghini

**Visual code.** The hexagon, the Y-shaped light signature, the wedge, sharp
diagonals and uncompromising black-and-white contrast. Lamborghini's presentation
is theatrical and geometric; the car is treated as a blade, not a portrait.

**Palette.** Ground `#050607`; a single acid or gold accent taken from the
supplied mark; ivory type. No green field, no large orange panel.

**Type.** The supplied wordmark. Room title in Cormorant 34, set tight; labels
in Inter. The diagonal is the brand's type.

**Room grammar — The Wedge.** Portrait blades, 48–58% of the width, step down
and to the right. Labels sit on the right edge, aligned to each blade. The
result should feel like walking along the side of a wedge, not browsing a grid.

**Detail page.** A tall portrait plate, right-aligned, with the label in the
left margin. A single diagonal hairline crosses the empty field from the lower
left to the upper right. The next work enters from below the fold, partially
visible, so the room feels like a sequence of blades.

**Motion.** A diagonal wipe from the right over 380 ms, `easeOutCubic`. The
label appears after the plate, not with it.

**Never.** Do not fill the page with hexagons, do not use a green or orange
background, and do not turn the wedge into a centred card.

## Porsche

**Visual code.** The Stuttgart crest, the horizontal rear light bar, the
typographic wordmark, engineering restraint, silver/white/black, and the colour
of a race car seen in a pit garage. Porsche presents itself as continuity:
small changes, exact proportions, no theatre.

**Palette.** Ground `#050607`; the supplied crest keeps its palette; a quiet
gold or silver hairline; ivory type. No red field.

**Type.** The supplied crest/wordmark. Room title in Cormorant 32, generous
tracking; labels in Inter 15/12. The room should feel like an archive drawer,
not a poster.

**Room grammar — The Archive.** Small centred prints, about 62% of the width,
with 40 px of air above and below each study. A 1 px hairline separates the
studies. The room is symmetrical and slow. It is the opposite of the Ferrari
grid and the Lamborghini wedge.

**Detail page.** One centred print with a wide margin, a small caption block
below, and the next study separated by a hairline. A single gold rule sits
above the room title. The page is allowed to be mostly empty.

**Motion.** A slow fade over 520 ms, `easeInOutSine`. No wipe, no scale, no
parallax.

**Never.** Do not crop the crest, do not put the print on a card, and do not
add a performance table to a room that is about continuity.

## McLaren

**Visual code.** Papaya orange, the swoosh, exposed carbon, technical
cross-sections, a white-and-black engineering palette, and the language of
"fearlessly forward". McLaren's presentation is precise and aerodynamic: the
car is a solution, not an ornament.

**Palette.** Ground `#050607`; papaya `#D26100` only as a 1 px thread or a
small active mark; ivory type; no orange field.

**Type.** Monochrome wordmark tinted ivory. Room title in Cormorant 32; labels
in Inter. Technical captions, when real, use Inter 12 with a measured line
length; no invented numbers.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The papaya accent
stays on the detail page until McLaren earns a room grammar of its own.

**Detail page — direction.** A technical dossier: one wide image at the
top, a narrow left column for the model and year, and a papaya hairline that
runs from the label into the image. The rest of the page is negative space. If
the archive later holds a real dimension or material note, it is a separate
contract change; until then the page shows only what exists.

**Motion.** A short horizontal draw of the papaya thread, 240 ms; the image is
already still. No swoosh animation.

**Never.** Do not use the swoosh as a page background, do not invent a
specification to fill the dossier, and do not tint the carbon imagery orange.

## Aston Martin

**Visual code.** The wings, racing green, hand-stitched leather, British
understatement, long bonnets and a deliberately quiet confidence. Aston Martin
sells a feeling of inheritance rather than aggression.

**Palette.** Ground `#050607`; deep racing green `#004225` as a hairline or a
small field behind the mark; ivory and muted ivory type; no gold fill.

**Type.** The supplied wings/wordmark keeps its colour. Room title in Cormorant
34, generous leading; labels in Inter.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The racing-green
accent stays on the detail page until Aston Martin earns a room grammar of its
own.

**Detail page — direction.** A wide, low image with a deep-green rule
under the label. The page is almost symmetrical: title left, year right, image
full width. A single line of curatorial copy sits below the image, never above
it. The green is an edge, not a wash.

**Motion.** A slow 420 ms fade with a 1 px green rule that draws left to right.
No upward movement.

**Never.** Do not use a Union Jack pattern, do not fill the page with green,
and do not add a "British luxury" caption that the archive cannot support.

## Maserati

**Visual code.** The trident, deep blue, Italian elegance, sea air, hand-worked
leather and a slightly operatic sense of occasion. Maserati's presentation is
less aggressive than Ferrari or Lamborghini and more theatrical than Porsche.

**Palette.** Ground `#050607`; Maserati blue `#003B71` as a hairline or a small
crest field; ivory type; a muted silver secondary.

**Type.** The supplied trident/wordmark. Room title in Cormorant 34, slightly
italic? No — RAVENO never italicises a title. Use Cormorant roman with generous
space. Labels in Inter.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The Maserati blue
accent stays on the detail page until the room earns its own grammar.

**Detail page — direction.** A tall image off-centre to the right, the
label in the left margin, and a blue vertical hairline at the gutter. The page
is quieter than the marque's own campaigns; the trident is not repeated.

**Motion.** A 380 ms fade with a vertical line drawing down. No sparkle, no
chrome.

**Never.** Do not use the trident as a repeated pattern, do not turn the page
into a Mediterranean postcard, and do not invent a coachbuilt history.

## Bugatti

**Visual code.** The horseshoe grille, the EB monogram, two-tone blue and black,
sculptural bodywork, extreme engineering presented as art, and a deliberate
sense of ceremony. Bugatti's presentation is symmetrical, heavy and precise.

**Palette.** Ground `#050607`; Bugatti blue `#0033A0` as a deep hairline or a
small field; ivory type; a restrained red only if the supplied mark carries it.

**Type.** The supplied wordmark. Room title in Cormorant 34, centred and wide;
labels in Inter. The layout is closer to a title page than a catalogue page.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The Bugatti blue
accent stays on the detail page until the room earns its own grammar.

**Detail page — direction.** A central axis. The image sits on the axis,
the model above it, the year below. A horseshoe-shaped negative space is
suggested by the margins, not drawn as a graphic. The page should feel carved,
not decorated.

**Motion.** A 420 ms vertical reveal, `easeOutCubic`: the image opens from the
centre line outward. No spin, no reflection.

**Never.** Do not use a chequered flag, do not fill the background with blue,
and do not claim a speed or a production number.

## Koenigsegg

**Visual code.** Swedish minimalism, exposed carbon, circular/hexagonal
geometry, a ghost-like silver palette, and an engineering culture that presents
extremes without shouting. Koenigsegg's own surfaces are dark, reduced and
almost clinical.

**Palette.** Ground `#050607`; cool silver `#C8C8C8`; a single muted red or
gold only if the supplied mark carries it; ivory type.

**Type.** The supplied mark, tinted ivory when monochrome. Room title in
Cormorant 32; labels in Inter. No decorative Swedish flag.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The cool silver accent
stays on the detail page until Koenigsegg earns a room grammar of its own.

**Detail page — direction.** A near-black page with one wide, low image.
The label sits at the lower left, small. A thin silver line runs the full width
under the image. The page is deliberately under-authored: the car does all the
work.

**Motion.** A 300 ms fade with a 1 px silver line drawing across. No bounce.

**Never.** Do not add a Swedish flag, do not use a bright showroom white, and do
not invent a lap record.

## Pagani

**Visual code.** Horacio Pagani's atelier language: exposed carbon, titanium,
hand-stitched leather, Leonardo da Vinci's Vitruvian discipline, warm bronze and
a jewel-like attention to detail. Pagani presents each car as a made object, not
a product.

**Palette.** Ground `#050607`; warm bronze `#C8B28B`; carbon grey; ivory type. No
bright red field.

**Type.** The supplied wordmark. Room title in Cormorant 34; labels in Inter.
The bronze is a material cue, not a luxury gradient.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The bronze accent stays
on the detail page until the atelier wall is earned.

**Detail page — direction.** Asymmetric: a large image on the right, a
narrow left column with the model, year and a single bronze rule. The left
column is allowed to be almost empty. Below the image, a second image can appear
as a detail study; no invented specification.

**Motion.** A 460 ms fade with the bronze rule drawing down the left gutter. No
glow, no sparkle.

**Never.** Do not use a gold gradient, do not add a "handcrafted" claim the
archive cannot support, and do not turn the page into a jewellery advertisement.

## Rimac

**Visual code.** Electricity, the cravat/necktie motif, Croatian engineering,
cool blue and graphite, sharp surfaces and a forward-leaning posture. Rimac
presents the future as a material fact rather than a science-fiction promise.

**Palette.** Ground `#050607`; electric blue `#0047AB` and a cyan `#00A8E8` only
as thin lines or a small active state; ivory type.

**Type.** The supplied mark. Room title in Cormorant 32; labels in Inter.
Technical captions stay in Inter and never invent a number.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The electric-blue
accent stays on the detail page until Rimac earns a room grammar of its own.
The archive's `Nevera R` folder duplicates the `Nevera` photographs byte for
byte, so the room hangs the Nevera alone; do not offer the duplicate as a
second automobile.

**Detail page — direction.** A wide image with a cool blue thread that
runs from the label to the edge. The page uses a strict left alignment and a
large empty right margin. If a real battery or power figure ever enters the
contract, it is a new, reviewed field; until then the page says nothing.

**Motion.** A 320 ms line draw from left to right, then the image fades in. No
pulse, no electric arc.

**Never.** Do not use a lightning-bolt pattern, do not fill the room with cyan,
and do not invent a range or a charge time.

## Gordon Murray Automotive

**Visual code.** Gordon Murray's fan car heritage, lightweight engineering,
Oxfordshire craftsmanship, technical drawings, a restrained British palette and
an almost academic obsession with mass. GMA presents the car as a solved
engineering problem.

**Palette.** Ground `#050607`; ivory; a cool graphite; a single muted gold only
if the supplied mark carries it. No racing green field.

**Type.** The supplied mark, tinted ivory when monochrome. Room title in
Cormorant 30; labels in Inter. Technical notes, when real, use Inter 12.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The graphite accent
stays on the detail page until the blueprint room is earned.

**Detail page — direction.** A blueprint layout: a wide image at the
top, a thin rule, then a narrow column of real labels. The fan motif is
suggested by a circle of hairlines behind the title, never drawn as a literal
fan. The page is precise and unemotional.

**Motion.** A 360 ms reveal from the centre line, `easeOutCubic`. No rotation.

**Never.** Do not add a fan illustration, do not invent a weight or a
power figure, and do not turn the page into a motorsport poster.

## Apollo Automobil

**Visual code.** Aggressive German engineering, a black-and-red palette, sharp
arrow-like forms, a low and wide stance, and a deliberate air of rebellion.
Apollo presents the car as a weapon rather than a luxury object.

**Palette.** Ground `#050607`; a single red or warm accent from the supplied
mark; carbon black; ivory type.

**Type.** The supplied mark. Room title in Cormorant 32; labels in Inter. No
italic.

**Room grammar — The Salon (today).** The shared Salon hangs full-width
landscape plates at the gutter with a hairline label row. The red accent stays on
the detail page until Apollo earns a room grammar of its own.

**Detail page — direction.** A wide, low image that bleeds to the right
edge, with the label on the left. A sharp diagonal margin cuts the empty field.
The page is asymmetric and tense.

**Motion.** A 320 ms diagonal wipe from the right. No flicker.

**Never.** Do not add a flame or a weapon graphic, do not use a red background,
and do not invent a Nürburgring time.

## Czinger

**Visual code.** Additive manufacturing, generative design, Los Angeles,
parametric lattices, silver and black, a technical and futuristic posture.
Czinger presents the car as a printed structure rather than a traditional
coachbuilt object.

**Palette.** Ground `#050607`; silver `#C8C8C8`; graphite; a single cool accent
from the supplied mark; ivory type.

**Type.** The supplied mark. Room title in Cormorant 30; labels in Inter.
Technical captions only when real.

**Room grammar — The Crest.** A centred mark, the name and one honest line. The
mark sits on a faint grid of hairlines, suggesting a build plate without
becoming a graphic.

**Detail page — direction.** A large image on a dark field, with a
parametric lattice drawn only as 1 px hairlines in the margin. The label is
small and technical. No fake mesh over the car.

**Motion.** A 300 ms fade with a lattice line drawing in. No morphing.

**Never.** Do not cover the car with a generated mesh, do not invent a print
time or a weight, and do not call the car "3D-printed" in the UI unless that is
a verified archive fact.

## De Tomaso

**Visual code.** Modena, the Pantera era, Italian-American muscle, a low wedge,
warm reds and blacks, and a sense of 1970s glamour. De Tomaso presents itself as
a comeback with a strong heritage.

**Palette.** Ground `#050607`; warm red `#8E1B2E` or the supplied mark's colour;
ivory; a muted gold only as a hairline.

**Type.** The supplied mark. Room title in Cormorant 34; labels in Inter. The
room can carry a little more warmth than the others.

**Room grammar — The Crest.** A centred mark, the name and one honest line. A
single warm hairline under the name.

**Detail page — direction.** A wide, low image with a warm red rule and
a left-aligned label. The page is more cinematic than technical: one large
plate, a short line, then the next plate.

**Motion.** A 380 ms fade with a slight upward drift, 8 px only. No retro
film-grain effect.

**Never.** Do not use a checkered racing stripe, do not invent a heritage
model, and do not turn the page into a 1970s poster.

## Hennessey

**Visual code.** Texas, straight-line speed, the long-tail silhouette, a bold
wordmark, black/red/white, and a confident, almost outlaw tone. Hennessey
presents the car as a event.

**Palette.** Ground `#050607`; red `#74161C` as a hairline; ivory; a small white
accent from the supplied mark. No stars-and-stripes pattern.

**Type.** The supplied wordmark, tinted ivory when monochrome. Room title in
Cormorant 32; labels in Inter. The room is allowed a little more scale than the
European crest rooms.

**Room grammar — The Crest.** A centred mark, the name and one honest line. A
single red hairline sits under the mark, like a start line.

**Detail page — direction.** A very wide image, almost panoramic, with
the label at the lower left. The empty field above the image is large. The page
reads as a runway, not a catalogue.

**Motion.** A 300 ms reveal from the left, `easeOutCubic`. No speed lines.

**Never.** Do not add a flag, do not invent a top-speed figure, and do not use
a flame or a tyre-smoke effect.

## Pininfarina

**Visual code.** The Italian design house, architectural proportions, a cool
blue palette, clean surfaces and the language of "PURA" — purity, reduction and
sculpture. Pininfarina presents the car as a designed object with a lineage in
industrial design.

**Palette.** Ground `#050607`; Pininfarina blue `#003B71` or the supplied mark's
blue; ivory; a quiet silver. No red field.

**Type.** The supplied mark. Room title in Cormorant 32; labels in Inter. The
room is clean and architectural.

**Room grammar — The Crest.** A centred mark, the name and one honest line. The
crest sits in a large field of air; a single blue hairline runs under the name.

**Detail page — direction.** A wide image with generous margins, a
left-aligned label, and a blue rule that continues past the image into the
gutter. The page is almost a poster, but the type stays small and factual.

**Motion.** A 420 ms fade with a line that draws from the image into the
margin. No 3D rotation.

**Never.** Do not add a sketch or a wireframe that is not in the archive, do not
call the car "a sculpture" in the UI, and do not invent a coachbuilding history.

## Zenvo

**Visual code.** Danish engineering, carbon, a low and aggressive silhouette, a
cool Nordic palette, and a small-batch, slightly mysterious presence. Zenvo
presents itself as a specialist object rather than a mainstream supercar.

**Palette.** Ground `#050607`; the supplied mark's warm red/orange only as a
hairline; carbon grey; ivory type.

**Type.** The supplied wordmark. Room title in Cormorant 30; labels in Inter.
The room is quiet and cool.

**Room grammar — The Crest.** A centred mark, the name and one honest line. A
single cold hairline sits under the mark. The room is among the darkest in the
house.

**Detail page — direction.** A tall image off-centre, a small label in
the left margin, and a hairline that runs the full height of the page. The
empty space is as important as the car.

**Motion.** A 360 ms fade with a vertical line drawing down. No aurora or
northern-lights effect.

**Never.** Do not use a Danish flag, do not add a "Viking" motif, and do not
invent a production number.

## Implementing a room

1. Read the marque's row in `lib/data/exhibition.dart`. If `works` is empty, the
   room must use `RoomGrammar.crest` and the waiting line. Do not add a
   photograph from another marque.
2. Pick the grammar from the brand section above. The five implemented grammars
   are `grid`, `wedge`, `archive`, `salon` and `crest`; a new grammar is a
   design change, not a data change. A marque with real works but no bespoke
   grammar hangs on `salon`.
3. Use the shared label widget and the shared detail room. A marque may change
   the hanging, the accent hairline and the reveal, not the label, the price
   rule or the invitation.
4. Keep the detail page to a cover, model + year, the supplied note when one
   exists, a second plate and one enquiry. If the archive later holds a real
   specification or price, add it as a reviewed contract change; never fill the
   space with a plausible number.
5. Add a widget test for the room key, the grammar and the absence of invented
   content. Add the asset path to `test/asset_paths_test.dart` via the existing
   scan.

## Review checklist

- [ ] Does the room look like this marque without using its logo as wallpaper?
- [ ] Is the accent limited to a hairline or a small state?
- [ ] Does the grammar stay distinct from the other rooms?
- [ ] Does the page show only what the archive holds?
- [ ] Is the detail page still a gallery wall, not a product page?
- [ ] Does the motion finish, and does it stay inside 240–520 ms?
- [ ] Does the room work with the nav hidden and with `SafeArea` on a notched
      device?
