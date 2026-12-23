/// The collection as a house of marques, not an inventory.
///
/// Three tiers share one ground: Supercars, Hypercars and Boutique. A marque
/// with photography gets its own hung room; a marque that only has a crest in
/// the archive gets a quiet room waiting for its works. Nothing here invents a
/// model, a specification, a price or a description: every note below is
/// supplied copy from the marque's own archive.
enum MarqueTier { supercar, hypercar, boutique }

enum RoomGrammar {
  /// Ferrari: a horizontal grid along a single pit-lane line.
  grid,

  /// Lamborghini: tall blades stepping down and to the right.
  wedge,

  /// Porsche: one small, symmetrical column in a lot of air.
  archive,

  /// A quiet two-column constellation used by the other hung rooms until a
  /// marque earns a grammar of its own.
  salon,

  /// A crest on the wall. The room exists; its works are not in the archive.
  crest,
}

/// One automobile in a room. The two photographs are the curated plates in
/// `assets/collections/cars`; the archive originals stay untouched.
class Work {
  const Work({
    required this.model,
    required this.year,
    required this.slug,
    this.note,
    this.id,
    this.coverUrl,
    this.plateUrl,
  });

  /// The server's identifier, when the work came from the API. Opaque: never
  /// parsed. Bundled works have none and are keyed by [slug].
  final String? id;

  /// Absolute URLs the API returned; null for the bundled plates.
  final String? coverUrl;
  final String? plateUrl;

  /// What Saved and enquiries refer to: the server id, else the slug.
  String get key => id ?? slug;

  /// The name on the label, exactly as the marque writes it.
  final String model;

  final String year;

  /// Stable identifier for keys and for the curated plate filenames.
  final String slug;

  /// Supplied copy, used only where a real sentence exists. Never filler.
  final String? note;

  String get label => '$model, $year';

  /// The cinematic plate: full-bleed on the detail cover and on the wall.
  String get cover => coverUrl ?? 'assets/collections/cars/$slug-1.jpg';

  /// The second study, shown below the cover on the detail page.
  String get plate => plateUrl ?? 'assets/collections/cars/$slug-2.jpg';
}

/// The house hairline, used where a marque has no colour of its own.
const houseAccent = 0x1FF1EDE4;

class Marque {
  const Marque({
    required this.name,
    required this.slug,
    required this.country,
    required this.tier,
    required this.logo,
    required this.line,
    required this.grammar,
    this.doorImage,
    this.preserveLogoColor = false,
    this.works = const <Work>[],
    this.accent = houseAccent,
  });

  /// How the name appears on a door and on the wall.
  final String name;

  /// Stable identifier used for keys and routes.
  final String slug;

  /// The marque's home country. Kept as data so detail pages do not have to
  /// hard-code a nationality in the UI.
  final String country;

  final MarqueTier tier;
  final String logo;

  /// Coloured crests keep their supplied palette; monochrome marks are tinted
  /// ivory so they survive the dark wall.
  final bool preserveLogoColor;

  /// The sliver seen through this marque's door in the vestibule. Absent when
  /// the archive holds only a crest.
  final String? doorImage;

  /// One sentence at the entrance. For a waiting room it says so plainly.
  final String line;

  final RoomGrammar grammar;
  final List<Work> works;

  /// A single brand hairline on the detail page. Never a field or a wash.
  final int accent;

  bool get hasWorks => works.isNotEmpty;

  String get tierLabel => switch (tier) {
    MarqueTier.supercar => 'SUPERCARS',
    MarqueTier.hypercar => 'HYPERCARS',
    MarqueTier.boutique => 'PRIVATE',
  };

  String get tierNote => switch (tier) {
    MarqueTier.supercar => 'The road car, distilled.',
    MarqueTier.hypercar => 'Engineering as sculpture.',
    MarqueTier.boutique => 'Held for a small circle.',
  };
}

const _waitingLine = 'The archive for this marque is in preparation.';

const marques = <Marque>[
  // Supercars — six doors on the first landing.
  Marque(
    name: 'Ferrari',
    slug: 'ferrari',
    country: 'Italy',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Ferrari/ferrari-logo-2002.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/ferrari-door.jpg',
    line: 'The best Ferrari ever made is the next one.',
    grammar: RoomGrammar.grid,
    accent: 0xFF3A1114,
    works: [
      Work(model: '12Cilindri', year: '2024', slug: 'ferrari-12cilindri'),
      Work(model: '296 GTB', year: '2022', slug: 'ferrari-296-gtb'),
      Work(model: 'F8 Tributo', year: '2019', slug: 'ferrari-f8-tributo'),
      Work(model: 'SF90 Stradale', year: '2019', slug: 'ferrari-sf90-stradale'),
    ],
  ),
  Marque(
    name: 'Lamborghini',
    slug: 'lamborghini',
    country: 'Italy',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Lamborghini/lamborghini-logo-1998.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/lamborghini.jpg',
    line: 'Expect the Unexpected',
    grammar: RoomGrammar.wedge,
    accent: 0xFFC8B28B,
    works: [
      Work(model: 'Revuelto', year: '2023', slug: 'lamborghini-revuelto'),
      Work(model: 'Temerario', year: '2024', slug: 'lamborghini-temerario'),
      Work(model: 'Huracán STO', year: '2021', slug: 'lamborghini-huracan-sto'),
      Work(
        model: 'Veneno',
        year: '2013',
        slug: 'lamborghini-veneno',
        note: 'The ultimate racing prototype for the road.',
      ),
    ],
  ),
  Marque(
    name: 'Porsche',
    slug: 'porsche',
    country: 'Germany',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Porsche/porsche-logo-2014.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/porsche.jpg',
    line: 'There is no substitute.',
    grammar: RoomGrammar.archive,
    accent: 0xFF9AA0A0,
    works: [
      Work(
        model: '911 GT3 RS',
        year: '2022',
        slug: 'porsche-911-gt3-rs',
        note:
            'The 911 GT3 RS in top form. With increased race track performance '
            '– thanks to radical downforce and intelligent lightweight '
            'construction.',
      ),
      Work(
        model: '911 Turbo S',
        year: '2020',
        slug: 'porsche-911-turbo-s',
        note:
            'One of a kind. Experience the perfect symbiosis of breathtaking '
            'performance and sporty elegance at the wheel of the new 911 '
            'Turbo S.',
      ),
    ],
  ),
  Marque(
    name: 'McLaren',
    slug: 'mclaren',
    country: 'United Kingdom',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/McLaren/mclaren-logo-2018.png',
    doorImage: 'assets/collections/mclaren.jpg',
    line: 'Fearlessly forward. The pursuit of better.',
    grammar: RoomGrammar.salon,
    accent: 0xFFD26100,
    works: [
      Work(
        model: '750S',
        year: '2023',
        slug: 'mclaren-750s',
        note:
            'Explore the McLaren 750S, with 750PS, a 4.0-litre twin-turbo V8, '
            'lightweight construction and an intensely connected driving '
            'experience.',
      ),
      Work(model: 'Artura', year: '2022', slug: 'mclaren-artura'),
      Work(model: '765LT', year: '2020', slug: 'mclaren-765lt'),
      Work(
        model: 'F1',
        year: '1992',
        slug: 'mclaren-f1',
        note:
            'Discover the story of the legendary McLaren F1 - a technological '
            'masterpiece and the finest sports car of its generation.',
      ),
    ],
  ),
  Marque(
    name: 'Aston Martin',
    slug: 'aston-martin',
    country: 'United Kingdom',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Aston Martin/aston-martin-logo-1987.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/aston_martin.jpg',
    line: 'Power, Beauty and Soul.',
    grammar: RoomGrammar.salon,
    accent: 0xFF004225,
    works: [
      Work(model: 'DB12', year: '2023', slug: 'aston-martin-db12'),
      Work(model: 'Vanquish', year: '2024', slug: 'aston-martin-vanquish'),
      Work(model: 'Vantage', year: '2024', slug: 'aston-martin-vantage'),
      Work(
        model: 'One-77',
        year: '2009',
        slug: 'aston-martin-one-77',
        note:
            'The most exclusive Aston Martin of the ‘Gaydon era’, One-77, was '
            'limited to 77 unique examples.',
      ),
    ],
  ),
  Marque(
    name: 'Maserati',
    slug: 'maserati',
    country: 'Italy',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Maserati/maserati-logo-2020.png',
    doorImage: 'assets/collections/maserati.jpg',
    line: 'Luxury, Every Day',
    grammar: RoomGrammar.salon,
    accent: 0xFF003B71,
    works: [
      Work(
        model: 'MC20',
        year: '2020',
        slug: 'maserati-mc20',
        note:
            "Maserati MC20: the supercar interpreting the Trident's DNA through "
            'sportiness.',
      ),
      Work(
        model: 'GT2 Stradale',
        year: '2024',
        slug: 'maserati-gt2-stradale',
        note: 'Born on the track, built for the road.',
      ),
      Work(model: 'MC12', year: '2004', slug: 'maserati-mc12'),
    ],
  ),

  // Hypercars — five doors on the second landing.
  Marque(
    name: 'Bugatti',
    slug: 'bugatti',
    country: 'France',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Bugatti/bugatti-logo-2022.png',
    doorImage: 'assets/collections/bugatti.jpg',
    line: 'If comparable, it is no longer Bugatti',
    grammar: RoomGrammar.salon,
    accent: 0xFF0033A0,
    works: [
      Work(model: 'Tourbillon', year: '2024', slug: 'bugatti-tourbillon'),
      Work(
        model: 'Chiron',
        year: '2016',
        slug: 'bugatti-chiron',
        note:
            'Breaking new barriers and dimensions through a modern '
            "reinterpretation of BUGATTI'S iconic history.",
      ),
      Work(model: 'W16 Mistral', year: '2022', slug: 'bugatti-w16-mistral'),
      Work(
        model: 'La Voiture Noire',
        year: '2019',
        slug: 'bugatti-la-voiture-noire',
        note: 'A one-of-a-kind homage to the long-lost Type 57 SC ATLANTIC.',
      ),
      Work(
        model: 'Centodieci',
        year: '2022',
        slug: 'bugatti-centodieci',
        note:
            'Ten limited-edition tributes to the supercar of the 1990s—the EB '
            '110.',
      ),
    ],
  ),
  Marque(
    name: 'Koenigsegg',
    slug: 'koenigsegg',
    country: 'Sweden',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png',
    doorImage: 'assets/collections/koenigsegg.jpg',
    line: 'No compromises. No fear of failure.',
    grammar: RoomGrammar.salon,
    accent: 0xFFC8C8C8,
    works: [
      Work(model: 'CC850', year: '2022', slug: 'koenigsegg-cc850'),
      Work(model: 'Gemera', year: '2023', slug: 'koenigsegg-gemera'),
      Work(
        model: 'Jesko Attack',
        year: '2021',
        slug: 'koenigsegg-jesko-attack',
      ),
      Work(model: 'One:1', year: '2014', slug: 'koenigsegg-one-1'),
      Work(
        model: 'CCXR Trevita',
        year: '2009',
        slug: 'koenigsegg-ccxr-trevita',
      ),
    ],
  ),
  Marque(
    name: 'Pagani',
    slug: 'pagani',
    country: 'Italy',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Pagani/pagani-logo-2005.png',
    doorImage: 'assets/collections/pagani.jpg',
    line: 'Knowledge is the daughter of experience',
    grammar: RoomGrammar.salon,
    accent: 0xFFC8B28B,
    works: [
      Work(model: 'Utopia', year: '2022', slug: 'pagani-utopia'),
      Work(model: 'Huayra R', year: '2021', slug: 'pagani-huayra-r'),
      Work(model: 'Zonda Cinque', year: '2009', slug: 'pagani-zonda-cinque'),
      Work(
        model: 'Zonda HP Barchetta',
        year: '2017',
        slug: 'pagani-zonda-hp-barchetta',
      ),
    ],
  ),
  Marque(
    name: 'Rimac',
    slug: 'rimac',
    country: 'Croatia',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Rimac/rimac-logo-2018.png',
    doorImage: 'assets/collections/rimac.jpg',
    line: 'Forging the future, faster.',
    grammar: RoomGrammar.salon,
    accent: 0xFF00A8E8,
    works: [Work(model: 'Nevera', year: '2021', slug: 'rimac-nevera')],
  ),
  Marque(
    name: 'Gordon Murray Automotive',
    slug: 'gordon-murray',
    country: 'United Kingdom',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Gordon Murray Automotive/gma-logo-2017.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/gma.jpg',
    line: 'Driving Perfection',
    grammar: RoomGrammar.salon,
    accent: 0xFF8A8F94,
    works: [
      Work(
        model: 'T.50',
        year: '2020',
        slug: 'gma-t50',
        note:
            'A 663 bhp naturally aspirated V12 supercar with a revolutionary '
            'rear-mounted fan system. 997 kg. 100 units worldwide.',
      ),
      Work(model: 'T.33', year: '2022', slug: 'gma-t33'),
    ],
  ),

  // Boutique — six doors held privately. The client mirrors a server-owned
  // access flag; a public account never sees this landing.
  Marque(
    name: 'Apollo Automobil',
    slug: 'apollo',
    country: 'Germany',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Apollo Automobil/apollo-logo-2016.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/apollo.jpg',
    line: 'Rebellious German Engineering',
    grammar: RoomGrammar.salon,
    accent: 0xFF8E1B2E,
    works: [Work(model: 'Intensa Emozione', year: '2017', slug: 'apollo-ie')],
  ),
  Marque(
    name: 'Czinger',
    slug: 'czinger',
    country: 'United States',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Czinger/czinger-logo-2019.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/czinger.jpg',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'De Tomaso',
    slug: 'de-tomaso',
    country: 'Italy',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/De Tomaso/de-tomaso-logo-2022.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/detomaso.jpg',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Hennessey',
    slug: 'hennessey',
    country: 'United States',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Hennessey/hennessey-logo-2021.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/hennessey.jpg',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Pininfarina',
    slug: 'pininfarina',
    country: 'Italy',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Pininfarina/pininfarina-logo-2020.png',
    doorImage: 'assets/collections/pininfarina.jpg',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Zenvo',
    slug: 'zenvo',
    country: 'Denmark',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Zenvo/zenvo-logo-2009.png',
    preserveLogoColor: true,
    doorImage: 'assets/collections/zenvo-door.jpg',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
];

/// Doors in the order they hang on a landing.
List<Marque> marquesIn(MarqueTier tier) =>
    marques.where((marque) => marque.tier == tier).toList();

/// The vestibule and the index share one order: the open collection A–Z, then
/// the private landing A–Z. Tier stays on the record; it no longer labels the
/// wall above the open collection.
List<Marque> alphabeticalMarques({
  bool boutique = false,
  List<Marque> from = marques,
}) {
  final result = from
      .where((marque) => (marque.tier == MarqueTier.boutique) == boutique)
      .toList();
  result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return result;
}

/// Stable tier order for filtering and access. The Collection and Index order
/// the open collection alphabetically; only Boutique keeps a heading.
const tiers = <MarqueTier>[
  MarqueTier.supercar,
  MarqueTier.hypercar,
  MarqueTier.boutique,
];
