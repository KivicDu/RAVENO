/// The collection as three rooms rather than an inventory.
///
/// Each wing carries only what a wall needs: the marque, its emblem, one
/// curatorial line and the works themselves. No price, mileage or specification
/// is invented here — the archive does not yet hold them.
enum RoomGrammar {
  /// Ferrari: a horizontal grid along a single pit-lane line.
  grid,

  /// Lamborghini: tall blades stepping down and to the right.
  wedge,

  /// Porsche: one small, symmetrical column in a lot of air.
  archive,
}

class Work {
  const Work({required this.model, required this.year, required this.image});

  final String model;
  final String year;
  final String image;

  String get label => '$model, $year';
}

class Wing {
  const Wing({
    required this.name,
    required this.logo,
    required this.preserveLogoColor,
    required this.doorImage,
    required this.line,
    required this.grammar,
    required this.works,
  });

  final String name;
  final String logo;

  /// Coloured crests keep their supplied palette; monochrome marks are tinted
  /// ivory so they survive the dark wall.
  final bool preserveLogoColor;

  /// The sliver seen through this wing's door in the vestibule.
  final String doorImage;

  /// One quiet sentence at the entrance. It carries the story; the labels
  /// below carry only the object.
  final String line;

  final RoomGrammar grammar;
  final List<Work> works;
}

const wings = <Wing>[
  Wing(
    name: 'Ferrari',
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
  Wing(
    name: 'Lamborghini',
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
  Wing(
    name: 'Porsche',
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
];
