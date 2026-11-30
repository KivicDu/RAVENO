import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../theme/raveno_theme.dart';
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

/// The only room in the collection with a job to do. It searches the walls and
/// returns works, not filter chips and not stock.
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
    final matches = <({Wing wing, int index, Work work})>[];
    if (query.isNotEmpty) {
      for (final wing in wings) {
        for (var i = 0; i < wing.works.length; i++) {
          final work = wing.works[i];
          if (work.model.toLowerCase().contains(query) ||
              wing.name.toLowerCase().contains(query)) {
            matches.add((wing: wing, index: i, work: work));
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
                padding: const EdgeInsets.only(bottom: Gap.xxl),
                children: [
                  if (query.isEmpty)
                    for (final wing in wings) _WingRow(wing: wing)
                  else if (matches.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Gap.gutter,
                        vertical: Gap.l,
                      ),
                      child: Text(
                        'Nothing on these walls matches that search.',
                        style: _detailStyle,
                      ),
                    )
                  else
                    for (final match in matches)
                      _WorkRow(
                        wing: match.wing,
                        work: match.work,
                        index: match.index,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WingRow extends StatelessWidget {
  const _WingRow({required this.wing});

  final Wing wing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: wing.name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => openRoom(context, WingScreen(wing: wing)),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _hairline)),
            ),
            child: Row(
              children: [
                Image.asset(
                  wing.logo,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  color: wing.preserveLogoColor ? null : RavenoColors.ivory,
                  colorBlendMode: wing.preserveLogoColor
                      ? null
                      : BlendMode.srcIn,
                ),
                const SizedBox(width: Gap.l),
                Expanded(child: Text(wing.name, style: _titleStyle)),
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
  const _WorkRow({required this.wing, required this.work, required this.index});

  final Wing wing;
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
          key: Key('index-result-${wing.name}-$index'),
          onTap: () =>
              openRoom(context, ViewingRoom(wing: wing, initial: index)),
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
                  child: Image.asset(
                    work.image,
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
                      Text(wing.name, style: _detailStyle),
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
