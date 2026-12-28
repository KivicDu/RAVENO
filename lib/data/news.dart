/// The editorial desk at the end of Home.
///
/// A quiet showroom bulletin: a headline, a representative archive plate and a
/// date. No invented specifications, prices or market figures.
class DeskStory {
  const DeskStory({
    required this.label,
    required this.title,
    this.image,
    this.date,
  });

  /// The marque or house name shown beside the headline.
  final String label;
  final String title;
  final String? image;
  final String? date;
}

/// One lead and three briefs. Representative archive plates, not press shots.
/// Keep the copy to a headline: no invented specifications, prices or figures.
const deskStories = <DeskStory>[
  DeskStory(
    label: 'McLaren',
    title: 'A lighter hybrid successor takes shape',
    image: 'assets/collections/mclaren.jpg',
    date: '2 December 2026',
  ),
  DeskStory(
    label: 'Jaguar',
    title: 'The Type 02 points to an electric grand tourer',
    image: 'assets/collections/aston_martin.jpg',
    date: '1 December 2026',
  ),
  DeskStory(
    label: 'Porsche',
    title: 'Electric performance finds its own language',
    image: 'assets/collections/porsche.jpg',
    date: '2 December 2026',
  ),
  DeskStory(
    label: 'Ferrari',
    title: 'The 296 Speciale wins Best Driver’s Car',
    image: 'assets/collections/ferrari-door.jpg',
    date: '2 December 2026',
  ),
];
