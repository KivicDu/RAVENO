import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'wing.dart';

const _quiet = Color(0xA6F1EDE4);
const _hairline = Color(0x1FF1EDE4);
const _fieldStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 15,
  height: 22 / 15,
  fontWeight: FontWeight.w400,
  color: RavenoColors.ivory,
);
const _titleStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  height: 19 / 14,
  fontWeight: FontWeight.w500,
  color: Color(0xF2F1EDE4),
);
const _detailStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12,
  height: 16 / 12,
  fontWeight: FontWeight.w400,
  color: _quiet,
);
const _tierStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 11,
  height: 16 / 11,
  fontWeight: FontWeight.w500,
  color: RavenoColors.gold,
);

/// The only room in the collection with a job to do. It searches the marques
/// the visitor may see and returns doors or works — no chips, no stock
/// language. Boutique stays out of the index until access is granted.
class IndexRoom extends StatefulWidget {
  const IndexRoom({super.key});

  @override
  State<IndexRoom> createState() => _IndexRoomState();
}

class _IndexRoomState extends State<IndexRoom> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final state = AppScope.of(context);
    final privateAccess = state.privateAccess;
    // The server already leaves out what this account may not see; without a
    // server the bundled collection is filtered the same way.
    final visible = state.collection;
    final marqueMatches = <Marque>[];
    final workMatches = <({Marque marque, int index, Work work})>[];

    if (query.isNotEmpty) {
      for (final marque in visible) {
        if (marque.name.toLowerCase().contains(query) ||
            marque.tierLabel.toLowerCase().contains(query)) {
          marqueMatches.add(marque);
        }
        for (var i = 0; i < marque.works.length; i++) {
          final work = marque.works[i];
          if (work.model.toLowerCase().contains(query) ||
              marque.name.toLowerCase().contains(query)) {
            workMatches.add((marque: marque, index: i, work: work));
          }
        }
      }
    }

    return Scaffold(
      backgroundColor: RavenoColors.ground,
      body: SafeArea(
        key: const Key('index-room'),
        child: Column(
          children: [
            const SizedBox(
              height: 48,
              child: Align(alignment: Alignment.centerLeft, child: QuietBack()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
              child: TextField(
                key: const Key('index-search'),
                autofocus: true,
                style: _fieldStyle,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  filled: false,
                  hintText: 'Search the collection',
                  hintStyle: _fieldStyle.copyWith(color: _quiet),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: _hairline),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: RavenoColors.gold),
                  ),
                  border: const UnderlineInputBorder(
                    borderSide: BorderSide(color: _hairline),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Gap.xl),
            Expanded(
              child: ListView(
                key: const Key('index-list'),
                padding: const EdgeInsets.only(bottom: Gap.xxl),
                children: [
                  if (query.isEmpty) ...[
                    for (final marque in state.openMarques)
                      _MarqueRow(marque: marque),
                    if (privateAccess && state.privateMarques.isNotEmpty) ...[
                      const _TierLabel(label: 'PRIVATE'),
                      for (final marque in state.privateMarques)
                        _MarqueRow(marque: marque),
                    ],
                  ] else ...[
                    for (final marque in marqueMatches)
                      _MarqueRow(marque: marque),
                    if (workMatches.isNotEmpty)
                      const _TierLabel(label: 'WORKS'),
                    for (final match in workMatches)
                      _WorkRow(
                        marque: match.marque,
                        work: match.work,
                        index: match.index,
                      ),
                    if (marqueMatches.isEmpty && workMatches.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Gap.gutter,
                          vertical: Gap.l,
                        ),
                        child: Text(
                          'Nothing on these walls matches that search.',
                          style: _detailStyle,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierLabel extends StatelessWidget {
  const _TierLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, Gap.xl, Gap.gutter, Gap.s),
      child: Text(label, style: _tierStyle),
    );
  }
}

class _MarqueRow extends StatelessWidget {
  const _MarqueRow({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: marque.name,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('index-marque-${marque.slug}'),
          onTap: () => openRoom(context, MarqueScreen(marque: marque)),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _hairline)),
            ),
            child: Row(
              children: [
                archiveImage(
                  marque.logo,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  color: marque.preserveLogoColor ? null : RavenoColors.ivory,
                  colorBlendMode: marque.preserveLogoColor
                      ? null
                      : BlendMode.srcIn,
                ),
                const SizedBox(width: Gap.l),
                Expanded(child: Text(marque.name, style: _titleStyle)),
                const RIcon(
                  RIconType.forward,
                  size: 14,
                  color: Color(0x66F1EDE4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkRow extends StatelessWidget {
  const _WorkRow({
    required this.marque,
    required this.work,
    required this.index,
  });

  final Marque marque;
  final Work work;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: work.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('index-result-${marque.name}-$index'),
          onTap: () =>
              openRoom(context, ViewingRoom(marque: marque, initial: index)),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.gutter,
              vertical: Gap.m,
            ),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _hairline)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: archiveImage(
                    work.cover,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: Gap.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(work.model, style: _titleStyle),
                      const SizedBox(height: 2),
                      Text(marque.name, style: _detailStyle),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.m),
                Text(work.year, style: _detailStyle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
