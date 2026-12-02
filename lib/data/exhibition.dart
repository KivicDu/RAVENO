/// The collection as a house of marques, not an inventory.
///
/// Three tiers share one ground: Supercars, Hypercars and Boutique. A marque
/// with photography gets its own hung room; a marque that only has a crest in
/// the archive gets a quiet room waiting for its works. Nothing here invents a
/// model, a specification or a price.
enum MarqueTier { supercar, hypercar, boutique }

enum RoomGrammar {
  /// Ferrari: a horizontal grid along a single pit-lane line.
  grid,

  /// Lamborghini: tall blades stepping down and to the right.
  wedge,

  /// Porsche: one small, symmetrical column in a lot of air.
  archive,

  /// A crest on the wall. The room exists; its works are not in the archive.
  crest,
}

class Work {
  const Work({required this.model, required this.year, required this.image});

  final String model;
  final String year;
  final String image;

  String get label => '$model, $year';
}

class Marque {
  const Marque({
    required this.name,
    required this.slug,
    required this.tier,
    required this.logo,
    required this.line,
    required this.grammar,
    this.doorImage,
    this.preserveLogoColor = false,
    this.works = const <Work>[],
  });

  /// How the name appears on a door and on the wall.
  final String name;

  /// Stable identifier used for keys and routes.
  final String slug;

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

  bool get hasWorks => works.isNotEmpty;

  String get tierLabel => switch (tier) {
    MarqueTier.supercar => 'SUPERCARS',
    MarqueTier.hypercar => 'HYPERCARS',
    MarqueTier.boutique => 'BOUTIQUE',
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
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Ferrari/ferrari-logo-2002.png',
    preserveLogoColor: true,
    doorImage: 'assets/cars/Ferrari/Ferrari 12cilindri/imgs/ferrari-12cilindri-aerodynamics-intro-mob-new.png',
    line: 'Maranello builds its road cars from the racetrack outward.',
    grammar: RoomGrammar.grid,
    works: [
      Work(
        model: '12Cilindri',
        year: '2024',
        image: 'assets/cars/Ferrari/Ferrari 12cilindri/imgs/ferrari-12cilindri-aerodynamics-underbody-desk.png',
      ),
      Work(
        model: '296 GTS',
        year: '2022',
        image: 'assets/cars/Ferrari/Ferrari 296 GTS/imgs/ferrari-296-gts-aerodynamics-cover-desk.jpeg',
      ),
      Work(
        model: 'Daytona SP3',
        year: '2022',
        image: 'assets/cars/Ferrari/Ferrari Daytona SP3/imgs/ferrari-daytona-sp3-engine-focus-new.jpeg',
      ),
      Work(
        model: 'SF90 Stradale',
        year: '2019',
        image: 'assets/cars/Ferrari/Ferrari SF90 Stradale/imgs/5cee65588d87af0adcbec4de-mobile-hotspot-design-open.png',
      ),
    ],
  ),
  Marque(
    name: 'Lamborghini',
    slug: 'lamborghini',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Lamborghini/lamborghini-logo-1998.png',
    preserveLogoColor: true,
    doorImage: 'assets/cars/Lamborghini/Revuelto/imgs/gallery1-mobile.jpg',
    line: 'Sant’Agata answers with geometry, patience, and a refusal of the expected line.',
    grammar: RoomGrammar.wedge,
    works: [
      Work(
        model: 'Revuelto',
        year: '2023',
        image: 'assets/cars/Lamborghini/Revuelto/imgs/gallery1-mobile.jpg',
      ),
      Work(
        model: 'Temerario',
        year: '2024',
        image: 'assets/cars/Lamborghini/Temerario/imgs/gallery3-mobile.jpg',
      ),
    ],
  ),
  Marque(
    name: 'Porsche',
    slug: 'porsche',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Porsche/porsche-logo-2014.png',
    preserveLogoColor: true,
    doorImage: 'assets/images/porsche_exterior.jpg',
    line: 'Stuttgart’s discipline: one silhouette, refined for sixty years.',
    grammar: RoomGrammar.archive,
    works: [
      Work(
        model: '911 GT3 Touring',
        year: '2023',
        image: 'assets/images/porsche_exterior.jpg',
      ),
      Work(
        model: '911 GT3 Touring',
        year: '2023',
        image: 'assets/images/porsche_interior.jpg',
      ),
      Work(
        model: '911 GT3 Touring',
        year: '2023',
        image: 'assets/images/porsche_3d.jpg',
      ),
    ],
  ),
  Marque(
    name: 'McLaren',
    slug: 'mclaren',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/McLaren/mclaren-logo-2018.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Aston Martin',
    slug: 'aston-martin',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Aston Martin/aston-martin-logo-1987.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Maserati',
    slug: 'maserati',
    tier: MarqueTier.supercar,
    logo: 'assets/logos/SuperCar/Maserati/maserati-logo-2020.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),

  // Hypercars — five doors on the second landing.
  Marque(
    name: 'Bugatti',
    slug: 'bugatti',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Bugatti/bugatti-logo-2022.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Koenigsegg',
    slug: 'koenigsegg',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Pagani',
    slug: 'pagani',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Pagani/pagani-logo-2005.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Rimac',
    slug: 'rimac',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Rimac/rimac-logo-2018.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Gordon Murray Automotive',
    slug: 'gordon-murray',
    tier: MarqueTier.hypercar,
    logo: 'assets/logos/HyperCar/Gordon Murray Automotive/gma-logo-2017.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),

  // Boutique — six doors held privately. The UI opens them all; access is a
  // backend decision and does not belong in this client.
  Marque(
    name: 'Apollo Automobil',
    slug: 'apollo',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Apollo Automobil/apollo-logo-2016.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Czinger',
    slug: 'czinger',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Czinger/czinger-logo-2019.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'De Tomaso',
    slug: 'de-tomaso',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/De Tomaso/de-tomaso-logo-2022.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Hennessey',
    slug: 'hennessey',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Hennessey/hennessey-logo-2021.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Pininfarina',
    slug: 'pininfarina',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Pininfarina/pininfarina-logo-2020.png',
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
  Marque(
    name: 'Zenvo',
    slug: 'zenvo',
    tier: MarqueTier.boutique,
    logo: 'assets/logos/Boutique/Zenvo/zenvo-logo-2009.png',
    preserveLogoColor: true,
    line: _waitingLine,
    grammar: RoomGrammar.crest,
  ),
];

/// Doors in the order they hang on a landing.
List<Marque> marquesIn(MarqueTier tier) =>
    marques.where((marque) => marque.tier == tier).toList();

/// Stable tier order for headers and the index.
const tiers = <MarqueTier>[
  MarqueTier.supercar,
  MarqueTier.hypercar,
  MarqueTier.boutique,
];
