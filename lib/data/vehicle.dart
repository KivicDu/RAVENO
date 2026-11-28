/// Illustrative inventory taken from the design. Replace with real data later.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.marque,
    required this.model,
    required this.year,
    required this.colour,
    required this.summary,
    required this.mileageLabel,
    required this.mileage,
    required this.transmission,
    required this.heroImage,
    required this.threeDImage,
    required this.gallery,
    required this.categories,
    this.mileageKm,
  });

  final String id;
  final String marque;
  final String model;
  final int year;
  final String colour;

  /// One line shown on vehicle cards.
  final String summary;
  final String mileageLabel;
  final String mileage;

  /// Null when the mileage has not been supplied.
  final int? mileageKm;
  final String transmission;
  final String heroImage;
  final String threeDImage;
  final List<GalleryShot> gallery;
  final Set<String> categories;

  String get fullName => '$marque $model';
}

class GalleryShot {
  const GalleryShot({
    required this.view,
    required this.image,
    required this.caption,
  });

  final String view;
  final String image;
  final String caption;
}

const _images = 'assets/images';

const porsche = Vehicle(
  id: 'porsche-911-gt3-touring',
  marque: 'Porsche',
  model: '911 GT3 Touring',
  year: 2023,
  colour: 'GT Silver Metallic',
  summary: '2023 · 3,200 km · Manual',
  mileageLabel: 'Mileage · example',
  mileage: '3,200 km',
  mileageKm: 3200,
  transmission: '6-speed manual',
  heroImage: '$_images/porsche_exterior.jpg',
  threeDImage: '$_images/porsche_3d.jpg',
  gallery: [
    GalleryShot(
      view: 'Exterior',
      image: '$_images/porsche_exterior.jpg',
      caption: 'The purity of the silhouette.',
    ),
    GalleryShot(
      view: 'Interior',
      image: '$_images/porsche_interior.jpg',
      caption: 'An intimate connection.',
    ),
  ],
  categories: {'Supercars', 'Pre-owned'},
);

const ferrari = Vehicle(
  id: 'ferrari-550-maranello',
  marque: 'Ferrari',
  model: '550 Maranello',
  year: 2001,
  colour: 'Burgundy',
  summary: '2001 · Mileage to be confirmed',
  mileageLabel: 'Mileage',
  mileage: 'Not supplied',
  transmission: '6-speed manual',
  heroImage: '$_images/ferrari_exterior.jpg',
  threeDImage: '$_images/ferrari_3d.jpg',
  gallery: [
    GalleryShot(
      view: 'Exterior',
      image: '$_images/ferrari_exterior.jpg',
      caption: 'The purity of the silhouette.',
    ),
  ],
  categories: {'Grand Tourers', 'Collectibles'},
);

const vehicles = [porsche, ferrari];

const categories = [
  'All vehicles',
  'Supercars',
  'Hypercars',
  'Grand Tourers',
  'Collectibles',
  'Rare editions',
  'Pre-owned',
];
