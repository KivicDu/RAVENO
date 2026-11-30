import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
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

/// One wing, hung by its own grammar. The emblem and the single sentence are
/// the only words at the entrance; everything below is object and year.
class WingScreen extends StatelessWidget {
  const WingScreen({super.key, required this.wing});

  final Wing wing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RavenoColors.ground,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: switch (wing.grammar) {
                RoomGrammar.grid => _GridRoom(wing: wing),
                RoomGrammar.wedge => _WedgeRoom(wing: wing),
                RoomGrammar.archive => _ArchiveRoom(wing: wing),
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
  const _Emblem({required this.wing, required this.size});

  final Wing wing;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      wing.logo,
      width: size,
      fit: BoxFit.contain,
      semanticLabel: wing.name,
      color: wing.preserveLogoColor ? null : RavenoColors.ivory,
      colorBlendMode: wing.preserveLogoColor ? null : BlendMode.srcIn,
    );
  }
}

class _EntranceLine extends StatelessWidget {
  const _EntranceLine({required this.wing});

  final Wing wing;

  @override
  Widget build(BuildContext context) {
    return Text(wing.line, style: _copyStyle);
  }
}

/// Ferrari — a pit lane. A single oxblood rule runs the full height of the
/// wall; works hang to its right, stepping in and out like cars on the grid.
class _GridRoom extends StatelessWidget {
  const _GridRoom({required this.wing});

  final Wing wing;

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
                    _Emblem(wing: wing, size: 56),
                    const SizedBox(height: 20),
                    _EntranceLine(wing: wing),
                  ],
                ),
              ),
              const SizedBox(height: 44),
              for (var i = 0; i < wing.works.length; i++)
                _Wipe(
                  duration: 340,
                  from: const Offset(-28, 0),
                  child: _GridWork(wing: wing, work: wing.works[i], index: i),
                ),
              _Enquire(wing: wing, alignment: Alignment.centerLeft, left: 56),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridWork extends StatelessWidget {
  const _GridWork({
    required this.wing,
    required this.work,
    required this.index,
  });

  final Wing wing;
  final Work work;
  final int index;

  @override
  Widget build(BuildContext context) {
    final inset = Gap.gutter + 32 + (index.isOdd ? 24 : 0);

    return Semantics(
      button: true,
      label: work.label,
      child: GestureDetector(
        key: Key('work-${wing.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openRoom(context, ViewingRoom(wing: wing, initial: index)),
        child: Padding(
          padding: EdgeInsets.only(left: inset, bottom: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  work.image,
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
  const _WedgeRoom({required this.wing});

  final Wing wing;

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
                _Emblem(wing: wing, size: 56),
                const SizedBox(height: 20),
                Text(wing.line, textAlign: TextAlign.end, style: _copyStyle),
              ],
            ),
          ),
          const SizedBox(height: 44),
          for (var i = 0; i < wing.works.length; i++)
            _Wipe(
              duration: 380,
              from: const Offset(36, 48),
              child: _WedgeWork(wing: wing, work: wing.works[i], index: i),
            ),
          _Enquire(wing: wing, alignment: Alignment.centerRight, right: 24),
        ],
      ),
    );
  }
}

class _WedgeWork extends StatelessWidget {
  const _WedgeWork({
    required this.wing,
    required this.work,
    required this.index,
  });

  final Wing wing;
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
        key: Key('work-${wing.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openRoom(context, ViewingRoom(wing: wing, initial: index)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(right, 0, right, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: bladeWidth,
                height: bladeHeight,
                child: Image.asset(
                  work.image,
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
  const _ArchiveRoom({required this.wing});

  final Wing wing;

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
          Center(child: _Emblem(wing: wing, size: 44)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              wing.line,
              textAlign: TextAlign.center,
              style: _copyStyle,
            ),
          ),
          const SizedBox(height: 48),
          for (var i = 0; i < wing.works.length; i++) ...[
            _Fade(
              duration: 520,
              child: _ArchiveWork(
                wing: wing,
                work: wing.works[i],
                index: i,
                width: width * 0.62,
              ),
            ),
            if (i != wing.works.length - 1) const _ArchiveRule(),
          ],
          _Enquire(wing: wing, alignment: Alignment.center, bottom: 20),
        ],
      ),
    );
  }
}

class _ArchiveWork extends StatelessWidget {
  const _ArchiveWork({
    required this.wing,
    required this.work,
    required this.index,
    required this.width,
  });

  final Wing wing;
  final Work work;
  final int index;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: work.label,
      child: GestureDetector(
        key: Key('work-${wing.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => openRoom(context, ViewingRoom(wing: wing, initial: index)),
        child: Column(
          children: [
            SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  work.image,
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

class _Enquire extends StatelessWidget {
  const _Enquire({
    required this.wing,
    required this.alignment,
    this.left = 0,
    this.right = 0,
    this.bottom = 0,
  });

  final Wing wing;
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
            EnquiryFormScreen(kind: FormKind.enquiry, subject: wing.name),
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

/// A viewing room: one print, uncropped, on the same ground. No specification
/// is invented — the label is the object and its year. Swipe sideways for the
/// next work in the wing; drag down or use the mark to leave.
class ViewingRoom extends StatefulWidget {
  const ViewingRoom({super.key, required this.wing, this.initial = 0});

  final Wing wing;
  final int initial;

  @override
  State<ViewingRoom> createState() => _ViewingRoomState();
}

class _ViewingRoomState extends State<ViewingRoom> {
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RavenoColors.ground,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0).abs() > 260) {
                    Navigator.of(context).maybePop();
                  }
                },
                child: PageView.builder(
                  key: const Key('viewing-room'),
                  controller: _pages,
                  itemCount: widget.wing.works.length,
                  itemBuilder: (context, index) {
                    final work = widget.wing.works[index];
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 56, 16, 88),
                          child: Image.asset(
                            work.image,
                            fit: BoxFit.contain,
                            semanticLabel: work.label,
                          ),
                        ),
                        Positioned(
                          right: Gap.gutter,
                          bottom: Gap.xxl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(work.model, style: _titleStyle),
                              const SizedBox(height: 2),
                              Text(work.year, style: _detailStyle),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const Positioned(top: 2, left: 2, child: QuietBack()),
          ],
        ),
      ),
    );
  }
}
