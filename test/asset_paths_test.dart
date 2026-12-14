import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:raveno/data/exhibition.dart';

void main() {
  test('all asset paths referenced in lib exist', () {
    final lib = Directory('lib');
    final assetPattern = RegExp(r"""['"](assets/[^'"]+)['"]""");
    final missing = <String>[];

    for (final file in lib.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final match in assetPattern.allMatches(source)) {
        final asset = match.group(1)!;
        // Interpolated paths are checked against the real works below.
        if (asset.contains(r'$')) continue;
        if (File(asset).existsSync() || Directory(asset).existsSync()) {
          continue;
        }
        missing.add('${file.path}: $asset');
      }
    }

    expect(missing, isEmpty, reason: 'Missing assets:\n${missing.join('\n')}');
  });

  test('every work has both curated plates on disk', () {
    final missing = <String>[];
    for (final marque in marques) {
      for (final work in marque.works) {
        for (final asset in [work.cover, work.plate]) {
          if (!File(asset).existsSync()) {
            missing.add('${marque.name} ${work.model}: $asset');
          }
        }
      }
    }

    expect(missing, isEmpty, reason: 'Missing plates:\n${missing.join('\n')}');
  });

  test('no two works share identical plate bytes', () {
    final byLength = <int, List<(String, Uint8List)>>{};
    final duplicates = <String>[];

    for (final marque in marques) {
      for (final work in marque.works) {
        for (final asset in [work.cover, work.plate]) {
          final bytes = File(asset).readAsBytesSync();
          final label = '${marque.name} ${work.model}: $asset';
          final peers = byLength.putIfAbsent(bytes.length, () => []);
          for (final peer in peers) {
            if (_sameBytes(peer.$2, bytes)) {
              duplicates.add('$label repeats ${peer.$1}');
            }
          }
          peers.add((label, bytes));
        }
      }
    }

    expect(
      duplicates,
      isEmpty,
      reason: 'Duplicate plates:\n${duplicates.join('\n')}',
    );
  });
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
