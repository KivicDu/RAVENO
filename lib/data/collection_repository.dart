import '../api/api_client.dart';
import 'exhibition.dart';

/// Reads the collection from the API into the existing [Marque] and [Work]
/// classes, so every room keeps drawing from one shape of data.
///
/// The server decides what this account may see: a public account receives no
/// Boutique wings at all, so nothing here filters by access.
class CollectionRepository {
  const CollectionRepository(this._api);

  final ApiClient _api;

  /// `GET /wings`, then every page of `GET /works`, grouped by wing in the
  /// server's order.
  Future<List<Marque>> load() async {
    final wings = _items(await _api.get('/wings'));

    final works = <Map<String, dynamic>>[];
    String? cursor;
    do {
      final page = await _api.get(
        '/works',
        query: {'limit': '100', 'cursor': ?cursor},
      );
      works.addAll(_items(page));
      cursor = page is Map<String, dynamic> && page['nextCursor'] is String
          ? page['nextCursor'] as String
          : null;
    } while (cursor != null);

    final byWing = <String, List<Map<String, dynamic>>>{};
    for (final work in works) {
      final slug = work['wingSlug'];
      if (slug is String) (byWing[slug] ??= []).add(work);
    }
    for (final list in byWing.values) {
      list.sort((a, b) => _int(a['position']).compareTo(_int(b['position'])));
    }

    return [
      for (final wing in wings)
        marqueFromJson(wing, byWing[wing['slug']] ?? const []),
    ];
  }

  static List<Map<String, dynamic>> _items(Object? body) {
    if (body is Map<String, dynamic> && body['items'] is List) {
      return (body['items'] as List).whereType<Map<String, dynamic>>().toList();
    }
    throw const ApiUnavailable('A list was not in the contract shape.');
  }
}

int _int(Object? value) => value is int ? value : 0;

String _string(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

/// One wing and its works, as the rooms expect them.
Marque marqueFromJson(
  Map<String, dynamic> wing,
  List<Map<String, dynamic>> works,
) {
  final accent = _accent(wing['accent']);
  return Marque(
    name: _string(wing['name']),
    slug: _string(wing['slug']),
    country: _string(wing['country']),
    tier: _tier(wing['tier']),
    logo: _string(wing['logoUrl']),
    preserveLogoColor: wing['logoHasColour'] == true,
    doorImage: wing['doorImageUrl'] is String
        ? wing['doorImageUrl'] as String
        : null,
    line: _string(wing['line']),
    grammar: _grammar(wing['grammar']),
    works: [for (final work in works) workFromJson(work)],
    accent: accent ?? houseAccent,
  );
}

Work workFromJson(Map<String, dynamic> work) {
  final year = work['year'];
  return Work(
    id: _string(work['id']),
    slug: _string(work['slug'], _string(work['id'])),
    model: _string(work['model']),
    year: year is int ? '$year' : _string(year),
    note: work['note'] is String ? work['note'] as String : null,
    coverUrl: _string(work['imageUrl']),
    plateUrl: work['plateUrl'] is String ? work['plateUrl'] as String : null,
  );
}

MarqueTier _tier(Object? value) => switch (value) {
  'supercar' => MarqueTier.supercar,
  'hypercar' => MarqueTier.hypercar,
  'boutique' => MarqueTier.boutique,
  // An unknown tier is treated as private rather than shown openly.
  _ => MarqueTier.boutique,
};

/// The contract asks the client to fall back to the shared salon.
RoomGrammar _grammar(Object? value) => switch (value) {
  'grid' => RoomGrammar.grid,
  'wedge' => RoomGrammar.wedge,
  'archive' => RoomGrammar.archive,
  'crest' => RoomGrammar.crest,
  _ => RoomGrammar.salon,
};

/// `#RRGGBB` → opaque ARGB.
int? _accent(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(value);
  if (match == null) return null;
  return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
}
