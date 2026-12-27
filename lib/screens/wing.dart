import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'forms.dart';

const _hairline = Color(0x1FF1EDE4);
const _quiet = Color(0xA6F1EDE4);
const _titleStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 15,
  height: 20 / 15,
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
const _copyStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 13,
  height: 20 / 13,
  fontWeight: FontWeight.w400,
  color: _quiet,
);
const _crestNameStyle = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 28,
  height: 34 / 28,
  fontWeight: FontWeight.w500,
  color: RavenoColors.ivory,
);

/// Small spaced label used on the detail page and on the salon wall.
const _kickerStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 10,
  height: 14 / 10,
  fontWeight: FontWeight.w500,
  letterSpacing: 2.2,
  color: _quiet,
);

/// A room arrives the way it would in a museum: the same ground simply clears
/// and the wall is there. No slide, no card, no shadow.
Route<void> groundRoute(Widget page, {int milliseconds = 320}) {
  return PageRouteBuilder<void>(
    transitionDuration: Duration(milliseconds: milliseconds),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

void openRoom(BuildContext context, Widget page) {
  Navigator.of(context).push(groundRoute(page));
}

class QuietBack extends StatelessWidget {
  const QuietBack({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: () => Navigator.of(context).maybePop(),
          radius: 24,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: RIcon(RIconType.back, size: 18, color: _quiet),
            ),
          ),
        ),
      ),
    );
  }
}

/// One marque, hung by its own grammar. The emblem and the single sentence are
/// the only words at the entrance; everything below is object and year.
class MarqueScreen extends StatelessWidget {
  const MarqueScreen({super.key, required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RavenoColors.ground,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: switch (marque.grammar) {
                RoomGrammar.grid => _GridRoom(marque: marque),
                RoomGrammar.wedge => _WedgeRoom(marque: marque),
                RoomGrammar.archive => _ArchiveRoom(marque: marque),
                RoomGrammar.salon => _SalonRoom(marque: marque),
                RoomGrammar.crest => _CrestRoom(marque: marque),
              },
            ),
            const Positioned(top: 2, left: 2, child: QuietBack()),
          ],
        ),
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.marque, required this.size});

  final Marque marque;
  final double size;

  @override
  Widget build(BuildContext context) {
    return archiveImage(
      marque.logo,
      width: size,
      fit: BoxFit.contain,
      semanticLabel: marque.name,
      color: marque.preserveLogoColor ? null : RavenoColors.ivory,
      colorBlendMode: marque.preserveLogoColor ? null : BlendMode.srcIn,
    );
  }
}

class _EntranceLine extends StatelessWidget {
  const _EntranceLine({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Text(marque.line, style: _copyStyle);
  }
}

/// A room that exists before its works arrive. The crest holds the wall on
/// its own; nothing is invented to fill the space.
class _CrestRoom extends StatelessWidget {
  const _CrestRoom({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: Key('room-${marque.slug}'),
      padding: const EdgeInsets.only(bottom: Gap.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 96),
          Center(child: _Emblem(marque: marque, size: 132)),
          const SizedBox(height: 40),
          Center(
            child: Text(
              marque.name,
              textAlign: TextAlign.center,
              style: _crestNameStyle,
            ),
          ),
          const SizedBox(height: Gap.l),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              marque.line,
              textAlign: TextAlign.center,
              style: _copyStyle,
            ),
          ),
          const SizedBox(height: Gap.xxxl),
          const Center(
            child: SizedBox(
              width: 40,
              height: 1,
              child: ColoredBox(color: _hairline),
            ),
          ),
          const SizedBox(height: Gap.xl),
          _Enquire(marque: marque, alignment: Alignment.center),
        ],
      ),
    );
  }
}

/// Ferrari — a pit lane. A single oxblood rule runs the full height of the
/// wall; works hang to its right, stepping in and out like cars on the grid.
class _GridRoom extends StatelessWidget {
  const _GridRoom({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('room-ferrari'),
      padding: const EdgeInsets.only(bottom: 40),
      child: Stack(
        children: [
          const Positioned(
            left: Gap.gutter,
            top: 0,
            bottom: 0,
            width: 1,
            child: ColoredBox(color: Color(0xFF3A1114)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 76),
              Padding(
                padding: const EdgeInsets.only(
                  left: Gap.gutter + 32,
                  right: Gap.gutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Emblem(marque: marque, size: 56),
                    const SizedBox(height: 20),
                    _EntranceLine(marque: marque),
                  ],
                ),
              ),
              const SizedBox(height: 44),
              for (var i = 0; i < marque.works.length; i++)
                _Wipe(
                  duration: 340,
                  from: const Offset(-28, 0),
                  child: _GridWork(
                    marque: marque,
                    work: marque.works[i],
                    index: i,
                  ),
                ),
              _Enquire(
                marque: marque,
                alignment: Alignment.centerLeft,
                left: 56,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridWork extends StatelessWidget {
  const _GridWork({
    required this.marque,
    required this.work,
    required this.index,
  });

  final Marque marque;
  final Work work;
  final int index;

  @override
  Widget build(BuildContext context) {
    final inset = Gap.gutter + 32 + (index.isOdd ? 24 : 0);

    return Semantics(
      button: true,
      label: work.label,
      child: GestureDetector(
        key: Key('work-${marque.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            openRoom(context, ViewingRoom(marque: marque, initial: index)),
        child: Padding(
          padding: EdgeInsets.only(left: inset, bottom: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: archiveImage(
                  work.cover,
                  fit: BoxFit.cover,
                  semanticLabel: work.label,
                ),
              ),
              const SizedBox(height: 12),
              Text(work.model, style: _titleStyle),
              const SizedBox(height: 2),
              Text(work.year, style: _detailStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lamborghini — tall blades stepping down and to the right. Nothing else
/// competes with the cut of the prints.
class _WedgeRoom extends StatelessWidget {
  const _WedgeRoom({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('room-lamborghini'),
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 76),
          Padding(
            padding: const EdgeInsets.only(left: 96, right: Gap.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Emblem(marque: marque, size: 56),
                const SizedBox(height: 20),
                Text(marque.line, textAlign: TextAlign.end, style: _copyStyle),
              ],
            ),
          ),
          const SizedBox(height: 44),
          for (var i = 0; i < marque.works.length; i++)
            _Wipe(
              duration: 380,
              from: const Offset(36, 48),
              child: _WedgeWork(
                marque: marque,
                work: marque.works[i],
                index: i,
              ),
            ),
          _Enquire(marque: marque, alignment: Alignment.centerRight, right: 24),
        ],
      ),
    );
  }
}

class _WedgeWork extends StatelessWidget {
  const _WedgeWork({
    required this.marque,
    required this.work,
    required this.index,
  });

  final Marque marque;
  final Work work;
  final int index;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final right = index.isOdd ? 64.0 : Gap.gutter;
    final bladeWidth = width * (index.isOdd ? 0.48 : 0.58);
    final bladeHeight = index.isOdd ? 340.0 : 400.0;

    return Semantics(
      button: true,
      label: work.label,
      child: GestureDetector(
        key: Key('work-${marque.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            openRoom(context, ViewingRoom(marque: marque, initial: index)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(right, 0, right, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: bladeWidth,
                height: bladeHeight,
                child: archiveImage(
                  work.cover,
                  fit: BoxFit.cover,
                  semanticLabel: work.label,
                ),
              ),
              const SizedBox(height: 12),
              Text(work.model, textAlign: TextAlign.end, style: _titleStyle),
              const SizedBox(height: 2),
              Text(work.year, textAlign: TextAlign.end, style: _detailStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Porsche — an archive table. One small print at a time, centred, with a
/// hairline between studies and a great deal of black air around them.
class _ArchiveRoom extends StatelessWidget {
  const _ArchiveRoom({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      key: const Key('room-porsche'),
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 80),
          Center(child: _Emblem(marque: marque, size: 44)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              marque.line,
              textAlign: TextAlign.center,
              style: _copyStyle,
            ),
          ),
          const SizedBox(height: 48),
          for (var i = 0; i < marque.works.length; i++) ...[
            _Fade(
              duration: 520,
              child: _ArchiveWork(
                marque: marque,
                work: marque.works[i],
                index: i,
                width: width * 0.62,
              ),
            ),
            if (i != marque.works.length - 1) const _ArchiveRule(),
          ],
          _Enquire(marque: marque, alignment: Alignment.center, bottom: 20),
        ],
      ),
    );
  }
}

class _ArchiveWork extends StatelessWidget {
  const _ArchiveWork({
    required this.marque,
    required this.work,
    required this.index,
    required this.width,
  });

  final Marque marque;
  final Work work;
  final int index;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: work.label,
      child: GestureDetector(
        key: Key('work-${marque.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            openRoom(context, ViewingRoom(marque: marque, initial: index)),
        child: Column(
          children: [
            SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: archiveImage(
                  work.cover,
                  fit: BoxFit.cover,
                  semanticLabel: work.label,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(work.model, textAlign: TextAlign.center, style: _titleStyle),
            const SizedBox(height: 2),
            Text(work.year, textAlign: TextAlign.center, style: _detailStyle),
          ],
        ),
      ),
    );
  }
}

class _ArchiveRule extends StatelessWidget {
  const _ArchiveRule();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Center(child: Container(width: 40, height: 1, color: _hairline)),
    );
  }
}

/// The shared salon: a quiet constellation for a marque with photography but
/// no bespoke grammar yet. One landscape plate at a time, a hairline label row,
/// a great deal of air. It never becomes a catalogue.
class _SalonRoom extends StatelessWidget {
  const _SalonRoom({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: Key('room-${marque.slug}'),
      padding: const EdgeInsets.only(bottom: Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 80),
          Center(child: _Emblem(marque: marque, size: 44)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              marque.line,
              textAlign: TextAlign.center,
              style: _copyStyle,
            ),
          ),
          const SizedBox(height: 44),
          for (var i = 0; i < marque.works.length; i++) ...[
            if (i != 0) const _SalonRule(),
            _SalonWork(marque: marque, work: marque.works[i], index: i),
          ],
          _Enquire(
            marque: marque,
            alignment: Alignment.centerLeft,
            left: Gap.gutter,
            bottom: Gap.l,
          ),
        ],
      ),
    );
  }
}

class _SalonWork extends StatelessWidget {
  const _SalonWork({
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
      child: GestureDetector(
        key: Key('work-${marque.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            openRoom(context, ViewingRoom(marque: marque, initial: index)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: archiveImage(
                    work.cover,
                    fit: BoxFit.cover,
                    semanticLabel: work.label,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.gutter, 14, Gap.gutter, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(work.model, style: _titleStyle)),
                  const SizedBox(width: Gap.m),
                  Text(work.year, style: _detailStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SalonRule extends StatelessWidget {
  const _SalonRule();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 44,
      child: Center(
        child: SizedBox(
          width: 40,
          height: 1,
          child: ColoredBox(color: _hairline),
        ),
      ),
    );
  }
}

class _Enquire extends StatelessWidget {
  const _Enquire({
    required this.marque,
    required this.alignment,
    this.left = 0,
    this.right = 0,
    this.bottom = 0,
  });

  final Marque marque;
  final Alignment alignment;
  final double left;
  final double right;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(left, 4, right, bottom),
      child: Align(
        alignment: alignment,
        child: TextButton(
          onPressed: () => openScreen(
            context,
            EnquiryFormScreen(kind: FormKind.enquiry, subject: marque.name),
          ),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            foregroundColor: RavenoColors.gold,
            textStyle: _copyStyle.copyWith(color: RavenoColors.gold),
          ),
          child: const Text('Enquire privately'),
        ),
      ),
    );
  }
}

/// The incoming wall moves the way its room does: a wipe from the left in
/// Maranello, a fall from the right in Sant'Agata, a still dissolve in
/// Stuttgart.
class _Wipe extends StatelessWidget {
  const _Wipe({
    required this.child,
    required this.from,
    required this.duration,
  });

  final Widget child;
  final Offset from;
  final int duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: duration),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: from * (1 - value), child: child),
      ),
      child: child,
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({required this.child, required this.duration});

  final Widget child;
  final int duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: duration),
      curve: Curves.easeInOutSine,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: child,
    );
  }
}

/// The detail page: a private room for one automobile, offered for sale. A
/// full-bleed cover, the label, a second study and one quiet enquiry. No price,
/// no specification, no counter. Every sentence is either the marque's own or
/// the house's invitation.
class ViewingRoom extends StatefulWidget {
  const ViewingRoom({super.key, required this.marque, this.initial = 0});

  final Marque marque;
  final int initial;

  @override
  State<ViewingRoom> createState() => _ViewingRoomState();
}

class _ViewingRoomState extends State<ViewingRoom> {
  late int _index = widget.initial.clamp(0, widget.marque.works.length - 1);
  final ScrollController _scroll = ScrollController();

  Work get _work => widget.marque.works[_index];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final others = <({Work work, int index})>[
      for (var i = 0; i < widget.marque.works.length; i++)
        if (i != _index) (work: widget.marque.works[i], index: i),
    ];

    return Scaffold(
      backgroundColor: RavenoColors.ground,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              key: const Key('viewing-room'),
              controller: _scroll,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOut,
                child: Column(
                  key: ValueKey(_work.slug),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DetailCover(marque: widget.marque, work: _work),
                    _DetailBody(marque: widget.marque, work: _work),
                    if (others.isNotEmpty)
                      _RoomList(
                        marque: widget.marque,
                        works: others,
                        onSelected: _show,
                      ),
                    const SizedBox(height: Gap.xxxl),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Gap.s),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x66050607),
                    border: Border.all(color: _hairline),
                  ),
                  child: const QuietBack(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCover extends StatelessWidget {
  const _DetailCover({required this.marque, required this.work});

  final Marque marque;
  final Work work;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final height = (screen.height * 0.68).clamp(400.0, 640.0);

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          archiveImage(
            work.cover,
            fit: BoxFit.cover,
            semanticLabel: work.label,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x99050607), Color(0x00050607)],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color(0xFF050607),
                  Color(0xD9050607),
                  Color(0x1A050607),
                  Color(0x00050607),
                ],
                stops: [0, 0.34, 0.72, 1],
              ),
            ),
          ),
          Positioned(
            left: Gap.gutter,
            right: Gap.gutter,
            bottom: Gap.xl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'OFFERED FOR SALE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        height: 14 / 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2.2,
                        color: RavenoColors.gold,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        marque.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: _kickerStyle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  work.model,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 42,
                    height: 44 / 42,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    color: RavenoColors.ivory,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(work.year, style: _detailStyle),
                    const SizedBox(width: 10),
                    const SizedBox(
                      width: 3,
                      height: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x66F1EDE4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        marque.country,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _detailStyle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.marque, required this.work});

  final Marque marque;
  final Work work;

  @override
  Widget build(BuildContext context) {
    final note = work.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.gutter, 36, Gap.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 44,
                height: 1,
                child: ColoredBox(color: Color(marque.accent)),
              ),
              const SizedBox(height: 26),
              const Text('ACQUISITION', style: _kickerStyle),
              const SizedBox(height: 10),
              const Text(
                'Enquiries are handled privately, one client at a time.',
                style: _copyStyle,
              ),
              if (note != null) ...[
                const SizedBox(height: 30),
                Text(
                  note,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 23,
                    height: 31 / 23,
                    fontWeight: FontWeight.w500,
                    color: Color(0xE6F1EDE4),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 34),
        archiveImage(
          work.plate,
          fit: BoxFit.cover,
          semanticLabel: '${work.label}, another view',
        ),
        const SizedBox(height: 34),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton(
                'Enquire privately',
                onPressed: () => openScreen(
                  context,
                  EnquiryFormScreen(
                    kind: FormKind.enquiry,
                    subject: '${marque.name} ${work.model}',
                    workId: work.id,
                  ),
                ),
              ),
              const SizedBox(height: Gap.s),
              _SaveWork(work: work),
              TextButton(
                onPressed: () => openScreen(
                  context,
                  EnquiryFormScreen(
                    kind: FormKind.viewing,
                    subject: '${marque.name} ${work.model}',
                    workId: work.id,
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: _quiet,
                  textStyle: _copyStyle.copyWith(color: _quiet),
                ),
                child: const Text('Request a private viewing'),
              ),
              if (!(AppScope.maybeOf(context)?.auth.usesServer ?? false)) ...[
                const SizedBox(height: Gap.xs),
                const Text(
                  'Prototype only · no request will be sent',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    height: 14 / 10,
                    fontWeight: FontWeight.w400,
                    color: Color(0x66F1EDE4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One quiet line to keep the automobile on the private shortlist. It reads
/// like the viewing link beneath it; once saved it turns gold. Shown only
/// inside the app, where there is a shortlist to keep it on.
class _SaveWork extends StatelessWidget {
  const _SaveWork({required this.work});

  final Work work;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.maybeOf(context);
    if (state == null) return const SizedBox.shrink();
    final saved = state.isWorkSaved(work);
    final color = saved ? RavenoColors.gold : _quiet;

    return Semantics(
      button: true,
      toggled: saved,
      label: saved ? 'Saved to your shortlist' : 'Save to your shortlist',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            key: Key('save-${work.slug}'),
            onPressed: () => state.toggleWorkSaved(work),
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              foregroundColor: color,
              textStyle: _copyStyle.copyWith(color: color),
            ),
            child: Text(saved ? 'Saved' : 'Save'),
          ),
          if (state.savedFailed)
            const Text(
              'The shortlist could not be updated. Try again.',
              textAlign: TextAlign.center,
              style: _detailStyle,
            ),
        ],
      ),
    );
  }
}

/// The rest of the room, not a catalogue. A hairline row per automobile, so
/// the visitor can move through the marque without leaving the ground.
class _RoomList extends StatelessWidget {
  const _RoomList({
    required this.marque,
    required this.works,
    required this.onSelected,
  });

  final Marque marque;
  final List<({Work work, int index})> works;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 44, Gap.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('ALSO IN THIS ROOM', style: _kickerStyle),
          const SizedBox(height: Gap.m),
          for (final entry in works)
            Semantics(
              button: true,
              label: '${entry.work.label} in ${marque.name}',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: Key('detail-${marque.slug}-${entry.work.slug}'),
                  onTap: () => onSelected(entry.index),
                  highlightColor: const Color(0x0AFFFFFF),
                  splashFactory: NoSplash.splashFactory,
                  child: Container(
                    height: 56,
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: _hairline)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(entry.work.model, style: _titleStyle),
                        ),
                        const SizedBox(width: Gap.m),
                        Text(entry.work.year, style: _detailStyle),
                        const SizedBox(width: Gap.s),
                        const RIcon(
                          RIconType.forward,
                          size: 13,
                          color: Color(0x66F1EDE4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
