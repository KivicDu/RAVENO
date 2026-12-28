import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/icons.dart';
import 'collection.dart';
import 'concierge.dart';
import 'home.dart';
import 'login.dart';
import 'profile.dart';
import 'saved.dart';

/// Index of each bottom navigation tab.
abstract final class Tabs {
  static const home = 0;
  static const collection = 1;
  static const saved = 2;
  static const concierge = 3;
  static const profile = 4;
}

/// Returns to the tab shell and selects [tab].
void goToTab(BuildContext context, int tab) {
  AppScope.read(context).selectTab(tab);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // With a server, load the collector, the collection and Saved once the
    // shell is on screen. Without one this returns at once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).ensureSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.auth.sessionExpired && !_leaving) {
      // The server refused the refresh token: back to sign in, once.
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) signOutAndGoToLogin(context);
      });
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _TabStage(
          index: state.tab,
          children: const [
            HomeScreen(),
            CollectionScreen(),
            SavedScreen(),
            ConciergeScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: RavenoNavBar(
        selected: state.tab,
        onSelect: state.selectTab,
      ),
    );
  }
}

/// Keeps every room alive, but only the room being entered moves.
///
/// The incoming page is pulled up from behind the navigation strip, scaled
/// from the x-position of the tab that opened it. The outgoing page stays
/// still underneath, so the motion reads as a page rising out of the room you
/// chose rather than a generic cross-fade.
class _TabStage extends StatefulWidget {
  const _TabStage({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_TabStage> createState() => _TabStageState();
}

class _TabStageState extends State<_TabStage>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 460);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );

  int? _previous;

  @override
  void didUpdateWidget(_TabStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index) return;
    _previous = oldWidget.index;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final entering = _previous != null && _controller.value < 1;
        final current = widget.index;
        final previous = _previous;
        final progress = Curves.easeOutCubic.transform(_controller.value);
        final originX = ((current + 0.5) / 5) * 2 - 1;

        // Current last so it always paints above the room it is covering.
        final order = <int>[
          for (var i = 0; i < widget.children.length; i++)
            if (i != current && i != previous) i,
          ?previous,
          current,
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,
              children: [
                for (final index in order)
                  _TabPage(
                    key: ValueKey(index),
                    visible:
                        index == current || (entering && index == previous),
                    active: index == current,
                    progress: index == current && entering ? progress : 1,
                    entering: index == current && entering,
                    originX: originX,
                    height: constraints.maxHeight,
                    child: widget.children[index],
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TabPage extends StatelessWidget {
  const _TabPage({
    super.key,
    required this.visible,
    required this.active,
    required this.progress,
    required this.entering,
    required this.originX,
    required this.height,
    required this.child,
  });

  final bool visible;
  final bool active;
  final double progress;
  final bool entering;
  final double originX;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A short, weighted rise. The page grows from the tab's x position, so the
    // motion is anchored to the icon that was pressed, not to the screen edge.
    final shift = entering ? (1 - progress) * height * 0.13 : 0.0;
    final scale = entering ? 0.96 + 0.04 * progress : 1.0;
    final opacity = entering ? 0.25 + 0.75 * progress : 1.0;

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: active,
        child: ClipRect(
          child: Transform(
            alignment: Alignment(originX, 1),
            transform: Matrix4.identity()
              ..translateByDouble(0.0, shift, 0.0, 1.0)
              ..scaleByDouble(scale, scale, 1.0, 1.0),
            child: Opacity(opacity: opacity, child: child),
          ),
        ),
      ),
    );
  }
}

/// A full-width black strip with five silent marks.
///
/// No room is named while the strip is at rest. Pressing one lifts its mark by
/// four pixels and reveals a single word underneath; the strip itself never
/// changes height, so the gallery is not resized by navigation.
class RavenoNavBar extends StatelessWidget {
  const RavenoNavBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// Pass -1 when no room is highlighted.
  final int selected;
  final ValueChanged<int> onSelect;

  static const _idle = Color(0x61F1EDE4);
  static const _edge = Color(0x14F1EDE4);
  static const _marques = [
    'assets/logos/SuperCar/Ferrari/ferrari-logo-2002.png',
    'assets/logos/SuperCar/Porsche/porsche-logo-2014.png',
    'assets/logos/SuperCar/Lamborghini/lamborghini-logo-1998.png',
    'assets/logos/SuperCar/Aston Martin/aston-martin-logo-1987.png',
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('nav-strip'),
      decoration: const BoxDecoration(
        color: RavenoColors.ground,
        border: Border(top: BorderSide(color: _edge)),
      ),
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                Expanded(
                  child: _TabMark(
                    label: 'Home',
                    selected: selected == Tabs.home,
                    onTap: () => onSelect(Tabs.home),
                    icon: (color) =>
                        RIcon(RIconType.home, size: 18, color: color),
                  ),
                ),
                Expanded(
                  child: _TabMark(
                    label: 'Collection',
                    selected: selected == Tabs.collection,
                    onTap: () => onSelect(Tabs.collection),
                    icon: (_) =>
                        _MarqueMark(selected: selected == Tabs.collection),
                  ),
                ),
                Expanded(
                  child: _TabMark(
                    label: 'Saved',
                    selected: selected == Tabs.saved,
                    onTap: () => onSelect(Tabs.saved),
                    icon: (color) =>
                        RIcon(RIconType.bookmark, size: 18, color: color),
                  ),
                ),
                Expanded(
                  child: _TabMark(
                    label: 'Concierge',
                    selected: selected == Tabs.concierge,
                    onTap: () => onSelect(Tabs.concierge),
                    icon: (color) =>
                        RIcon(RIconType.concierge, size: 18, color: color),
                  ),
                ),
                Expanded(
                  child: _TabMark(
                    label: 'Profile',
                    selected: selected == Tabs.profile,
                    onTap: () => onSelect(Tabs.profile),
                    icon: (color) =>
                        RIcon(RIconType.profile, size: 18, color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabMark extends StatelessWidget {
  const _TabMark({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget Function(Color color) icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? RavenoColors.gold : RavenoNavBar._idle;

    return Semantics(
      key: Key('tab-$label'),
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        splashColor: const Color(0x14C8B28B),
        highlightColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The mark rises four pixels when its room is entered.
            AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment(0, selected ? -0.16 : 0),
              child: SizedBox(
                width: 32,
                height: 22,
                child: Center(child: icon(color)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 7,
              child: SizedBox(
                height: 11,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: selected
                      ? Text(
                          label,
                          key: ValueKey(label),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 9.5,
                            height: 1.1,
                            letterSpacing: 0.3,
                            fontWeight: FontWeight.w500,
                            color: RavenoColors.ivory,
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('empty')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Collection mark is the archive itself: one marque at a time, tinted to
/// the same bronze used for active navigation, cross-fading slowly enough that
/// it never competes with the art on the wall.
class _MarqueMark extends StatefulWidget {
  const _MarqueMark({required this.selected});

  final bool selected;

  @override
  State<_MarqueMark> createState() => _MarqueMarkState();
}

class _MarqueMarkState extends State<_MarqueMark> {
  static const _logos = RavenoNavBar._marques;

  // Luminance-preserving tint: keeps the relief inside a crest instead of
  // flattening it into a single silhouette.
  static const _bronze = ColorFilter.matrix(<double>[
    0.16675,
    0.56094,
    0.05663,
    0,
    0,
    0.14841,
    0.49922,
    0.05040,
    0,
    0,
    0.11589,
    0.38986,
    0.03936,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _logos.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      opacity: widget.selected ? 1 : 0.42,
      child: SizedBox(
        width: 30,
        height: 22,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 650),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: ColorFiltered(
            key: ValueKey(_logos[_index]),
            colorFilter: _bronze,
            child: Image.asset(
              _logos[_index],
              width: 30,
              height: 22,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
